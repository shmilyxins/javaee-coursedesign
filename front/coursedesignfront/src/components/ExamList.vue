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
            <el-tag :type="getStatusType(scope.row.status)">
              {{ getStatusText(scope.row.status) }}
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
            <el-button
              v-if="scope.row.status === 0"
              type="primary"
              size="small"
              @click="handleEnterExam(scope.row)"
            >
              进入考试
            </el-button>
            <el-button
              v-else-if="scope.row.status === 1"
              type="success"
              size="small"
              @click="handleContinueExam(scope.row)"
            >
              继续考试
            </el-button>
            <el-button
              v-else
              type="info"
              size="small"
              disabled
            >
              已结束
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
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import axios from 'axios'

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

// API基础URL
const API_BASE_URL = 'http://localhost:8080'

// 生命周期
onMounted(() => {
  fetchExamList()
})

// 获取考试列表
const fetchExamList = async () => {
  loading.value = true
  try {
    const response = await axios.get(`${API_BASE_URL}/examArrangement/getAvailableExams`, {
      params: {
        pageNum: pagination.value.pageNum,
        pageSize: pagination.value.pageSize
      }
    })

    if (response.data.code === 0 && response.data.data) {
      examList.value = response.data.data.list || []
      pagination.value.total = response.data.data.total || 0
    } else {
      ElMessage.error(response.data.msg || '获取考试列表失败')
    }
  } catch (error) {
    console.error('获取考试列表失败:', error)
    ElMessage.error('网络错误，获取考试列表失败')
  } finally {
    loading.value = false
  }
}

// 搜索考试
const handleSearch = async () => {
  if (!searchForm.value.name) {
    fetchExamList()
    return
  }

  loading.value = true
  try {
    const response = await axios.get(`${API_BASE_URL}/examArrangement/searchExamArrangementsByPage`, {
      params: {
        name: searchForm.value.name,
        pageNum: pagination.value.pageNum,
        pageSize: pagination.value.pageSize
      }
    })

    if (response.data.code === 0 && response.data.data) {
      // 过滤出未开始和进行中的考试
      const filteredList = (response.data.data.list || []).filter(
        exam => exam.status === 0 || exam.status === 1
      )
      examList.value = filteredList
      pagination.value.total = filteredList.length
    } else {
      ElMessage.error(response.data.msg || '搜索考试失败')
    }
  } catch (error) {
    console.error('搜索考试失败:', error)
    ElMessage.error('网络错误，搜索考试失败')
  } finally {
    loading.value = false
  }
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
    await ElMessageBox.confirm(
      `确定要开始考试"${exam.name}"吗？考试开始后将不能暂停。`,
      '确认进入考试',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )

    // 这里可以跳转到考试页面
    // 需要创建一个考试页面组件
    ElMessage.success('进入考试')
    // router.push(`/user/exam/${exam.id}`)

  } catch (error) {
    // 用户取消操作
  }
}

// 继续考试
const handleContinueExam = async (exam) => {
  try {
    await ElMessageBox.confirm(
      `确定要继续考试"${exam.name}"吗？`,
      '确认继续考试',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'info'
      }
    )

    ElMessage.success('继续考试')
    // router.push(`/user/exam/${exam.id}`)

  } catch (error) {
    // 用户取消操作
  }
}

// 获取状态类型
const getStatusType = (status) => {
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
const getStatusText = (status) => {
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