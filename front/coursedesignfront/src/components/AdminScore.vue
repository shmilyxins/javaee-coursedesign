<template>
  <div class="score-management-container">
    <h1 class="page-title">成绩管理</h1>
    <el-card class="main-card">
      <!-- 筛选搜索区域 -->
      <div class="filter-section">
        <div class="filter-row">
          <div class="filter-item">
            <label class="filter-label">用户名：</label>
            <el-input
              v-model="searchForm.username"
              placeholder="请输入用户名"
              style="width: 150px;"
              clearable
              @keyup.enter="searchScores"
            />
          </div>
          <div class="filter-item">
            <label class="filter-label">真实姓名：</label>
            <el-input
              v-model="searchForm.realName"
              placeholder="请输入真实姓名"
              style="width: 150px;"
              clearable
              @keyup.enter="searchScores"
            />
          </div>
          <div class="filter-item">
            <label class="filter-label">考试名称：</label>
            <el-input
              v-model="searchForm.examName"
              placeholder="请输入考试名称"
              style="width: 150px;"
              clearable
              @keyup.enter="searchScores"
            />
          </div>
          <div class="filter-actions">
            <el-button type="success" @click="searchScores" class="search-btn">
              <el-icon><Search /></el-icon> 搜索
            </el-button>
            <el-button @click="resetSearch" class="reset-btn">
              <el-icon><RefreshLeft /></el-icon> 重置
            </el-button>
          </div>
        </div>
      </div>
      
      <!-- 成绩表格 -->
      <el-table 
        :data="scoreList" 
        border 
        :cell-style="{ padding: '12px' }"
        style="width: 100%"
        :header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
        empty-text="暂无数据"
        v-loading="loading"
      >
	    <el-table-column prop="id" label="用户ID" width="100" align="center"></el-table-column>
        <el-table-column label="头像" width="100" align="center">
          <template #default="scope">
            <img 
              :src="scope.row.userInfo && scope.row.userInfo.avatar ? 'http://127.0.0.1:8080/' + scope.row.userInfo.avatar : 'https://via.placeholder.com/50'" 
              alt="头像"
              class="avatar-img"
              @error="handleImageError($event)"
            >
          </template>
        </el-table-column>
        <el-table-column prop="username" label="用户名" width="140" align="center"></el-table-column>
        <el-table-column prop="userInfo.realName" label="真实姓名" width="160" align="center"></el-table-column>
        <el-table-column label="注册时间" width="180" align="center">
          <template #default="scope">
            <span v-if="scope.row.createTime">
              {{ new Date(scope.row.createTime).toLocaleString('zh-CN') }}
            </span>
            <span v-else>无</span>
          </template>
        </el-table-column>
        <el-table-column label="成绩单" align="center" width="120">
          <template #default="scope">
            <div class="operation-btn-group">
              <el-button 
                size="small" 
                @click="viewScoreReport(scope.row)"
                class="view-btn"
              >
                <el-icon><View /></el-icon> 查看
              </el-button>
            </div>
          </template>
        </el-table-column>
      </el-table>
      
      <!-- 分页 -->
      <el-pagination
        background
        layout="prev, pager, next, sizes, total"
        :total="total"
        :page-size="pageSize"
        :current-page="currentPage"
        @size-change="handleSizeChange"
        @current-change="handleCurrentChange"
        class="pagination"
      />
    </el-card>
    
    <!-- 用户成绩单对话框 -->
    <el-dialog 
      title="学生成绩单" 
      v-model="scoreReportDialogVisible" 
      width="800px"
      :before-close="handleClose"
      :destroy-on-close="true"
    >
      <div class="score-report-container">
        <!-- 用户基本信息 -->
        <div class="user-info-section">
          <h3>学生信息</h3>
          <el-descriptions :column="2" border>
            <el-descriptions-item label="姓名">{{ userScoreReport.userInfo.realName }}</el-descriptions-item>
            <el-descriptions-item label="用户名">{{ userScoreReport.userInfo.username }}</el-descriptions-item>
            <el-descriptions-item label="用户ID">{{ userScoreReport.userInfo.id }}</el-descriptions-item>
          </el-descriptions>
        </div>
        
        <!-- 成绩列表 -->
        <div class="scores-section">
          <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 10px;">
            <h3>成绩列表</h3>
            <el-button type="primary" @click="addScoreItem">新增成绩</el-button>
          </div>
          <el-table 
            :data="userScoreReport.scores" 
            border 
            style="width: 100%"
            empty-text="暂无成绩记录"
          >
            <el-table-column prop="examArrangement.name" label="考试名称" width="200" align="center"></el-table-column>
            <el-table-column prop="score" label="成绩" width="100" align="center">
              <template #default="scope">
                <span :style="{ color: scope.row.score >= 60 ? 'green' : 'red' }">
                  {{ scope.row.score }}
                </span>
              </template>
            </el-table-column>
            <el-table-column label="考试时间" width="180" align="center">
              <template #default="scope">
                <span v-if="scope.row.examArrangement && scope.row.examArrangement.startTime">
                  {{ new Date(scope.row.examArrangement.startTime).toLocaleString('zh-CN') }}
                </span>
                <span v-else>无</span>
              </template>
            </el-table-column>
            <el-table-column label="状态" width="100" align="center">
              <template #default="scope">
                <el-tag :type="scope.row.score >= 60 ? 'success' : 'danger'">
                  {{ scope.row.score >= 60 ? '及格' : '不及格' }}
                </el-tag>
              </template>
            </el-table-column>
            <el-table-column label="操作" width="150" align="center">
              <template #default="scope">
                <el-button size="small" type="primary" @click="editScoreItem(scope.row)">
                  编辑
                </el-button>
                <el-button size="small" type="danger" @click="deleteScoreItem(scope.row)">
                  删除
                </el-button>
              </template>
            </el-table-column>
          </el-table>
        </div>
        
        <!-- 统计信息 -->
        <div class="statistics-section" v-if="userScoreReport.scores.length > 0">
          <h3>统计信息</h3>
          <el-descriptions :column="3" border>
            <el-descriptions-item label="考试次数">{{ userScoreReport.scores.length }}</el-descriptions-item>
            <el-descriptions-item label="平均分">{{ calculateAverageScore(userScoreReport.scores) }}</el-descriptions-item>
            <el-descriptions-item label="及格率">{{ calculatePassRate(userScoreReport.scores) }}%</el-descriptions-item>
          </el-descriptions>
        </div>
      </div>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="scoreReportDialogVisible = false">关闭</el-button>
        </div>
      </template>
    </el-dialog>
    
    <!-- 成绩编辑对话框 -->
    <el-dialog 
      :title="isEditing ? '编辑成绩' : '新增成绩'" 
      v-model="scoreEditDialogVisible" 
      width="500px"
      :before-close="handleClose"
    >
      <el-form 
        ref="scoreFormRef" 
        :model="currentScore" 
        :rules="scoreRules" 
        label-width="100px" 
        class="score-form"
      >
        <el-form-item label="考试名称" prop="examArrangementId" v-if="!isEditing">
          <el-select 
            v-model="currentScore.examArrangementId" 
            placeholder="请选择考试"
            style="width: 100%"
          >
            <el-option
              v-for="exam in examArrangements"
              :key="exam.id"
              :label="exam.name"
              :value="exam.id"
            >
            </el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="考试名称" prop="examArrangement.name" v-else>
          <el-input v-model="currentScore.examArrangement.name" disabled></el-input>
        </el-form-item>
        <el-form-item label="成绩" prop="score">
          <el-input-number 
            v-model="currentScore.score" 
            :min="0" 
            :max="100" 
            controls-position="right"
            style="width: 100%"
          ></el-input-number>
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="scoreEditDialogVisible = false">取消</el-button>
          <el-button type="primary" @click="saveScoreItem">确定</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, reactive } from 'vue'
import request from '../api/request.js'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Edit, Delete, Search, View, RefreshLeft } from '@element-plus/icons-vue'

// 数据相关
const scoreList = ref([])
const loading = ref(false)
const total = ref(0)
const pageSize = ref(10)
const currentPage = ref(1)
const examArrangements = ref([]) // 考试安排列表

// 搜索表单
const searchForm = reactive({
  username: '',
  realName: '',
  examName: ''
})

// 对话框相关
const scoreReportDialogVisible = ref(false)
const scoreEditDialogVisible = ref(false)
const isEditing = ref(false)

// 表单验证规则
const scoreRules = reactive({
  examArrangementId: [
    { required: true, message: '请选择考试安排', trigger: 'change' }
  ],
  score: [
    { required: true, message: '请输入成绩', trigger: 'blur' },
    { type: 'number', min: 0, max: 100, message: '成绩必须在0-100之间', trigger: 'blur' }
  ]
})

// 当前成绩表单
const currentScore = reactive({
  id: null,
  userId: null,
  examArrangementId: null,
  score: 0,
  userInfo: {
    realName: ''
  },
  examArrangement: {
    name: ''
  }
})

// 用户成绩单数据
const userScoreReport = reactive({
  userInfo: {},
  scores: []
})

// 表单引用
const scoreFormRef = ref()

// 获取成绩列表数据（分页）
function loadScores() {
  loading.value = true
  // 获取考试安排列表
  loadExamArrangements()

  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/score/getUserWithGradeByPage',
    params: {
      pageNum: currentPage.value,
      pageSize: pageSize.value,
      username: searchForm.username,
      realName: searchForm.realName,
      examName: searchForm.examName
    }
  }).then(res => {
    if (res.data.code === 0) {
      // 处理返回的数据，每个用户只显示一条记录
      const users = res.data.list || []
      const uniqueUsers = []

      // 使用Map来去重，确保每个用户只出现一次
      // 修复：使用userId作为去重键，因为score表中可能返回的是score记录，而不是用户记录
      const userMap = new Map()

      users.forEach(user => {
        // 尝试获取用户ID，优先使用userId，然后是id
        const userId = user.userId || user.id
        if (user && userId && !userMap.has(userId)) {
          userMap.set(userId, user)
          uniqueUsers.push(user)
        }
      })

      scoreList.value = uniqueUsers
      total.value = res.data.total || 0
    } else {
      ElMessage.error('获取成绩列表失败: ' + res.data.msg)
    }
  }).catch(err => {
    ElMessage.error('获取成绩列表失败')
    console.error("获取成绩列表失败:", err)
  }).finally(() => {
    loading.value = false
  })
}

// 获取考试安排列表
function loadExamArrangements() {
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/examArrangement/getAllExamArrangements'
  }).then(res => {
    if (res.data.code === 0) {
      examArrangements.value = res.data.examArrangements || []
    } else {
      ElMessage.error('获取考试安排列表失败: ' + res.data.msg)
    }
  }).catch(err => {
    ElMessage.error('获取考试安排列表失败')
    console.error("获取考试安排列表失败:", err)
  })
}

// 搜索成绩
function searchScores() {
  currentPage.value = 1
  loadScores()
}

// 重置搜索
function resetSearch() {
  searchForm.username = ''
  searchForm.realName = ''
  searchForm.examName = ''
  currentPage.value = 1
  loadScores()
}

// 分页相关方法
function handleCurrentChange(page) {
  currentPage.value = page
  loadScores()
}

function handleSizeChange(size) {
  pageSize.value = size
  currentPage.value = 1
  loadScores()
}

// 编辑成绩
function editScore(row) {
  // 编辑成绩需要选择特定的考试成绩
  ElMessage.info('请在成绩单中查看并编辑具体成绩')
}


// 删除成绩
function deleteScore(row) {
  // 删除成绩需要选择特定的考试成绩
  ElMessage.info('请在成绩单中查看并删除具体成绩')
}

// 新增成绩项
function addScoreItem() {
  isEditing.value = false
  // 初始化当前成绩表单
  currentScore.id = null
  currentScore.userId = userScoreReport.userInfo.id
  currentScore.examArrangementId = null
  currentScore.score = 0
  currentScore.examArrangement = {
    name: ''
  }
  scoreEditDialogVisible.value = true
}

// 编辑成绩项
function editScoreItem(row) {
  isEditing.value = true
  // 设置当前成绩表单
  currentScore.id = row.id
  currentScore.userId = row.userId
  currentScore.score = row.score
  currentScore.examArrangement = {
    name: row.examArrangement ? row.examArrangement.name : ''
  }
  
  // 只有在考试安排ID有效时才设置
  if (row.examArrangementId !== null && row.examArrangementId !== undefined) {
    currentScore.examArrangementId = row.examArrangementId
  } else {
    currentScore.examArrangementId = null
  }
  scoreEditDialogVisible.value = true
}

// 删除成绩项
function deleteScoreItem(row) {
  ElMessageBox.confirm('确定要删除这条成绩记录吗？', '删除确认', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    // 调用后端接口删除成绩
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/score/deleteScore',
      params: { id: row.id }
    }).then(res => {
      if (res.data.code === 0) {
        ElMessage.success('删除成功')
        // 重新获取用户成绩信息
        fetchUserScoreReport(userScoreReport.userInfo.id)
      } else {
        ElMessage.error('删除失败: ' + res.data.msg)
      }
    }).catch(err => {
      ElMessage.error('删除失败')
      console.error('删除失败:', err)
    })
  }).catch(() => {
    // 用户取消删除
  })
}

// 保存成绩项
function saveScoreItem() {
  // 表单验证
  scoreFormRef.value.validate((valid) => {
    if (!valid) {
      ElMessage.error('请检查表单输入')
      return
    }
    
    if (!currentScore.userId) {
      ElMessage.error('用户ID不能为空')
      return
    }
    
    if (!isEditing.value && !currentScore.examArrangementId) {
      ElMessage.error('请选择考试安排')
      return
    }
    
    if (currentScore.score < 0 || currentScore.score > 100) {
      ElMessage.error('成绩必须在0-100之间')
      return
    }
    
    const scoreData = {
      id: currentScore.id,
      userId: currentScore.userId,
      examArrangementId: currentScore.examArrangementId,
      score: currentScore.score
    }
    
    const method = isEditing.value ? 'get' : 'get'
    const url = isEditing.value 
      ? 'http://127.0.0.1:8080/score/updateScore' 
      : 'http://127.0.0.1:8080/score/addScore'
    
    request({
      method: method,
      url: url,
      params: scoreData
    }).then(res => {
      if (res.data.code === 0) {
        ElMessage.success(isEditing.value ? '更新成功' : '添加成功')
        scoreEditDialogVisible.value = false
        // 重新获取用户成绩信息
        fetchUserScoreReport(userScoreReport.userInfo.id)
      } else {
        ElMessage.error(isEditing.value ? '更新失败: ' + res.data.msg : '添加失败: ' + res.data.msg)
      }
    }).catch(err => {
      ElMessage.error(isEditing.value ? '更新失败' : '添加失败')
      console.error(isEditing.value ? '更新失败:' : '添加失败:', err)
    })
  })
}

// 查看用户成绩单
function viewScoreReport(row) {
  // 获取用户的所有成绩信息
  
  // 尝试从不同的属性获取用户ID
  const userId = row.userId || row.id
  if (userId) {
    fetchUserScoreReport(userId)
  } else {
    ElMessage.error('无法获取用户信息')
  }
}

// 获取用户所有成绩信息
function fetchUserScoreReport(userId) {
  loading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/score/getUserScoresByUserId',
    params: { userId: userId }
  }).then(res => {
    if (res.data.code === 0) {
      // 设置用户信息
      if (res.data.data && res.data.data.userInfo) {
        userScoreReport.userInfo = {
          id: res.data.data.id,
          username: res.data.data.username,
          realName: res.data.data.userInfo.realName,
        }
      }
      
      // 设置成绩列表
      userScoreReport.scores = Array.isArray(res.data.data.scoreList) ? res.data.data.scoreList : []
      
      // 显示成绩单对话框
      scoreReportDialogVisible.value = true
    } else {
      ElMessage.error('获取用户成绩信息失败: ' + res.data.msg)
    }
  }).catch(err => {
    ElMessage.error('获取用户成绩信息失败')
  }).finally(() => {
    loading.value = false
  })
}

// 计算平均分
function calculateAverageScore(scores) {
  if (!scores || scores.length === 0) return 0
  const total = scores.reduce((sum, score) => sum + score.score, 0)
  return (total / scores.length).toFixed(2)
}

// 计算及格率
function calculatePassRate(scores) {
  if (!scores || scores.length === 0) return 0
  const passCount = scores.filter(score => score.score >= 60).length
  return ((passCount / scores.length) * 100).toFixed(2)
}

// 关闭对话框
function handleClose() {
  scoreReportDialogVisible.value = false
}

// 页面加载时获取数据
onMounted(() => {
  loadScores()
})
</script>

<style scoped>
.score-management-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: 100vh;
}

.page-title {
  color: #333;
  margin: 0 0 20px 0;
  padding-bottom: 10px;
  border-bottom: 1px solid #e5e7eb;
}

.main-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.08);
  border-radius: 6px;
  overflow: hidden;
}

.search-bar {
  display: flex;
  align-items: center;
  padding: 15px 20px;
  background-color: #fff;
  border-bottom: 1px solid #f0f0f0;
  gap: 15px;
  flex-wrap: wrap;
}

/* 筛选区域样式 */
.filter-section {
  padding: 15px 20px;
  background-color: #fff;
  border-bottom: 1px solid #f0f0f0;
}

.filter-row {
  display: flex;
  align-items: center;
  gap: 15px;
  flex-wrap: wrap;
}

.filter-item {
  display: flex;
  align-items: center;
  gap: 8px;
}

.filter-label {
  font-size: 14px;
  color: #606266;
  white-space: nowrap;
  font-weight: 500;
}

.filter-actions {
  display: flex;
  gap: 10px;
  margin-left: auto;
}

.search-btn, .reset-btn {
  padding: 8px 16px;
}

.operation-btn-group {
  display: flex;
  gap: 8px;
  justify-content: center;
}

.view-btn {
  padding: 6px 12px;
}

.avatar-img {
  width: 50px;
  height: 50px;
  border-radius: 50%;
  object-fit: cover;
  border: 1px solid #eee;
}

.pagination {
  margin-top: 20px;
  text-align: center;
  padding: 10px 0;
}

.score-form :deep(.el-form-item) {
  margin-bottom: 18px;
}

.dialog-footer {
  text-align: right;
}

/* 成绩单对话框样式 */
.score-report-container {
  padding: 20px;
}

.user-info-section, .scores-section, .statistics-section {
  margin-bottom: 20px;
}

.user-info-section h3, .scores-section h3, .statistics-section h3 {
  margin: 0 0 15px 0;
  color: #333;
  border-left: 4px solid #409eff;
  padding-left: 10px;
}

.scores-section .el-table {
  border-radius: 4px;
  overflow: hidden;
}

.statistics-section .el-descriptions {
  background-color: #f5f7fa;
  border-radius: 4px;
}

/* 响应式调整 */
@media (max-width: 768px) {
  .search-bar {
    flex-direction: column;
    align-items: stretch;
  }

  .filter-section .filter-row {
    flex-direction: column;
    align-items: stretch;
  }

  .filter-section .filter-actions {
    margin-left: 0;
  }

  .el-input {
    width: 100% !important;
  }
}
</style>