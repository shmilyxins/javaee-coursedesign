<template>
  <div class="exam-list-container">
    <el-card class="page-header">
      <h2>考试列表</h2>
      <p>以下是您可以参加的考试</p>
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
          />
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="handleSearch">搜索</el-button>
          <el-button @click="handleReset">重置</el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 考试列表 -->
    <el-card class="exam-list-card">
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
            <!-- 计算当前考试的实际状态 -->
            <el-button
              v-if="getExamStatusByTime(scope.row) === 1 && !isExamCompleted(scope.row)"
              type="primary"
              size="small"
              @click="handleEnterExam(scope.row)"
            >
              进入考试
            </el-button>
            <!-- 已完成的考试显示已完成按钮 -->
            <el-button
              v-else-if="isExamCompleted(scope.row)"
              type="success"
              size="small"
              disabled
            >
              已完成
            </el-button>
            <!-- 已结束的考试显示已结束按钮 -->
            <el-button
              v-else-if="getExamStatusByTime(scope.row) === 2"
              type="info"
              size="small"
              disabled
            >
              已结束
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
  name: ''
})
const pagination = ref({
  pageNum: 1,
  pageSize: 10,
  total: 0
})

const completedExams = ref(new Set())
const statusTimer = ref(null)


// 生命周期
onMounted(() => {
  fetchExamList()
  // 暂时注释掉获取已完成考试，避免500错误
  // fetchCompletedExams()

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
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/examArrangement/getAvailableExams',
    params: {
      pageNum: pagination.value.pageNum,
      pageSize: pagination.value.pageSize
    }
  }).then(res => {
    if (res.data.code === 0 && res.data.data) {
      examList.value = res.data.data.list || []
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

// 搜索考试
const handleSearch = () => {
  if (!searchForm.value.name) {
    fetchExamList()
    return
  }

  loading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/examArrangement/searchExamArrangementsByPage',
    params: {
      name: searchForm.value.name,
      pageNum: pagination.value.pageNum,
      pageSize: pagination.value.pageSize
    }
  }).then(res => {
    if (res.data.code === 0 && res.data.data) {
      // 过滤出未开始和进行中的考试
      const filteredList = (res.data.data.list || []).filter(
        exam => exam.status === 0 || exam.status === 1
      )
      examList.value = filteredList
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

// 获取用户已完成的考试
const fetchCompletedExams = () => {
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/examRecord/findExamRecordsByUserId',
    params: {
      userId: getUserIdFromToken()
    }
  }).then(res => {
    if (res.data.code === 0 && res.data.data) {
      const completed = new Set()
      // 根据后端返回的数据结构来处理
      let records = []
      if (Array.isArray(res.data.data)) {
        records = res.data.data // 直接是数组
      } else if (res.data.data.list) {
        records = res.data.data.list // 分页数据中的list
      }

      records.forEach(record => {
        // 如果考试记录已完成，且有关联的试卷ID，则认为该考试已完成
        // 注意：这里使用paperId作为标识，实际可能需要根据业务逻辑调整
        if (record.status === 1 && record.paperId) {
          // 暂时使用paperId来标记已完成，因为examArrangementId可能为空
          completed.add(record.paperId)
        }
      })
      completedExams.value = completed
    }
  }).catch(err => {
    console.error('获取已完成考试失败:', err)
  })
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

// 判断考试是否已完成
const isExamCompleted = (exam) => {
  // 暂时返回false，让所有考试都能进入
  // 后续可以基于考试状态或其他逻辑来判断
  return false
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
  justify-content: flex-end;
  margin-top: 20px;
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