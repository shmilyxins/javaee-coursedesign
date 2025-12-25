<template>
  <div class="exam-arrangement-container">
    <h1 class="page-title">考试安排</h1>
    <el-card class="main-card">
      <!-- 筛选搜索区域 -->
      <div class="filter-section">
        <div class="filter-row">
          <div class="filter-item">
            <label class="filter-label">考试名称：</label>
            <el-input
              v-model="searchKeyword"
              placeholder="请输入考试名称"
              style="width: 180px;"
              clearable
              @keyup.enter="searchExamArrangement"
            >
            </el-input>
          </div>
          <div class="filter-item">
            <label class="filter-label">考试状态：</label>
            <el-select v-model="searchStatus" placeholder="请选择" clearable style="width: 100px;">
              <el-option label="未开始" :value="0"></el-option>
              <el-option label="进行中" :value="1"></el-option>
              <el-option label="已结束" :value="2"></el-option>
            </el-select>
          </div>
          <div class="filter-actions">
            <el-button type="success" @click="searchExamArrangement" class="search-btn">
              <el-icon><Search /></el-icon> 搜索
            </el-button>
            <el-button @click="resetSearch" class="reset-btn">
              <el-icon><RefreshLeft /></el-icon> 重置
            </el-button>
            <el-button type="primary" @click="showAddDialog" class="add-btn">
              <el-icon><Plus /></el-icon> 新增考试
            </el-button>
          </div>
        </div>
      </div>

      <!-- 批量操作按钮组 -->
      <div class="batch-operations" v-if="selectedExams.length > 0">
        <div class="batch-info">
          <el-icon><Select /></el-icon>
          <span class="selected-count">已选择 {{ selectedExams.length }} 个考试</span>
        </div>
        <div class="batch-buttons">
          <el-button type="danger" @click="batchDelete" size="small" class="batch-btn">
            <el-icon><Delete /></el-icon> 批量删除
          </el-button>
          <el-button @click="clearSelection" size="small" class="batch-btn">
            <el-icon><CloseBold /></el-icon> 清空选择
          </el-button>
        </div>
      </div>

      <!-- 考试安排表格 -->
      <el-table
        :data="examArrangementList"
        border
        :cell-style="{ padding: '12px' }"
        style="width: 100%"
        :header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
        empty-text="暂无数据"
        v-loading="loading"
        @selection-change="handleSelectionChange"
        ref="examTable"
        :table-layout="'auto'"
        :flexible="true"
      >
        <el-table-column type="selection" width="55" align="center" />
        <el-table-column prop="id" label="ID" width="80" align="center"></el-table-column>
        <el-table-column prop="name" label="考试名称" width="150" align="center" show-overflow-tooltip></el-table-column>
        <el-table-column prop="paper.name" label="试卷名称" width="150" align="center" show-overflow-tooltip></el-table-column>
        <el-table-column prop="paper.totalScore" label="试卷满分" width="100" align="center"></el-table-column>
        <el-table-column label="考试状态" width="120" align="center">
          <template #default="scope">
            <el-tag :type="getRealTimeStatusType(scope.row)">
              {{ getRealTimeStatusText(scope.row) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="examPlace" label="考试地点" width="120" align="center"></el-table-column>
        <el-table-column label="开始时间" width="180" align="center">
          <template #default="scope">
            {{ formatDateTime(scope.row.startTime) }}
          </template>
        </el-table-column>
        <el-table-column label="结束时间" width="180" align="center">
          <template #default="scope">
            {{ formatDateTime(scope.row.endTime) }}
          </template>
        </el-table-column>
        <el-table-column prop="totalTime" label="考试时长(分钟)" width="120" align="center"></el-table-column>
        <el-table-column label="创建时间" width="180" align="center">
          <template #default="scope">
            {{ formatDateTime(scope.row.createTime) }}
          </template>
        </el-table-column>
        <el-table-column label="创建者" width="100" align="center">
          <template #default="scope">
            {{ getCreatorName(scope.row.creatorId) }}
          </template>
        </el-table-column>
        <el-table-column label="更新时间" width="180" align="center">
          <template #default="scope">
            {{ formatDateTime(scope.row.updateTime) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" align="center" :width="operationColumnWidth" fixed="right">
          <template #default="scope">
            <div class="operation-btn-group">
              <el-button
                size="small"
                @click="showDetailDialog(scope.row)"
                class="detail-btn"
              >
                <el-icon><View /></el-icon> <span class="btn-text">详情</span>
              </el-button>
              <el-button
                size="small"
                @click="showEditDialog(scope.row)"
                class="edit-btn"
              >
                <el-icon><Edit /></el-icon> <span class="btn-text">编辑</span>
              </el-button>
              <el-button
                size="small"
                type="danger"
                @click="deleteExamArrangement(scope.row.id)"
                class="delete-btn"
              >
                <el-icon><Delete /></el-icon> <span class="btn-text">删除</span>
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
    
    <!-- 添加/编辑考试安排对话框 -->
    <el-dialog 
      :title="dialogTitle" 
      v-model="dialogVisible" 
      width="500px"
      :before-close="handleClose"
      :destroy-on-close="true"
    >
      <el-form 
        :model="form" 
        :rules="examArrangementRules" 
        ref="examArrangementFormRef" 
        label-width="100px"
        style="max-width: 600px"
        class="exam-arrangement-form"
      >
        <el-form-item label="ID" v-if="!isAdd">
          <el-input v-model="form.id" readonly />
        </el-form-item>
        <el-form-item label="考试名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入考试名称"></el-input>
        </el-form-item>
        <el-form-item label="试卷" prop="paperId">
          <el-select v-model="form.paperId" placeholder="请选择试卷" style="width: 100%">
            <el-option
              v-for="paper in paperList"
              :key="paper.id"
              :label="paper.name"
              :value="paper.id">
            </el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="考试状态">
          <el-input v-model="computedStatusText" readonly />
        </el-form-item>
        <el-form-item label="考试地点" prop="examPlace">
          <el-input v-model="form.examPlace" placeholder="请输入考试地点"></el-input>
        </el-form-item>
        <el-form-item label="开始时间" prop="startTime">
          <el-date-picker
            v-model="form.startTime"
            type="datetime"
            placeholder="请选择开始时间"
            style="width: 100%"
            format="YYYY-MM-DD HH:mm:ss"
            value-format="YYYY-MM-DD HH:mm:ss">
          </el-date-picker>
        </el-form-item>
        <el-form-item label="结束时间" prop="endTime">
          <el-date-picker
            v-model="form.endTime"
            type="datetime"
            placeholder="请选择结束时间"
            style="width: 100%"
            format="YYYY-MM-DD HH:mm:ss"
            value-format="YYYY-MM-DD HH:mm:ss">
          </el-date-picker>
        </el-form-item>
        <el-form-item label="考试时长">
          <el-input v-model="form.totalTime" readonly style="width: 120px;" />
          <span class="unit">分钟</span>
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="dialogVisible = false">取消</el-button>
          <el-button type="primary" @click="saveExamArrangement">确认</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 考试安排详情对话框 -->
    <el-dialog title="考试安排详情" v-model="detailDialogVisible" width="700px" :before-close="handleDetailDialogClose"
      :destroy-on-close="true">
      <div class="exam-detail-container" v-if="selectedExam">
        <!-- 基本信息 -->
        <div class="detail-section">
          <h3 class="section-title">
            <el-icon><Document /></el-icon> 基本信息
          </h3>
          <div class="info-grid">
            <div class="info-item">
              <span class="label">考试安排ID：</span>
              <span class="value">{{ selectedExam.id }}</span>
            </div>
            <div class="info-item">
              <span class="label">考试名称：</span>
              <span class="value">{{ selectedExam.name }}</span>
            </div>
            <div class="info-item">
              <span class="label">试卷名称：</span>
              <span class="value">{{ selectedExam.paper?.name || selectedExam.paperName || '未关联' }}</span>
            </div>
            <div class="info-item">
              <span class="label">试卷满分：</span>
              <span class="value">{{ selectedExam.paper?.totalScore || '-' }} 分</span>
            </div>
            <div class="info-item">
              <span class="label">考试时长：</span>
              <span class="value">{{ selectedExam.totalTime }} 分钟</span>
            </div>
            <div class="info-item">
              <span class="label">考试地点：</span>
              <span class="value">{{ selectedExam.examPlace || '-' }}</span>
            </div>
            <div class="info-item">
              <span class="label">考试状态：</span>
              <span class="value">
                <el-tag :type="getRealTimeStatusType(selectedExam)">
                  {{ getRealTimeStatusText(selectedExam) }}
                </el-tag>
              </span>
            </div>
            <div class="info-item">
              <span class="label">创建者：</span>
              <span class="value">{{ getCreatorName(selectedExam.creatorId) }}</span>
            </div>
          </div>
        </div>

        <!-- 时间信息 -->
        <div class="detail-section">
          <h3 class="section-title">
            <el-icon><DataAnalysis /></el-icon> 时间信息
          </h3>
          <div class="info-grid">
            <div class="info-item">
              <span class="label">开始时间：</span>
              <span class="value">{{ formatDateTime(selectedExam.startTime) }}</span>
            </div>
            <div class="info-item">
              <span class="label">结束时间：</span>
              <span class="value">{{ formatDateTime(selectedExam.endTime) }}</span>
            </div>
            <div class="info-item">
              <span class="label">创建时间：</span>
              <span class="value">{{ formatDateTime(selectedExam.createTime) }}</span>
            </div>
            <div class="info-item">
              <span class="label">更新时间：</span>
              <span class="value">{{ formatDateTime(selectedExam.updateTime) }}</span>
            </div>
          </div>
        </div>
      </div>

      <template #footer>
        <div class="dialog-footer">
          <el-button @click="handleDetailDialogClose">关闭</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted, reactive, watch, computed } from 'vue'
import request from '../api/request.js'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Edit, Delete, Search, Plus, View, Document, DataAnalysis, RefreshLeft, Select, CloseBold } from '@element-plus/icons-vue'

// 数据相关
const examArrangementList = ref([])
const paperList = ref([])
const loading = ref(false)
const total = ref(0)
const pageSize = ref(10)
const currentPage = ref(1)

// 响应式窗口宽度
const windowWidth = ref(window.innerWidth)

// 操作栏响应式宽度
const operationColumnWidth = computed(() => {
  if (windowWidth.value < 768) return 200
  if (windowWidth.value < 1200) return 260
  return 320
})

// 批量操作相关
const selectedExams = ref([])
const examTable = ref(null)

// 用户ID到用户名的映射
const userMap = ref(new Map())

// 搜索相关
const searchKeyword = ref('')
const searchStatus = ref(null)

// 对话框相关
const dialogVisible = ref(false)
const dialogTitle = ref('')
const isAdd = ref(false)

// 详情弹窗相关
const detailDialogVisible = ref(false)
const selectedExam = ref(null)

// 考试安排表单
const form = reactive({
  id: '',
  name: '',
  paperId: '',
  status: 0,
  examPlace: '',
  startTime: '',
  endTime: '',
  totalTime: 120
})

// 表单验证规则
const examArrangementRules = {
  name: [
    { required: true, message: '请输入考试名称', trigger: 'blur' },
    { min: 1, max: 100, message: '长度在 1 到 100 个字符', trigger: 'blur' }
  ],
  paperId: [
    { required: true, message: '请选择试卷', trigger: 'blur' }
  ],
  examPlace: [
    { required: true, message: '请输入考试地点', trigger: 'blur' }
  ],
  startTime: [
    { required: true, message: '请选择开始时间', trigger: 'blur' }
  ],
  endTime: [
    { required: true, message: '请选择结束时间', trigger: 'blur' }
  ]
}

// 表单引用
const examArrangementFormRef = ref()

// 获取考试安排列表数据（分页）
function getData() {
  loading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/examArrangement/getExamArrangementsByPage',
    params: {
      pageNum: currentPage.value,
      pageSize: pageSize.value
    }
  }).then(res => {
    if (res.data.code === 0) {
      examArrangementList.value = res.data.data.list || []
      total.value = res.data.data.total || 0
      // 获取创建者名称
      loadUserNames()
    } else {
      ElMessage.error('获取考试安排列表失败: ' + res.data.msg)
    }
  }).catch(err => {
    ElMessage.error('获取考试安排列表失败')
    console.error("获取考试安排列表失败:", err)
  }).finally(() => {
    loading.value = false
  })
}

// 批量获取用户名称
function loadUserNames() {
  // 收集所有唯一的创建者ID
  const creatorIds = [...new Set(examArrangementList.value.map(e => e.creatorId).filter(id => id))]

  if (creatorIds.length === 0) return

  // 批量获取用户信息
  const promises = creatorIds.map(id =>
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/findUserById',
      params: { id }
    }).catch(() => null)
  )

  Promise.all(promises).then(results => {
    results.forEach(res => {
      if (res && res.data && res.data.data) {
        const user = res.data.data
        userMap.value.set(user.id, user.username)
      }
    })
  })
}

// 获取创建者名称
function getCreatorName(creatorId) {
  if (!creatorId) return '-'
  return userMap.value.get(creatorId) || creatorId
}

// 搜索考试安排
function searchExamArrangement() {
  // 检查是否有筛选条件
  const hasFilter = searchKeyword.value.trim() || searchStatus.value !== null

  if (!hasFilter) {
    getData()
    return
  }

  loading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/examArrangement/searchExamArrangementsByPage',
    params: {
      name: searchKeyword.value || '',
      pageNum: currentPage.value,
      pageSize: pageSize.value
    }
  }).then(res => {
    if (res.data.code === 0) {
      let filteredList = res.data.data.list || []

      // 前端筛选：按状态筛选
      if (searchStatus.value !== null) {
        filteredList = filteredList.filter(item => item.status === searchStatus.value)
      }

      examArrangementList.value = filteredList
      total.value = filteredList.length
      // 获取创建者名称
      loadUserNames()
    } else {
      ElMessage.error('搜索考试安排失败: ' + res.data.msg)
    }
  }).catch(err => {
    ElMessage.error('搜索考试安排失败')
    console.error("搜索考试安排失败:", err)
  }).finally(() => {
    loading.value = false
  })
}

// 重置搜索
function resetSearch() {
  searchKeyword.value = ''
  searchStatus.value = null
  currentPage.value = 1
  getData()
}

// 分页相关方法
function handleCurrentChange(page) {
  currentPage.value = page
  if (searchKeyword.value.trim()) {
    searchExamArrangement()
  } else {
    getData()
  }
}

function handleSizeChange(size) {
  pageSize.value = size
  currentPage.value = 1
  if (searchKeyword.value.trim()) {
    searchExamArrangement()
  } else {
    getData()
  }
}

// 显示添加对话框
function showAddDialog() {
  isAdd.value = true
  dialogTitle.value = '新增考试安排'
  dialogVisible.value = true
  resetForm()
}

// 显示编辑对话框
function showEditDialog(row) {
  isAdd.value = false
  dialogTitle.value = '编辑考试安排'
  dialogVisible.value = true

  // 赋值
  form.id = row.id
  form.name = row.name
  form.paperId = row.paperId
  form.status = row.status
  form.examPlace = row.examPlace
  // 确保日期格式正确
  form.startTime = row.startTime ? formatDateForPicker(row.startTime) : ''
  form.endTime = row.endTime ? formatDateForPicker(row.endTime) : ''
  form.totalTime = row.totalTime
}

// 格式化日期以适配日期选择器
function formatDateForPicker(date) {
  if (!date) return ''
  // 如果是字符串格式，尝试转换为标准格式
  if (typeof date === 'string') {
    // 移除时区信息并转换为标准格式
    const cleanDate = date.replace(/\.\d{3}\+\d{2}:\d{2}$/, '')
    return cleanDate.replace('T', ' ')
  }
  // 如果是日期对象
  if (date instanceof Date) {
    const year = date.getFullYear()
    const month = String(date.getMonth() + 1).padStart(2, '0')
    const day = String(date.getDate()).padStart(2, '0')
    const hours = String(date.getHours()).padStart(2, '0')
    const minutes = String(date.getMinutes()).padStart(2, '0')
    const seconds = String(date.getSeconds()).padStart(2, '0')
    return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`
  }
  return date
}

// 显示详情对话框
function showDetailDialog(row) {
  selectedExam.value = { ...row }
  detailDialogVisible.value = true

  // 获取创建者名称（如果还没有缓存）
  if (row.creatorId && !userMap.value.has(row.creatorId)) {
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/findUserById',
      params: { id: row.creatorId }
    }).then(res => {
      if (res.data.code === 0 && res.data.data) {
        userMap.value.set(res.data.data.id, res.data.data.username)
      }
    }).catch(err => {
      console.error('获取创建者信息失败:', err)
    })
  }
}

// 关闭详情对话框
function handleDetailDialogClose() {
  detailDialogVisible.value = false
  selectedExam.value = null
}

// 获取考试类型文本
function getExamTypeText(examType) {
  switch (examType) {
    case 0:
      return '正式考试'
    case 1:
      return '模拟考试'
    case 2:
      return '练习测试'
    default:
      return '未知类型'
  }
}

// 格式化日期以适配GET请求参数
function formatDateForParams(date) {
  if (!date) return ''
  // 如果是字符串格式，尝试转换为标准格式
  if (typeof date === 'string') {
    // 移除时区信息并转换为标准格式
    const cleanDate = date.replace(/\.\d{3}\+\d{2}:\d{2}$/, '')
    return cleanDate.replace('T', ' ')
  }
  // 如果是日期对象
  if (date instanceof Date) {
    const year = date.getFullYear()
    const month = String(date.getMonth() + 1).padStart(2, '0')
    const day = String(date.getDate()).padStart(2, '0')
    const hours = String(date.getHours()).padStart(2, '0')
    const minutes = String(date.getMinutes()).padStart(2, '0')
    const seconds = String(date.getSeconds()).padStart(2, '0')
    return `${year}-${month}-${day} ${hours}:${minutes}:${seconds}`
  }
  return date
}

// 关闭对话框
function handleClose() {
  dialogVisible.value = false
}

// 重置表单
function resetForm() {
  form.id = ''
  form.name = ''
  form.paperId = ''
  form.status = 0
  form.examPlace = ''
  form.startTime = ''
  form.endTime = ''
  form.totalTime = 120
}

// 保存考试安排
function saveExamArrangement() {
  if (!examArrangementFormRef.value) return
  
  examArrangementFormRef.value.validate((valid) => {
    if (valid) {
      const url = isAdd.value ? 'addExamArrangement' : 'updateExamArrangement'
      
      // 获取当前登录用户的ID
      const currentUser = JSON.parse(localStorage.getItem('user') || '{}');
      const currentUserId = currentUser.id || 1; // 默认为管理员ID
      
      // 格式化日期参数
      const formatParams = {
        id: form.id,
        name: form.name,
        paperId: form.paperId,
        status: computedStatusValue.value, // 使用计算出的考试状态
        examPlace: form.examPlace,
        startTime: form.startTime ? formatDateForParams(form.startTime) : '',
        endTime: form.endTime ? formatDateForParams(form.endTime) : '',
        creatorId: isAdd.value ? currentUserId : currentUserId // 总是传递创建者ID
        // 移除totalTime参数，因为它会在后端自动计算
      }
      
      request({
        method: 'get',
        url: `http://127.0.0.1:8080/examArrangement/${url}`,
        params: formatParams
      }).then(res => {
        if (res.data.code === 0) {
          ElMessage.success(isAdd.value ? '添加考试安排成功' : '更新考试安排成功')
          dialogVisible.value = false
          getData() // 刷新列表
        } else {
          ElMessage.error(isAdd.value ? '添加考试安排失败: ' + res.data.msg : '更新考试安排失败: ' + res.data.msg)
        }
      }).catch(err => {
        ElMessage.error(isAdd.value ? '添加考试安排失败' : '更新考试安排失败')
        console.error(err)
      })
    }
  })
}

// 删除考试安排
function deleteExamArrangement(id) {
  ElMessageBox.confirm('确定要删除这个考试安排吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/examArrangement/deleteExamArrangement',
      params: { id }
    }).then(res => {
      if (res.data.code === 0) {
        ElMessage.success('删除成功')
        getData() // 刷新列表
      } else {
        ElMessage.error('删除失败: ' + res.data.msg)
      }
    }).catch(err => {
      ElMessage.error('删除失败')
      console.error(err)
    })
  }).catch(() => {
    // 用户取消删除
  })
}

// 批量操作相关函数

// 处理表格选择变化
function handleSelectionChange(selection) {
  selectedExams.value = selection
}

// 清空选择
function clearSelection() {
  examTable.value.clearSelection()
  selectedExams.value = []
}

// 批量删除
function batchDelete() {
  if (selectedExams.value.length === 0) {
    ElMessage.warning('请选择要删除的考试安排')
    return
  }

  const examIds = selectedExams.value.map(e => e.id)

  ElMessageBox.confirm(
    `确定要删除选中的 ${selectedExams.value.length} 个考试安排吗？`,
    '批量删除确认',
    {
      confirmButtonText: '确定删除',
      cancelButtonText: '取消',
      type: 'warning',
      dangerouslyUseHTMLString: true
    }
  ).then(() => {
    // 逐个删除考试安排
    const deletePromises = examIds.map(id =>
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/examArrangement/deleteExamArrangement',
        params: { id }
      })
    )

    Promise.all(deletePromises)
      .then(() => {
        ElMessage.success(`成功删除 ${selectedExams.value.length} 个考试安排`)
        clearSelection()
        getData()
      })
      .catch((error) => {
        ElMessage.error('批量删除失败，请重试')
        console.error('批量删除失败:', error)
      })
  }).catch(() => {
    // 用户取消操作
  })
}

// 获取所有试卷
function getAllPapers() {
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/paper/getAllPapers'
  }).then(res => {
    if (res.data.code === 0) {
      paperList.value = res.data.papers || []
    } else {
      ElMessage.error('获取试卷列表失败: ' + res.data.msg)
    }
  }).catch(err => {
    ElMessage.error('获取试卷列表失败')
    console.error("获取试卷列表失败:", err)
  })
}

// 格式化日期时间
function formatDateTime(date) {
  if (!date) return ''
  return new Date(date).toLocaleString('zh-CN')
}

// 获取实时考试状态文本
function getRealTimeStatusText(row) {
  if (row.startTime && row.endTime) {
    const now = new Date();
    const start = new Date(row.startTime);
    const end = new Date(row.endTime);
    
    if (now < start) {
      return '未开始';
    } else if (now >= start && now <= end) {
      return '进行中';
    } else {
      return '已结束';
    }
  }
  return '未知';
}

// 获取实时考试状态类型（用于el-tag的颜色）
function getRealTimeStatusType(row) {
  if (row.startTime && row.endTime) {
    const now = new Date();
    const start = new Date(row.startTime);
    const end = new Date(row.endTime);
    
    if (now < start) {
      return 'info'; // 未开始 - 灰色
    } else if (now >= start && now <= end) {
      return 'primary'; // 进行中 - 蓝色
    } else {
      return 'success'; // 已结束 - 绿色
    }
  }
  return 'info'; // 默认灰色
}

// 获取状态文本（保持原有的函数以避免其他地方出错）
function getStatusText(status) {
  switch (status) {
    case 0: return '未开始'
    case 1: return '进行中'
    case 2: return '已结束'
    default: return '未知'
  }
}

// 获取状态类型（保持原有的函数以避免其他地方出错）
function getStatusType(status) {
  switch (status) {
    case 0: return 'info'
    case 1: return 'primary'
    case 2: return 'success'
    default: return 'info'
  }
}

// 计算考试状态文本
const computedStatusText = computed(() => {
  if (form.startTime && form.endTime) {
    const now = new Date();
    const start = new Date(form.startTime);
    const end = new Date(form.endTime);
    
    if (now < start) {
      return '未开始';
    } else if (now >= start && now <= end) {
      return '进行中';
    } else {
      return '已结束';
    }
  }
  return '未知';
});

// 计算考试状态值
const computedStatusValue = computed(() => {
  if (form.startTime && form.endTime) {
    const now = new Date();
    const start = new Date(form.startTime);
    const end = new Date(form.endTime);
    
    if (now < start) {
      return 0; // 未开始
    } else if (now >= start && now <= end) {
      return 1; // 进行中
    } else {
      return 2; // 已结束
    }
  }
  return 0; // 默认未开始
});

// 计算考试时长（分钟）
function calculateExamDuration() {
  if (form.startTime && form.endTime) {
    const start = new Date(form.startTime);
    const end = new Date(form.endTime);
    if (start < end) {
      // 计算分钟数
      const diffMs = end - start;
      const diffMins = Math.floor(diffMs / (1000 * 60));
      form.totalTime = diffMins > 0 ? diffMins : 1;
    }
  }
}

// 监听开始时间和结束时间的变化
watch(() => form.startTime, () => {
  calculateExamDuration();
});

watch(() => form.endTime, () => {
  calculateExamDuration();
});

// 组件挂载时获取数据
onMounted(() => {
  getData()
  getAllPapers()
  // 监听窗口大小变化
  window.addEventListener('resize', handleResize)
})

// 组件卸载时移除监听
onUnmounted(() => {
  window.removeEventListener('resize', handleResize)
})

// 处理窗口大小变化
function handleResize() {
  windowWidth.value = window.innerWidth
}
</script>

<style scoped>
.exam-arrangement-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  align-items: center;
}

.page-title {
  color: #333;
  margin: 0 0 20px 0;
  padding-bottom: 10px;
  border-bottom: 1px solid #e5e7eb;
  width: 100%;
  max-width: 1400px;
}

.main-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.08);
  border-radius: 6px;
  overflow: hidden;
  max-width: 1400px;
  width: 100%;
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

.search-icon {
  color: #909399;
}

.search-btn, .reset-btn, .add-btn {
  padding: 8px 16px;
}

.add-btn {
  margin-left: auto;
}

/* 批量操作区域样式 */
.batch-operations {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 12px 20px;
  margin: 16px 0;
  background: linear-gradient(135deg, #f8f9ff 0%, #f0f2ff 100%);
  border: 1px solid #e1e8ff;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(96, 165, 250, 0.1);
  animation: slideDown 0.3s ease-out;
}

@keyframes slideDown {
  from {
    opacity: 0;
    transform: translateY(-10px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

.batch-info {
  display: flex;
  align-items: center;
  gap: 8px;
  color: #409eff;
  font-weight: 500;
}

.batch-info .el-icon {
  font-size: 18px;
}

.selected-count {
  color: #1d4ed8;
  font-size: 14px;
  background: rgba(59, 130, 246, 0.1);
  padding: 4px 12px;
  border-radius: 16px;
  border: 1px solid rgba(59, 130, 246, 0.2);
}

.batch-buttons {
  display: flex;
  align-items: center;
  gap: 12px;
}

.batch-btn {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 8px 16px;
  border-radius: 6px;
  font-size: 13px;
  font-weight: 500;
  transition: all 0.2s ease;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
}

.batch-btn:hover {
  transform: translateY(-1px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.batch-btn .el-icon {
  font-size: 14px;
}

.pagination {
  margin-top: 20px;
  text-align: center;
  padding: 10px 0;
}

.exam-arrangement-form {
  margin-top: 15px;
}

.unit {
  margin-left: 10px;
  color: #666;
}

/* 操作栏样式 */
.operation-btn-group {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
}

.edit-btn,
.delete-btn,
.detail-btn {
  padding: 6px 14px;
  font-size: 13px;
  height: 32px;
  min-width: 70px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 4px;
  font-weight: 500;
  border-radius: 4px;
  cursor: pointer;
  transition: all 0.2s ease;
  white-space: nowrap;
  box-sizing: border-box;
}

.edit-btn {
  color: #409eff;
  background-color: #ecf5ff;
  border-color: #d9ecff;
  transition: all 0.2s ease;
}

.edit-btn:hover {
  background-color: #409eff;
  color: #fff;
  border-color: #409eff;
  transform: translateY(-1px);
  box-shadow: 0 4px 8px rgba(64, 158, 255, 0.2);
}

.delete-btn {
  color: #fff;
  background-color: #fe8b82;
  border-color: #fe8b82;
  transition: all 0.2s ease;
}

.delete-btn:hover {
  background-color: #ef4444;
  border-color: #ef4444;
  transform: translateY(-1px);
  box-shadow: 0 4px 8px rgba(239, 68, 68, 0.2);
}

.detail-btn {
  color: #606266;
  background-color: #f4f4f5;
  border-color: #e9e9eb;
}

.detail-btn:hover {
  background-color: #909399;
  color: #fff;
  border-color: #909399;
  transform: translateY(-1px);
  box-shadow: 0 4px 8px rgba(144, 147, 153, 0.2);
}

/* 固定列样式 */
.el-table__fixed-right {
  height: 100% !important;
  box-shadow: -5px 0 10px rgba(0, 0, 0, 0.1);
}

/* 考试安排详情弹窗样式 */
.exam-detail-container {
  padding: 0;
}

.detail-section {
  margin-bottom: 24px;
  padding-bottom: 20px;
  border-bottom: 1px solid #f0f0f0;
}

.detail-section:last-child {
  border-bottom: none;
  margin-bottom: 0;
}

.section-title {
  display: flex;
  align-items: center;
  gap: 8px;
  margin: 0 0 16px 0;
  font-size: 16px;
  font-weight: 600;
  color: #303133;
}

.section-title .el-icon {
  color: #409eff;
  font-size: 18px;
}

.info-grid {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 16px;
}

.info-item {
  display: flex;
  align-items: flex-start;
  padding: 8px 0;
  min-height: 20px;
}

.info-item .label {
  flex-shrink: 0;
  width: 100px;
  font-weight: 500;
  color: #606266;
  font-size: 14px;
}

.info-item .value {
  flex: 1;
  color: #303133;
  font-size: 14px;
  word-break: break-all;
  display: flex;
  align-items: center;
  gap: 4px;
}

.info-item .value .el-tag {
  font-weight: 500;
  border-radius: 4px;
  padding: 2px 8px;
  font-size: 12px;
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

  .add-btn {
    margin-left: 0;
    width: 100%;
  }

  .el-input {
    width: 100% !important;
  }

  .batch-operations {
    flex-direction: column;
    align-items: stretch;
    gap: 12px;
    padding: 16px;
  }

  .batch-info,
  .batch-buttons {
    justify-content: center;
  }

  .batch-buttons {
    flex-wrap: wrap;
    gap: 8px;
  }

  .batch-btn {
    flex: 1;
    min-width: 100px;
    justify-content: center;
  }

  /* 移动端确保操作栏可见 */
  .el-table__fixed-right {
    position: sticky !important;
    right: 0;
    z-index: 10;
  }

  .edit-btn, .delete-btn, .detail-btn {
    flex: 1;
    min-width: 60px;
    padding: 5px 8px;
    font-size: 12px;
  }

  .edit-btn .btn-text,
  .delete-btn .btn-text,
  .detail-btn .btn-text {
    display: none;
  }

  .info-grid {
    grid-template-columns: 1fr;
    gap: 12px;
  }

  .info-item {
    flex-direction: column;
    align-items: flex-start;
  }

  .info-item .label {
    width: auto;
    margin-bottom: 4px;
  }
}
</style>