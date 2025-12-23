<template>
  <div class="exam-record-container">
    <h1 class="page-title">考试记录</h1>
    <el-card class="main-card">
      <!-- 筛选搜索区域 -->
      <div class="filter-section">
        <div class="filter-row">
          <div class="filter-item">
            <label class="filter-label">用户名：</label>
            <el-input
              v-model="searchUsername"
              placeholder="请输入用户名"
              style="width: 150px;"
              clearable
              @keyup.enter="searchExamRecord"
            >
            </el-input>
          </div>
          <div class="filter-item">
            <label class="filter-label">真实姓名：</label>
            <el-input
              v-model="searchRealName"
              placeholder="请输入真实姓名"
              style="width: 150px;"
              clearable
              @keyup.enter="searchExamRecord"
            >
            </el-input>
          </div>
          <div class="filter-item">
            <label class="filter-label">邮箱：</label>
            <el-input
              v-model="searchEmail"
              placeholder="请输入邮箱"
              style="width: 180px;"
              clearable
              @keyup.enter="searchExamRecord"
            >
            </el-input>
          </div>
          <div class="filter-item">
            <label class="filter-label">手机号：</label>
            <el-input
              v-model="searchPhone"
              placeholder="请输入手机号"
              style="width: 150px;"
              clearable
              @keyup.enter="searchExamRecord"
            >
            </el-input>
          </div>
          <div class="filter-actions">
            <el-button type="success" @click="searchExamRecord" class="search-btn">
              <el-icon><Search /></el-icon> 搜索
            </el-button>
            <el-button @click="resetSearch" class="reset-btn">
              <el-icon><RefreshLeft /></el-icon> 重置
            </el-button>
          </div>
        </div>
      </div>
      
      <!-- 用户列表表格 -->
      <el-table 
        :data="userList" 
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
        <el-table-column prop="userInfo.realName" label="真实姓名" width="140" align="center"></el-table-column>
        <el-table-column prop="email" label="邮箱" width="220" align="center"></el-table-column>
        <el-table-column prop="phone" label="手机号" width="140" align="center"></el-table-column>
        <el-table-column label="考试记录数" width="100" align="center">
          <template #default="scope">
            <el-tag type="info">{{ scope.row.recordList ? scope.row.recordList.length : 0 }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="注册时间" width="180" align="center">
          <template #default="scope">
            {{ formatDateTime(scope.row.createTime) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="120" align="center">
          <template #default="scope">
            <el-button type="primary" size="small" @click="showExamRecords(scope.row)">
              查看记录
            </el-button>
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
    
    <!-- 考试记录弹窗 -->
    <el-dialog
      :title="examRecordDialogTitleText"
      v-model="examRecordDialogVisible"
      width="80%"
      :before-close="handleExamRecordDialogClose"
    >
      <div class="exam-record-content">
        <div class="exam-record-header">
          <!-- 筛选搜索区域 -->
          <div class="filter-section">
            <div class="filter-row">
              <div class="filter-item">
                <label class="filter-label">试卷名称：</label>
                <el-input
                  v-model="recordSearchPaperName"
                  placeholder="请输入试卷名称"
                  style="width: 150px;"
                  clearable
                  @keyup.enter="searchExamRecords"
                >
                </el-input>
              </div>
              <div class="filter-item">
                <label class="filter-label">考试类型：</label>
                <el-select v-model="recordSearchExamType" placeholder="请选择" clearable style="width: 100px;">
                  <el-option label="正式考试" :value="0"></el-option>
                  <el-option label="模拟考试" :value="1"></el-option>
                  <el-option label="练习测试" :value="2"></el-option>
                </el-select>
              </div>
              <div class="filter-item">
                <label class="filter-label">状态：</label>
                <el-select v-model="recordSearchStatus" placeholder="请选择" clearable style="width: 100px;">
                  <el-option label="进行中" :value="0"></el-option>
                  <el-option label="已完成" :value="1"></el-option>
                </el-select>
              </div>
              <div class="filter-actions">
                <el-button type="success" @click="searchExamRecords" class="search-btn">
                  <el-icon><Search /></el-icon> 搜索
                </el-button>
                <el-button @click="resetRecordSearch" class="reset-btn">
                  <el-icon><RefreshLeft /></el-icon> 重置
                </el-button>
                <el-button type="primary" @click="showAddExamRecordDialog" class="add-record-btn">
                  <el-icon><Plus /></el-icon> 添加考试记录
                </el-button>
              </div>
            </div>
          </div>
        </div>

        <!-- 考试记录表格 -->
        <el-table
          :data="currentExamRecords"
          style="width: 100%"
          :header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
          empty-text="暂无考试记录"
          v-loading="examRecordLoading"
        >
          <el-table-column prop="id" label="记录ID" width="80" align="center"></el-table-column>
          <el-table-column prop="paperName" label="试卷名称" width="150" align="center" show-overflow-tooltip></el-table-column>
          <el-table-column label="考试类型" width="120" align="center">
            <template #default="scope">
              <el-tag :type="getExamTypeType(scope.row.examType)">
                {{ getExamTypeText(scope.row.examType) }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="userScore" label="用户得分" width="100" align="center"></el-table-column>
          <el-table-column prop="totalScore" label="总分" width="80" align="center"></el-table-column>
          <el-table-column prop="questionCount" label="题目数" width="80" align="center">
            <template #default="scope">
              {{ scope.row.questionCount ?? 0 }}
            </template>
          </el-table-column>
          <el-table-column prop="correctCount" label="正确数" width="80" align="center">
            <template #default="scope">
              {{ scope.row.correctCount ?? 0 }}
            </template>
          </el-table-column>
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
          <el-table-column label="用时" width="100" align="center">
            <template #default="scope">
              {{ formatTimeUsed(scope.row.timeUsed) }}
            </template>
          </el-table-column>
          <el-table-column label="状态" width="100" align="center">
            <template #default="scope">
              <el-tag :type="getRecordStatusType(scope.row.status)">
                {{ getRecordStatusText(scope.row.status) }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column label="创建时间" width="180" align="center">
            <template #default="scope">
              {{ formatDateTime(scope.row.createTime) }}
            </template>
          </el-table-column>
          <el-table-column label="操作" width="320" align="center" fixed="right">
            <template #default="scope">
              <div class="operation-btn-group">
                <el-button size="small" @click="viewRecordDetail(scope.row.id)" class="detail-btn">
                  <el-icon><View /></el-icon> 查看详情
                </el-button>
                <el-button size="small" @click="showEditExamRecordDialog(scope.row)" class="edit-btn">
                  <el-icon><Edit /></el-icon> 编辑
                </el-button>
                <el-button size="small" type="danger" @click="deleteExamRecord(scope.row.id)" class="delete-btn">
                  <el-icon><Delete /></el-icon> 删除
                </el-button>
              </div>
            </template>
          </el-table-column>
        </el-table>

        <!-- 考试记录分页 -->
        <el-pagination
          background
          layout="prev, pager, next, sizes, total"
          :total="examRecordTotal"
          :page-size="examRecordPageSize"
          :current-page="examRecordCurrentPage"
          @size-change="handleExamRecordSizeChange"
          @current-change="handleExamRecordCurrentChange"
          class="exam-record-pagination"
        />
      </div>
    </el-dialog>
    
    <!-- 添加/编辑考试记录对话框 -->
    <el-dialog 
      :title="examRecordDialogTitle" 
      v-model="examRecordFormDialogVisible" 
      width="600px"
      :before-close="handleExamRecordFormDialogClose"
    >
      <el-form 
        :model="examRecordForm" 
        :rules="examRecordRules" 
        ref="examRecordFormRef" 
        label-width="100px"
        style="max-width: 600px"
      >
        <el-form-item label="记录ID" v-if="!isAddExamRecord">
          <el-input v-model="examRecordForm.id" readonly />
        </el-form-item>
        <el-form-item label="用户ID" prop="userId">
          <el-input v-model="examRecordForm.userId" readonly />
        </el-form-item>
        <el-form-item label="试卷ID" prop="paperId">
          <el-input v-model="examRecordForm.paperId" />
        </el-form-item>
        <el-form-item label="试卷名称" prop="paperName">
          <el-input v-model="examRecordForm.paperName" />
        </el-form-item>
        <el-form-item label="考试类型" prop="examType">
          <el-select v-model="examRecordForm.examType" placeholder="请选择考试类型">
            <el-option label="正式考试" :value="1"></el-option>
            <el-option label="模拟考试" :value="2"></el-option>
            <el-option label="章节练习" :value="3"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="总分" prop="totalScore">
          <el-input-number v-model="examRecordForm.totalScore" :min="0" />
        </el-form-item>
        <el-form-item label="用户得分" prop="userScore">
          <el-input-number v-model="examRecordForm.userScore" :min="0" />
        </el-form-item>
        <el-form-item label="题目数" prop="questionCount">
          <el-input-number v-model="examRecordForm.questionCount" :min="0" />
        </el-form-item>
        <el-form-item label="正确数" prop="correctCount">
          <el-input-number v-model="examRecordForm.correctCount" :min="0" />
        </el-form-item>
        <el-form-item label="开始时间" prop="startTime">
          <el-date-picker 
            v-model="examRecordForm.startTime" 
            type="datetime" 
            placeholder="选择开始时间"
            format="YYYY-MM-DD HH:mm:ss"
            value-format="YYYY-MM-DDTHH:mm:ss"
          />
        </el-form-item>
        <el-form-item label="结束时间" prop="endTime">
          <el-date-picker 
            v-model="examRecordForm.endTime" 
            type="datetime" 
            placeholder="选择结束时间"
            format="YYYY-MM-DD HH:mm:ss"
            value-format="YYYY-MM-DDTHH:mm:ss"
          />
        </el-form-item>
        <el-form-item label="用时(秒)" prop="timeUsed">
          <el-input-number v-model="examRecordForm.timeUsed" :min="0" />
        </el-form-item>
        <el-form-item label="状态" prop="status">
          <el-select v-model="examRecordForm.status" placeholder="请选择状态">
            <el-option label="进行中" :value="0"></el-option>
            <el-option label="已完成" :value="1"></el-option>
            <el-option label="已批改" :value="2"></el-option>
          </el-select>
        </el-form-item>
      </el-form>
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="examRecordFormDialogVisible = false">取消</el-button>
          <el-button type="primary" @click="saveExamRecord">确认</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import request from '../api/request.js'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Search, Plus, View, Edit, Delete, RefreshLeft } from '@element-plus/icons-vue'

const router = useRouter()

// 数据相关
const userList = ref([])
const loading = ref(false)
const total = ref(0)
const pageSize = ref(10)  // 修改页面大小为10
const currentPage = ref(1)

// 搜索相关
// 搜索条件
const searchUsername = ref('')
const searchRealName = ref('')
const searchEmail = ref('')
const searchPhone = ref('')

// 保存未筛选的原始数据
const originalUserList = ref([])

// 考试记录弹窗相关
const examRecordDialogVisible = ref(false)
const examRecordLoading = ref(false)
const currentUser = ref({})
const currentExamRecords = ref([])

// 考试记录分页相关
const examRecordTotal = ref(0)
const examRecordPageSize = ref(5)
const examRecordCurrentPage = ref(1)

// 考试记录筛选条件
const recordSearchPaperName = ref('')
const recordSearchExamType = ref(null)
const recordSearchStatus = ref(null)

// 保存未筛选的原始数据
const originalExamRecords = ref([])

// 计算考试记录弹窗标题
const examRecordDialogTitleText = computed(() => {
  return currentUser.value && currentUser.value.username 
    ? `用户 "${currentUser.value.username}" 的考试记录` 
    : '考试记录'
})

// 考试记录表单相关
const examRecordFormDialogVisible = ref(false)
const examRecordDialogTitle = ref('')
const isAddExamRecord = ref(false)
const examRecordFormRef = ref()

// 考试记录表单
const examRecordForm = ref({
  id: '',
  userId: '',
  paperId: '',
  paperName: '',
  examType: 1,
  totalScore: 100,
  userScore: 0,
  questionCount: 0,
  correctCount: 0,
  startTime: '',
  endTime: '',
  timeUsed: 0,
  status: 0
})

// 考试记录表单验证规则
const examRecordRules = {
  userId: [
    { required: true, message: '用户ID不能为空', trigger: 'blur' }
  ],
  paperId: [
    { required: true, message: '试卷ID不能为空', trigger: 'blur' }
  ],
  paperName: [
    { required: true, message: '试卷名称不能为空', trigger: 'blur' }
  ],
  examType: [
    { required: true, message: '请选择考试类型', trigger: 'change' }
  ],
  totalScore: [
    { required: true, message: '总分不能为空', trigger: 'blur' }
  ],
  userScore: [
    { required: true, message: '用户得分不能为空', trigger: 'blur' }
  ],
  questionCount: [
    { required: true, message: '题目数不能为空', trigger: 'blur' }
  ],
  correctCount: [
    { required: true, message: '正确数不能为空', trigger: 'blur' }
  ],
  startTime: [
    { required: true, message: '请选择开始时间', trigger: 'change' }
  ],
  endTime: [
    { required: true, message: '请选择结束时间', trigger: 'change' }
  ],
  timeUsed: [
    { required: true, message: '用时不能为空', trigger: 'blur' }
  ],
  status: [
    { required: true, message: '请选择状态', trigger: 'change' }
  ]
}

// 获取用户列表数据（包含考试记录）
function getData() {
  loading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/getAllUserWithExamRecords',
    params: {
      pageSize: pageSize.value,
      pageNum: currentPage.value
    }
  }).then(res => {
    if (res.data.code === 0) {
      // 假设后端返回的数据格式为 { users: { list: [], total: 0 } }
      const data = res.data.users
      if (data && typeof data === 'object' && data.list) {
        // 如果返回的是分页数据格式
        userList.value = data.list || []
        total.value = data.total || 0
      } else {
        // 如果返回的是直接数组格式（兼容处理）
        userList.value = data || []
        total.value = (data || []).length
      }
    } else {
      ElMessage.error('获取用户列表失败: ' + res.data.msg)
      userList.value = []
      total.value = 0
    }
  }).catch(err => {
    ElMessage.error('获取用户列表失败')
    console.error("获取用户列表失败:", err)
    userList.value = []
    total.value = 0
  }).finally(() => {
    loading.value = false
  })
}

// 获取所有用户数据（用于搜索）
function getAllUserData() {
  loading.value = true
  return request({
    method: 'get',
    url: 'http://127.0.0.1:8080/getAllUserWithExamRecords'
  }).then(res => {
    if (res.data.code === 0) {
      const data = res.data.users
      let allUsers = []
      if (data && typeof data === 'object' && data.list) {
        allUsers = data.list || []
      } else {
        allUsers = data || []
      }
      // 保存原始数据
      originalUserList.value = allUsers
      return allUsers
    } else {
      ElMessage.error('获取用户列表失败: ' + res.data.msg)
      return []
    }
  }).catch(err => {
    ElMessage.error('获取用户列表失败')
    console.error("获取用户列表失败:", err)
    return []
  }).finally(() => {
    loading.value = false
  })
}

// 搜索考试记录
function searchExamRecord() {
  // 检查是否有筛选条件
  const hasFilter = searchUsername.value.trim() ||
                    searchRealName.value.trim() ||
                    searchEmail.value.trim() ||
                    searchPhone.value.trim()

  if (!hasFilter) {
    getData()
    return
  }

  // 获取所有用户数据并筛选
  getAllUserData().then(allUsers => {
    let filteredList = [...allUsers]

    // 按用户名筛选
    if (searchUsername.value.trim()) {
      filteredList = filteredList.filter(user =>
        user.username && user.username.includes(searchUsername.value.trim())
      )
    }

    // 按真实姓名筛选
    if (searchRealName.value.trim()) {
      filteredList = filteredList.filter(user =>
        user.userInfo && user.userInfo.realName && user.userInfo.realName.includes(searchRealName.value.trim())
      )
    }

    // 按邮箱筛选
    if (searchEmail.value.trim()) {
      filteredList = filteredList.filter(user =>
        user.email && user.email.includes(searchEmail.value.trim())
      )
    }

    // 按手机号筛选
    if (searchPhone.value.trim()) {
      filteredList = filteredList.filter(user =>
        user.phone && user.phone.includes(searchPhone.value.trim())
      )
    }

    userList.value = filteredList
    total.value = filteredList.length
    currentPage.value = 1
  })
}

// 重置搜索
function resetSearch() {
  searchUsername.value = ''
  searchRealName.value = ''
  searchEmail.value = ''
  searchPhone.value = ''
  getData()
}

// 分页相关方法
function handleCurrentChange(page) {
  currentPage.value = page
  getData()
}

function handleSizeChange(size) {
  pageSize.value = size
  currentPage.value = 1
  getData()
}

// 格式化日期时间
function formatDateTime(date) {
  if (!date) return ''
  return new Date(date).toLocaleString('zh-CN')
}

// 格式化用时（将秒转换为xx分xx秒）
function formatTimeUsed(seconds) {
  if (!seconds || seconds <= 0) return '0秒'
  const minutes = Math.floor(seconds / 60)
  const remainingSeconds = seconds % 60
  if (minutes > 0) {
    return `${minutes}分${remainingSeconds}秒`
  }
  return `${remainingSeconds}秒`
}

// 处理图片加载错误
function handleImageError(event) {
  event.target.src = 'https://via.placeholder.com/50'
}

// 获取考试类型文本
function getExamTypeText(type) {
  switch (type) {
    case 1: return '正式考试'
    case 2: return '模拟考试'
    case 3: return '章节练习'
    default: return '未知'
  }
}

// 获取考试类型类型
function getExamTypeType(type) {
  switch (type) {
    case 1: return 'danger'  // 正式考试 - 红色
    case 2: return 'warning' // 模拟考试 - 橙色
    case 3: return 'success' // 章节练习 - 绿色
    default: return 'info'
  }
}

// 获取记录状态文本
function getRecordStatusText(status) {
  switch (status) {
    case 0: return '进行中'
    case 1: return '已完成'
    case 2: return '已批改'
    default: return '未知'
  }
}

// 获取记录状态类型
function getRecordStatusType(status) {
  switch (status) {
    case 0: return 'warning' // 进行中 - 橙色
    case 1: return 'primary' // 已完成 - 蓝色
    case 2: return 'success' // 已批改 - 绿色
    default: return 'info'
  }
}

// 获取用户角色文本
function getUserRoleText(role) {
  switch (role) {
    case 0: return '管理员'
    case 1: return '普通用户'
    default: return '未知'
  }
}

// 获取用户角色类型
function getUserRoleType(role) {
  switch (role) {
    case 0: return 'danger'  // 管理员 - 红色
    case 1: return 'primary' // 普通用户 - 蓝色
    default: return 'info'
  }
}

// 显示考试记录弹窗
function showExamRecords(user) {
  currentUser.value = user
  examRecordCurrentPage.value = 1 // 重置到第一页
  getExamRecordsByUserId() // 获取分页数据
  // 重置筛选条件
  recordSearchPaperName.value = ''
  recordSearchExamType.value = null
  recordSearchStatus.value = null
  examRecordDialogVisible.value = true
}

// 搜索考试记录
function searchExamRecords() {
  // 检查是否有筛选条件
  const hasFilter = recordSearchPaperName.value.trim() ||
                    recordSearchExamType.value !== null ||
                    recordSearchStatus.value !== null

  if (!hasFilter) {
    // 如果没有筛选条件，恢复原始数据
    currentExamRecords.value = [...originalExamRecords.value]
    examRecordTotal.value = originalExamRecords.value.length
    return
  }

  // 从原始数据中筛选
  let filteredList = [...originalExamRecords.value]

  // 按试卷名称筛选
  if (recordSearchPaperName.value.trim()) {
    filteredList = filteredList.filter(record =>
      record.paperName && record.paperName.includes(recordSearchPaperName.value.trim())
    )
  }

  // 按考试类型筛选
  if (recordSearchExamType.value !== null) {
    filteredList = filteredList.filter(record => record.examType === recordSearchExamType.value)
  }

  // 按状态筛选
  if (recordSearchStatus.value !== null) {
    filteredList = filteredList.filter(record => record.status === recordSearchStatus.value)
  }

  currentExamRecords.value = filteredList
  examRecordTotal.value = filteredList.length
  examRecordCurrentPage.value = 1
}

// 重置考试记录搜索
function resetRecordSearch() {
  recordSearchPaperName.value = ''
  recordSearchExamType.value = null
  recordSearchStatus.value = null
  // 恢复原始数据
  currentExamRecords.value = [...originalExamRecords.value]
  examRecordTotal.value = originalExamRecords.value.length
  examRecordCurrentPage.value = 1
}

// 查看考试记录详情
function viewRecordDetail(recordId) {
  router.push({
    path: '/admin/examRecordDetail',
    query: { id: recordId }
  })
}

// 显示添加考试记录对话框
function showAddExamRecordDialog() {
  isAddExamRecord.value = true
  examRecordDialogTitle.value = '添加考试记录'
  examRecordFormDialogVisible.value = true
  
  // 重置表单
  examRecordForm.value = {
    id: '',
    userId: currentUser.value.id,
    paperId: '',
    paperName: '',
    examType: 1,
    totalScore: 100,
    userScore: 0,
    questionCount: 0,
    correctCount: 0,
    startTime: '',
    endTime: '',
    timeUsed: 0,
    status: 0
  }
}

// 显示编辑考试记录对话框
function showEditExamRecordDialog(record) {
  isAddExamRecord.value = false
  examRecordDialogTitle.value = '编辑考试记录'
  examRecordFormDialogVisible.value = true
  
  // 填充表单数据
  examRecordForm.value = {
    id: record.id,
    userId: record.userId,
    paperId: record.paperId,
    paperName: record.paperName,
    examType: record.examType,
    totalScore: record.totalScore,
    userScore: record.userScore,
    questionCount: record.questionCount,
    correctCount: record.correctCount,
    startTime: record.startTime,
    endTime: record.endTime,
    timeUsed: record.timeUsed,
    status: record.status
  }
}

// 关闭考试记录表单对话框
function handleExamRecordFormDialogClose() {
  examRecordFormDialogVisible.value = false
}

// 保存考试记录
function saveExamRecord() {
  if (!examRecordFormRef.value) return

  examRecordFormRef.value.validate((valid) => {
    if (valid) {
      const url = isAddExamRecord.value ? 'addExamRecord' : 'updateExamRecord'
      const params = isAddExamRecord.value
        ? {
            userId: examRecordForm.value.userId,
            paperId: examRecordForm.value.paperId,
            paperName: examRecordForm.value.paperName,
            examType: examRecordForm.value.examType,
            totalScore: examRecordForm.value.totalScore,
            userScore: examRecordForm.value.userScore,
            questionCount: examRecordForm.value.questionCount,
            correctCount: examRecordForm.value.correctCount,
            startTime: examRecordForm.value.startTime,
            endTime: examRecordForm.value.endTime,
            timeUsed: examRecordForm.value.timeUsed,
            status: examRecordForm.value.status
          }
        : {
            id: examRecordForm.value.id,
            userId: examRecordForm.value.userId,
            paperId: examRecordForm.value.paperId,
            paperName: examRecordForm.value.paperName,
            examType: examRecordForm.value.examType,
            totalScore: examRecordForm.value.totalScore,
            userScore: examRecordForm.value.userScore,
            questionCount: examRecordForm.value.questionCount,
            correctCount: examRecordForm.value.correctCount,
            startTime: examRecordForm.value.startTime,
            endTime: examRecordForm.value.endTime,
            timeUsed: examRecordForm.value.timeUsed,
            status: examRecordForm.value.status
          }

      request({
        method: 'get',
        url: `http://127.0.0.1:8080/examRecord/${url}`,
        params: params
      }).then(res => {
        if (res.data.code === 0) {
          ElMessage.success(isAddExamRecord.value ? '添加考试记录成功' : '更新考试记录成功')
          examRecordFormDialogVisible.value = false

          // 立即更新弹窗中的考试记录列表
          refreshCurrentExamRecords()

          // 同时更新主页面的用户列表数据
          getData()
        } else {
          ElMessage.error(isAddExamRecord.value ? '添加考试记录失败: ' + res.data.msg : '更新考试记录失败: ' + res.data.msg)
        }
      }).catch(err => {
        ElMessage.error(isAddExamRecord.value ? '添加考试记录失败' : '更新考试记录失败')
        console.error(`${isAddExamRecord.value ? '添加' : '更新'}考试记录失败:`, err)
      })
    }
  })
}

// 获取当前用户的分页考试记录
function getExamRecordsByUserId() {
  if (!currentUser.value || !currentUser.value.id) return

  examRecordLoading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/examRecord/findExamRecordsByUserId',
    params: {
      userId: currentUser.value.id,
      pageSize: examRecordPageSize.value,
      pageNum: examRecordCurrentPage.value
    }
  }).then(res => {
    if (res.data.code === 0) {
      // 假设后端返回的数据格式为 { data: { list: [], total: 0 } }
      const data = res.data.data
      if (data && typeof data === 'object') {
        // 如果返回的是分页数据格式
        currentExamRecords.value = data.list || []
        examRecordTotal.value = data.total || 0
      } else {
        // 如果返回的是直接数组格式（兼容处理）
        currentExamRecords.value = data || []
        examRecordTotal.value = (data || []).length
      }
      // 保存原始数据用于筛选
      originalExamRecords.value = [...currentExamRecords.value]
    } else {
      ElMessage.error('获取考试记录失败: ' + res.data.msg)
      currentExamRecords.value = []
      examRecordTotal.value = 0
      originalExamRecords.value = []
    }
  }).catch(err => {
    ElMessage.error('获取考试记录失败')
    console.error("获取考试记录失败:", err)
    currentExamRecords.value = []
    examRecordTotal.value = 0
    originalExamRecords.value = []
  }).finally(() => {
    examRecordLoading.value = false
  })
}

// 刷新当前用户的考试记录列表
function refreshCurrentExamRecords() {
  getExamRecordsByUserId() // 使用分页函数刷新
}

// 考试记录分页相关方法
function handleExamRecordCurrentChange(page) {
  examRecordCurrentPage.value = page
  getExamRecordsByUserId()
}

function handleExamRecordSizeChange(size) {
  examRecordPageSize.value = size
  examRecordCurrentPage.value = 1
  getExamRecordsByUserId()
}

// 删除考试记录
function deleteExamRecord(recordId) {
  ElMessageBox.confirm('确定要删除这个考试记录吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/examRecord/deleteExamRecordById',
      params: { id: recordId }
    }).then(res => {
      if (res.data.code === 0) {
        ElMessage.success('删除成功')

        // 立即从当前显示的列表中移除该记录（无需等待后端响应）
        const index = currentExamRecords.value.findIndex(record => record.id === recordId)
        if (index !== -1) {
          currentExamRecords.value.splice(index, 1)
        }

        // 刷新当前用户的考试记录列表
        refreshCurrentExamRecords()

        // 同时更新主页面的用户列表数据
        getData()
      } else {
        ElMessage.error('删除失败: ' + res.data.msg)
      }
    }).catch(err => {
      ElMessage.error('删除失败')
      console.error("删除考试记录失败:", err)
    })
  }).catch(() => {
    // 用户取消删除
  })
}

// 组件挂载时获取数据
onMounted(() => {
  getData()
})
</script>

<style scoped>
.exam-record-container {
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

.search-icon {
  color: #909399;
}

.search-btn, .reset-btn {
  padding: 8px 16px;
}

.pagination {
  margin-top: 20px;
  text-align: center;
  padding: 10px 0;
}

.exam-record-content {
  padding: 20px;
}

.exam-record-header {
  display: flex;
  flex-direction: column;
  margin-bottom: 20px;
}

.add-record-btn {
  padding: 8px 16px;
}

.avatar-img {
  width: 50px;
  height: 50px;
  border-radius: 50%;
  object-fit: cover;
  border: 1px solid #eee;
}

.exam-record-pagination {
  margin-top: 20px;
  text-align: center;
  padding: 10px 0;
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
  
  .exam-record-header {
    justify-content: center;
  }
}

/* 操作栏样式 */
.operation-btn-group {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
}

.detail-btn,
.edit-btn,
.delete-btn {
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

/* 固定列样式 */
.el-table__fixed-right {
  height: 100% !important;
  box-shadow: -5px 0 10px rgba(0, 0, 0, 0.1);
}

/* 移动端确保操作栏可见 */
@media (max-width: 768px) {
  .el-table__fixed-right {
    position: sticky !important;
    right: 0;
    z-index: 10;
  }

  .detail-btn, .edit-btn, .delete-btn {
    flex: 1;
    min-width: 60px;
    padding: 5px 8px;
    font-size: 12px;
  }
}
</style>