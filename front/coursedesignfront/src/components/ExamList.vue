<template>
  <div class="exam-list-container">
    <el-card class="page-header">
      <h2>考试列表</h2>
    </el-card>

    <!-- 搜索栏 -->
    <el-card class="search-card">
      <el-form :inline="true" :model="searchForm" class="search-form">
        <el-form-item label="考试名称">
          <el-input
            v-model="searchForm.name"
            placeholder="请输入考试名称"
            clearable
            @clear="handleSearch"
            @keyup.enter="handleSearch"
            style="width: 180px;"
          />
        </el-form-item>
        <el-form-item label="考试地点">
          <el-input
            v-model="searchForm.examPlace"
            placeholder="请输入考试地点"
            clearable
            @clear="handleSearch"
            @keyup.enter="handleSearch"
            style="width: 150px;"
          />
        </el-form-item>
        <el-form-item label="考试状态">
          <el-select
            v-model="searchForm.status"
            placeholder="请选择"
            clearable
            @change="handleSearch"
            style="width: 120px;"
          >
            <el-option label="未开始" :value="0"></el-option>
            <el-option label="进行中" :value="1"></el-option>
            <el-option label="已结束" :value="2"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="handleSearch">搜索</el-button>
          <el-button @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 标签页 -->
    <el-card class="exam-list-card">
      <template #header>
        <div class="card-header">
          
          <el-radio-group v-model="activeTab" @change="handleTabChange" class="tab-group">
            <el-radio-button label="all">全部</el-radio-button>
            <el-radio-button label="completed">已完成</el-radio-button>
            <el-radio-button label="uncompleted">未完成</el-radio-button>
          </el-radio-group>
        </div>
      </template>

      <el-table
        v-loading="loading"
        :data="examList"
        style="width: 100%"
        empty-text="暂无考试数据"
      >
        <el-table-column prop="name" label="考试名称" min-width="200">
          <template #default="scope">
            <el-link type="primary" :underline="false">
              {{ scope.row.name }}
            </el-link>
          </template>
        </el-table-column>

        <el-table-column prop="paper.name" label="试卷名称" min-width="150">
          <template #default="scope">
            {{ scope.row.paper?.name || '未分配试卷' }}
          </template>
        </el-table-column>

        <el-table-column prop="status" label="考试状态" width="100" align="center">
          <template #default="scope">
            <el-tag :type="getStatusType(scope.row.status, scope.row)">
              {{ getStatusText(scope.row.status, scope.row) }}
            </el-tag>
          </template>
        </el-table-column>

        <el-table-column prop="examPlace" label="考试地点" width="120">
          <template #default="scope">
            {{ scope.row.examPlace || '线上考试' }}
          </template>
        </el-table-column>

        <el-table-column prop="startTime" label="开始时间" width="180" align="center">
          <template #default="scope">
            {{ formatDateTime(scope.row.startTime) }}
          </template>
        </el-table-column>

        <el-table-column prop="endTime" label="结束时间" width="180" align="center">
          <template #default="scope">
            {{ formatDateTime(scope.row.endTime) }}
          </template>
        </el-table-column>

        <el-table-column prop="totalTime" label="考试时长" width="100" align="center">
          <template #default="scope">
            {{ scope.row.totalTime }}分钟
          </template>
        </el-table-column>

        <el-table-column prop="paper.totalScore" label="总分" width="80" align="center">
          <template #default="scope">
            {{ scope.row.paper?.totalScore || 100 }}
          </template>
        </el-table-column>

        <el-table-column label="操作" width="200" align="center" fixed="right">
          <template #default="scope">
            <!-- 根据标签页和考试状态显示不同的按钮 -->
            <!-- 已完成标签页：显示查看详情 -->
            <el-button
              v-if="activeTab === 'completed'"
              type="success"
              size="small"
              @click="handleViewExamDetail(scope.row)"
            >
              查看详情
            </el-button>
            <!-- 其他标签页的进行中考试且未完成：显示进入考试 -->
            <el-button
              v-else-if="getExamStatusByTime(scope.row) === 1 && !isExamCompleted(scope.row)"
              type="primary"
              size="small"
              @click="handleEnterExam(scope.row)"
            >
              进入考试
            </el-button>
            <!-- 其他标签页的已完成考试：也显示查看详情 -->
            <el-button
              v-else-if="isExamCompleted(scope.row)"
              type="success"
              size="small"
              @click="handleViewExamDetail(scope.row)"
            >
              查看详情
            </el-button>
            <!-- 已结束的考试显示未参与按钮 -->
            <el-button
              v-else-if="getExamStatusByTime(scope.row) === 2"
              type="info"
              size="small"
              disabled
            >
              未参与
            </el-button>
            <!-- 未开始的考试显示未开始按钮 -->
            <el-button
              v-else-if="getExamStatusByTime(scope.row) === 0"
              type="warning"
              size="small"
              disabled
            >
              未开始
            </el-button>
            <!-- 未知状态 -->
            <el-button
              v-else
              type="info"
              size="small"
              disabled
            >
              状态未知
            </el-button>
          </template>
        </el-table-column>
      </el-table>

      <!-- 分页 -->
      <div class="pagination-container">
        <el-pagination
          v-model:current-page="pagination.pageNum"
          v-model:page-size="pagination.pageSize"
          :page-sizes="[10, 20, 50, 100]"
          :total="pagination.total"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="handleSizeChange"
          @current-change="handleCurrentChange"
        />
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import request from '../api/request.js'

// 组件名称
const name = 'ExamList'

// 路由
const router = useRouter()

// 响应式数据
const loading = ref(false)
const examList = ref([])
const searchForm = ref({
  name: '',
  examPlace: '',
  status: null
})
const pagination = ref({
  pageNum: 1,
  pageSize: 10,
  total: 0
})

const completedExams = ref(new Set()) // 存储已完成考试的ID
const activeTab = ref('all') // 当前选中的标签页
const statusTimer = ref(null)
const userId = ref(localStorage.getItem('userId'))
const userExamRecords = ref([]) // 存储用户考试记录


// 生命周期
onMounted(() => {
  // 先获取用户考试记录，再获取考试列表
  fetchUserExamRecords()
  fetchExamList()

  // 设置定时器，每30秒刷新一次考试状态
  statusTimer.value = setInterval(() => {
    // 强制更新视图，使状态标签和按钮实时更新
    fetchExamList()
  }, 30000)
})

onUnmounted(() => {
  // 清理定时器
  if (statusTimer.value) {
    clearInterval(statusTimer.value)
  }
})

// 获取考试列表
const fetchExamList = () => {
  loading.value = true

  let url = 'http://127.0.0.1:8080/examArrangement/getAvailableExams'
  let params = {
    pageNum: pagination.value.pageNum,
    pageSize: pagination.value.pageSize
  }

  // 根据标签页类型调整API和参数
  if (activeTab.value === 'completed') {
    url = 'http://127.0.0.1:8080/examArrangement/getExamsByStatus'
    params = {
      pageNum: pagination.value.pageNum,
      pageSize: pagination.value.pageSize,
      status: 'completed', // 已完成
      userId: userId.value
    }
  } else if (activeTab.value === 'uncompleted') {
    url = 'http://127.0.0.1:8080/examArrangement/getExamsByStatus'
    params = {
      pageNum: pagination.value.pageNum,
      pageSize: pagination.value.pageSize,
      status: 'uncompleted', // 未完成
      userId: userId.value
    }
  }

  request({
    method: 'get',
    url: url,
    params: params
  }).then(res => {
    if (res.data.code === 0 && res.data.data) {
      let list = res.data.data.list || []
      // 应用排序
      examList.value = sortExamList(list)
      pagination.value.total = res.data.data.total || 0
    } else {
      ElMessage.error('获取考试列表失败: ' + res.data.msg)
    }
  }).catch(err => {
    console.error('获取考试列表失败:', err)
    ElMessage.error('获取考试列表失败')
  }).finally(() => {
    loading.value = false
  })
}

// 标签页切换
const handleTabChange = (tab) => {
  // 重置分页
  pagination.value.pageNum = 1
  // 重新获取数据
  fetchExamList()
}

// 搜索考试
const handleSearch = () => {
  // 检查是否有任何搜索条件
  const hasSearchConditions = searchForm.value.name?.trim() ||
                                searchForm.value.examPlace?.trim() ||
                                searchForm.value.status !== null

  if (!hasSearchConditions) {
    fetchExamList()
    return
  }

  loading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/examArrangement/searchExamArrangementsByPage',
    params: {
      name: searchForm.value.name || '',
      pageNum: pagination.value.pageNum,
      pageSize: pagination.value.pageSize
    }
  }).then(res => {
    if (res.data.code === 0 && res.data.data) {
      let filteredList = (res.data.data.list || [])

      // 前端多条件过滤
      if (searchForm.value.name?.trim()) {
        filteredList = filteredList.filter(exam =>
          exam.name && exam.name.toLowerCase().includes(searchForm.value.name.toLowerCase().trim())
        )
      }

      if (searchForm.value.examPlace?.trim()) {
        filteredList = filteredList.filter(exam =>
          exam.examPlace && exam.examPlace.toLowerCase().includes(searchForm.value.examPlace.toLowerCase().trim())
        )
      }

      if (searchForm.value.status !== null) {
        filteredList = filteredList.filter(exam => {
          // 基于时间的实时状态
          const currentTimeBasedStatus = getExamStatusByTime(exam)
          return currentTimeBasedStatus === searchForm.value.status
        })
      }

      // 如果是"全部"标签页，显示所有未开始的考试
      // 如果是其他标签页，过滤逻辑已在fetchExamList中处理
      if (activeTab.value === 'all') {
        // 只显示未开始和进行中的考试（不包括已结束的）
        filteredList = filteredList.filter(exam => {
          const currentTimeBasedStatus = getExamStatusByTime(exam)
          return currentTimeBasedStatus === 0 || currentTimeBasedStatus === 1
        })
      }

      examList.value = sortExamList(filteredList)
      pagination.value.total = filteredList.length
    } else {
      ElMessage.error('搜索考试失败: ' + res.data.msg)
    }
  }).catch(err => {
    console.error('搜索考试失败:', err)
    ElMessage.error('搜索考试失败')
  }).finally(() => {
    loading.value = false
  })
}

// 重置搜索
const handleReset = () => {
  searchForm.value.name = ''
  searchForm.value.examPlace = ''
  searchForm.value.status = null
  pagination.value.pageNum = 1
  fetchExamList()
}

// 分页大小改变
const handleSizeChange = (val) => {
  pagination.value.pageSize = val
  pagination.value.pageNum = 1
  fetchExamList()
}

// 当前页改变
const handleCurrentChange = (val) => {
  pagination.value.pageNum = val
  fetchExamList()
}

// 进入考试
const handleEnterExam = async (exam) => {
  try {
    // 基于时间计算当前考试状态
    const currentTimeBasedStatus = getExamStatusByTime(exam)

    // 检查考试状态
    if (currentTimeBasedStatus === 2) {
      ElMessage.error('考试已结束，无法进入')
      return
    }

    if (currentTimeBasedStatus === 0) {
      ElMessage.error('考试尚未开始，无法进入')
      return
    }

    // 检查是否已完成该考试
    if (isExamCompleted(exam)) {
      ElMessage.warning('您已完成该考试，不能重复参加')
      return
    }

    await ElMessageBox.confirm(
      `确定要开始考试"${exam.name}"吗？考试开始后将不能暂停。`,
      '确认进入考试',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )

    // 跳转到考试页面
    router.push(`/user/exam/${exam.id}`)

  } catch (error) {
    // 用户取消操作
  }
}

// 继续考试
const handleContinueExam = async (exam) => {
  try {
    // 基于时间计算当前考试状态
    const currentTimeBasedStatus = getExamStatusByTime(exam)

    // 检查考试状态
    if (currentTimeBasedStatus === 2) {
      ElMessage.error('考试已结束，无法继续')
      return
    }

    if (currentTimeBasedStatus === 0) {
      ElMessage.error('考试尚未开始，无法继续')
      return
    }

    // 检查是否已完成该考试
    if (isExamCompleted(exam)) {
      ElMessage.warning('您已完成该考试，不能重复参加')
      return
    }

    await ElMessageBox.confirm(
      `确定要继续考试"${exam.name}"吗？`,
      '确认继续考试',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'info'
      }
    )

    // 跳转到考试页面
    router.push(`/user/exam/${exam.id}`)

  } catch (error) {
    // 用户取消操作
  }
}

// 查看考试详情
const handleViewExamDetail = async (exam) => {
  try {
    ElMessage.info('正在加载考试详情...')

    // 获取用户的已完成考试记录
    const res = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/examRecord/findExamRecordsByUserIdAndExamId',
      params: {
        userId: userId.value,
        examArrangementId: exam.id
      }
    })

    if (res.data.code === 0 && res.data.data && res.data.data.length > 0) {
      // 获取最新的已完成考试记录
      const completedRecord = res.data.data.find(record => record.status === 1)

      if (completedRecord) {
        // 跳转到考试结果页面
        router.push(`/user/examResult/${completedRecord.id}`)
      } else {
        ElMessage.warning('未找到该考试的完成记录')
      }
    } else {
      ElMessage.warning('未找到该考试的完成记录')
    }
  } catch (error) {
    console.error('获取考试详情失败:', error)
    ElMessage.error('获取考试详情失败，请重试')
  }
}

// 根据时间计算考试状态
const getExamStatusByTime = (exam) => {
  const now = new Date().getTime()
  const startTime = exam.startTime ? new Date(exam.startTime).getTime() : 0
  const endTime = exam.endTime ? new Date(exam.endTime).getTime() : 0

  if (!startTime || startTime > now) {
    return 0  // 未开始
  } else if (!endTime || endTime > now) {
    return 1  // 进行中
  } else {
    return 2  // 已结束
  }
}

// 获取状态类型
const getStatusType = (status, exam) => {
  // 如果有时间信息，优先使用时间计算的状态
  if (exam && (exam.startTime || exam.endTime)) {
    const timeBasedStatus = getExamStatusByTime(exam)
    switch (timeBasedStatus) {
      case 0:
        return 'info'  // 未开始
      case 1:
        return 'success'  // 进行中
      case 2:
        return 'danger'  // 已结束
      default:
        return 'info'
    }
  }

  // 否则使用数据库中的状态
  switch (status) {
    case 0:
      return 'info'  // 未开始
    case 1:
      return 'success'  // 进行中
    case 2:
      return 'danger'  // 已结束
    default:
      return 'info'
  }
}

// 获取状态文本
const getStatusText = (status, exam) => {
  // 如果有时间信息，优先使用时间计算的状态
  if (exam && (exam.startTime || exam.endTime)) {
    const timeBasedStatus = getExamStatusByTime(exam)
    switch (timeBasedStatus) {
      case 0:
        return '未开始'
      case 1:
        return '进行中'
      case 2:
        return '已结束'
      default:
        return '未知'
    }
  }

  // 否则使用数据库中的状态
  switch (status) {
    case 0:
      return '未开始'
    case 1:
      return '进行中'
    case 2:
      return '已结束'
    default:
      return '未知'
  }
}


// 从localStorage中获取用户ID
const getUserIdFromToken = () => {
  const userInfo = localStorage.getItem('userInfo')
  if (userInfo) {
    try {
      const user = JSON.parse(userInfo)
      return user.id || user.userId
    } catch (error) {
      console.error('解析用户信息失败:', error)
    }
  }

  // 如果没有用户信息，尝试从token解析
  const token = localStorage.getItem('token')
  if (token) {
    try {
      // 简单的JWT解析（仅用于演示）
      const payload = token.split('.')[1]
      if (payload) {
        const decoded = JSON.parse(atob(payload))
        return decoded.userId || decoded.id
      }
    } catch (error) {
      console.error('解析token失败:', error)
    }
  }

  // 默认返回测试用户ID（实际使用时应该移除）
  return 1
}

// 获取用户考试记录
const fetchUserExamRecords = async () => {
  if (!userId.value) {
    console.log('用户ID不存在，跳过获取考试记录')
    return
  }

  try {
    const res = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/examRecord/findExamRecordsByUserId',
      params: {
        userId: userId.value
      }
    })

    if (res.data.code === 0 && res.data.data) {
      // 处理返回的数据
      let records = []
      if (Array.isArray(res.data.data)) {
        records = res.data.data
      } else if (res.data.data.list) {
        records = res.data.data.list
      }

      userExamRecords.value = records

      // 构建已完成考试的ID集合
      const completedExamIds = new Set()
      records.forEach(record => {
        // 只包含状态为1（已完成）的考试记录
        if (record.status === 1 && record.examArrangementId) {
          completedExamIds.add(record.examArrangementId)
        }
      })

      completedExams.value = completedExamIds
      console.log('用户已完成考试数量:', completedExamIds.size)
      console.log('已完成考试ID:', Array.from(completedExamIds))
    }
  } catch (error) {
    console.error('获取用户考试记录失败:', error)
  }
}

// 判断考试是否已完成
const isExamCompleted = (exam) => {
  // 只有真正参加并提交过考试的用户才算已完成
  // 不能仅凭考试时间判断
  return completedExams.value.has(exam.id)
}

// 格式化日期时间
const formatDateTime = (dateTime) => {
  if (!dateTime) return '-'
  const date = new Date(dateTime)
  return date.toLocaleString('zh-CN', {
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
    hour: '2-digit',
    minute: '2-digit'
  })
}

// 获取操作类型优先级（用于排序）
const getOperationPriority = (exam) => {
  // 检查是否已完成
  if (isExamCompleted(exam)) {
    return 1 // 查看详情
  }

  // 检查当前状态
  const status = getExamStatusByTime(exam)
  if (status === 1) {
    return 0 // 进入考试 - 最高优先级
  } else if (status === 0) {
    return 2 // 未开始
  } else {
    return 3 // 已结束
  }
}

// 获取状态优先级（用于排序）
const getStatusPriority = (status) => {
  // 进行中 > 未开始 > 已结束
  switch (status) {
    case 1: return 0 // 进行中 - 最高优先级
    case 0: return 1 // 未开始 - 次优先级
    case 2: return 2 // 已结束 - 最低优先级
    default: return 3
  }
}

// 考试列表排序函数
const sortExamList = (list) => {
  return [...list].sort((a, b) => {
    // 第一优先级：按考试状态排序
    const statusA = getExamStatusByTime(a)
    const statusB = getExamStatusByTime(b)
    const statusPriorityA = getStatusPriority(statusA)
    const statusPriorityB = getStatusPriority(statusB)

    if (statusPriorityA !== statusPriorityB) {
      return statusPriorityA - statusPriorityB
    }

    // 第二优先级：按操作类型排序
    const operationPriorityA = getOperationPriority(a)
    const operationPriorityB = getOperationPriority(b)

    if (operationPriorityA !== operationPriorityB) {
      return operationPriorityA - operationPriorityB
    }

    // 第三优先级：按开始时间排序（晚的排前面，降序）
    const timeA = a.startTime ? new Date(a.startTime).getTime() : 0
    const timeB = b.startTime ? new Date(b.startTime).getTime() : 0

    return timeB - timeA // 降序，晚的排前面
  })
}
</script>

<style scoped>
.exam-list-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: 100vh;
}

.page-header {
  margin-bottom: 20px;
}

.page-header h2 {
  margin: 0 0 10px 0;
  color: #333;
}

.page-header p {
  margin: 0;
  color: #666;
}

.search-card {
  margin-bottom: 20px;
}

.search-form {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 10px;
}

.exam-list-card {
  margin-bottom: 20px;
}

.pagination-container {
  display: flex;
  justify-content: flex-start;
  margin-top: 20px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 20px;
}

.card-header h3 {
  margin: 0;
  color: #333;
  font-size: 18px;
  font-weight: 600;
}

.tab-group {
  display: flex;
  gap: 0;
}

.tab-group :deep(.el-radio-button__inner) {
  padding: 8px 20px;
  border-radius: 4px 0 0 4px;
}

.tab-group :deep(.el-radio-button:first-child .el-radio-button__inner) {
  border-radius: 4px 0 0 4px;
}

.tab-group :deep(.el-radio-button:last-child .el-radio-button__inner) {
  border-radius: 0 4px 4px 0;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .exam-list-container {
    padding: 10px;
  }

  .search-form {
    flex-direction: column;
    align-items: stretch;
  }

  .el-form-item {
    margin-bottom: 10px;
  }
}
</style>