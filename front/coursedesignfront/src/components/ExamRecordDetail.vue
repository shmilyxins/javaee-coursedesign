<template>
  <div class="exam-record-detail-container">
    <el-card class="main-card">
      <template #header>
        <div class="card-header">
          <h2>考试记录详情</h2>
          <el-button @click="goBack" type="primary" plain>返回</el-button>
        </div>
      </template>
      
      <!-- 考试记录基本信息 -->
      <el-descriptions :column="2" border>
        <el-descriptions-item label="记录ID">{{ examRecord.id }}</el-descriptions-item>
        <el-descriptions-item label="用户">{{ examRecord.user?.username || '未知用户' }}</el-descriptions-item>
        <el-descriptions-item label="试卷名称">{{ examRecord.paperName || '未知试卷' }}</el-descriptions-item>
        <el-descriptions-item label="考试类型">
          <el-tag :type="getExamTypeType(examRecord.examType)">
            {{ getExamTypeText(examRecord.examType) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="总分">{{ examRecord.totalScore || 0 }}</el-descriptions-item>
        <el-descriptions-item label="用户得分">{{ examRecord.userScore || 0 }}</el-descriptions-item>
        <el-descriptions-item label="题目数">{{ examRecord.questionCount || 0 }}</el-descriptions-item>
        <el-descriptions-item label="正确数">{{ examRecord.correctCount || 0 }}</el-descriptions-item>
        <el-descriptions-item label="开始时间">{{ formatDateTime(examRecord.startTime) }}</el-descriptions-item>
        <el-descriptions-item label="结束时间">{{ formatDateTime(examRecord.endTime) }}</el-descriptions-item>
        <el-descriptions-item label="用时">{{ formatTimeUsed(examRecord.timeUsed) }}</el-descriptions-item>
        <el-descriptions-item label="状态">
          <el-tag :type="getRecordStatusType(examRecord.status)">
            {{ getRecordStatusText(examRecord.status) }}
          </el-tag>
        </el-descriptions-item>
        <el-descriptions-item label="创建时间">{{ formatDateTime(examRecord.createTime) }}</el-descriptions-item>
        <el-descriptions-item label="更新时间">{{ formatDateTime(examRecord.updateTime) }}</el-descriptions-item>
      </el-descriptions>
      
      <!-- 用户答案列表 -->
      <div class="answers-section">
        <h3>答题详情</h3>
        <el-table 
          :data="userAnswersList" 
          border 
          style="width: 100%"
          :header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
          v-loading="loading"
        >
          <el-table-column prop="questionId" label="题目ID" width="80" align="center"></el-table-column>
          <el-table-column label="题目内容" min-width="200">
            <template #default="scope">
              <div class="question-content">{{ getQuestionContent(scope.row.questionId) }}</div>
            </template>
          </el-table-column>
          <el-table-column prop="userAnswer" label="用户答案" width="120" align="center"></el-table-column>
          <el-table-column prop="correctAnswer" label="正确答案" width="120" align="center"></el-table-column>
          <el-table-column label="是否正确" width="100" align="center">
            <template #default="scope">
              <el-tag :type="scope.row.isCorrect ? 'success' : 'danger'">
                {{ scope.row.isCorrect ? '正确' : '错误' }}
              </el-tag>
            </template>
          </el-table-column>
          <el-table-column prop="score" label="得分" width="80" align="center"></el-table-column>
          <el-table-column prop="questionScore" label="题目分值" width="100" align="center"></el-table-column>
        </el-table>
      </div>
      
      <!-- 统计信息 -->
      <div class="statistics-section">
        <h3>统计信息</h3>
        <el-row :gutter="20">
          <el-col :span="6">
            <el-card class="stat-card">
              <div class="stat-item">
                <div class="stat-label">正确率</div>
                <div class="stat-value">{{ getAccuracyRate() }}%</div>
              </div>
            </el-card>
          </el-col>
          <el-col :span="6">
            <el-card class="stat-card">
              <div class="stat-item">
                <div class="stat-label">得分率</div>
                <div class="stat-value">{{ getScoreRate() }}%</div>
              </div>
            </el-card>
          </el-col>
          <el-col :span="6">
            <el-card class="stat-card">
              <div class="stat-item">
                <div class="stat-label">正确题数</div>
                <div class="stat-value">{{ examRecord.correctCount || 0 }}/{{ examRecord.questionCount || 0 }}</div>
              </div>
            </el-card>
          </el-col>
          <el-col :span="6">
            <el-card class="stat-card">
              <div class="stat-item">
                <div class="stat-label">总得分</div>
                <div class="stat-value">{{ examRecord.userScore || 0 }}/{{ examRecord.totalScore || 0 }}</div>
              </div>
            </el-card>
          </el-col>
        </el-row>
      </div>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import request from '../api/request.js'
import { ElMessage } from 'element-plus'

const route = useRoute()
const router = useRouter()

// 数据相关
const examRecord = ref({
  id: 0,
  userId: 0,
  paperId: 0,
  paperName: '',
  examType: 1,
  totalScore: 0,
  userScore: 0,
  questionCount: 0,
  correctCount: 0,
  startTime: null,
  endTime: null,
  timeUsed: 0,
  status: 0,
  createTime: null,
  updateTime: null,
  userAnswers: [],
  user: {},
  paper: {}
})

// 题目内容缓存
const questionContentCache = ref({})

// 加载状态
const loading = ref(false)

// 计算属性：处理userAnswers数组
const userAnswersList = computed(() => {
  return examRecord.value.userAnswers || []
})

// 获取考试记录详情
function getExamRecordDetail() {
  const recordId = route.query.id
  if (!recordId) {
    ElMessage.error('缺少考试记录ID参数')
    return
  }
  
  loading.value = true
  request({
    method: 'get',
    url: `http://127.0.0.1:8080/examRecord/findExamRecordById?id=${recordId}`
  }).then(res => {
    if (res.data.code === 0) {
      examRecord.value = res.data.data || {}
      console.log('考试记录详情:', examRecord.value)
      
      // 验证userAnswers数据
      if (examRecord.value.userAnswers && Array.isArray(examRecord.value.userAnswers)) {
        console.log('用户答案数量:', examRecord.value.userAnswers.length)
        // 预加载所有题目内容
        preloadQuestionContents()
      } else {
        console.log('用户答案数据无效或为空')
      }
    } else {
      ElMessage.error('获取考试记录详情失败: ' + res.data.msg)
    }
  }).catch(err => {
    ElMessage.error('获取考试记录详情失败')
    console.error("获取考试记录详情失败:", err)
  }).finally(() => {
    loading.value = false
  })
}

// 预加载所有题目内容
function preloadQuestionContents() {
  if (!examRecord.value.userAnswers || examRecord.value.userAnswers.length === 0) {
    console.log('没有用户答案数据')
    return
  }
  
  // 获取所有题目ID
  const questionIds = examRecord.value.userAnswers.map(answer => {
    console.log('用户答案对象:', answer)
    return answer.questionId
  })
  
  console.log('提取的题目ID列表:', questionIds)
  
  // 过滤掉无效的题目ID
  const validQuestionIds = questionIds.filter(id => id && id !== 'undefined' && id !== 'null')
  
  if (validQuestionIds.length === 0) {
    console.log('没有有效的题目ID')
    return
  }
  
  // 批量获取题目内容
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/findQuestionsByIds',
    params: { ids: validQuestionIds.join(',') }
  }).then(res => {
    if (res.data.code === 0) {
      // 将题目内容缓存起来
      const questions = res.data.questions || []
      questions.forEach(question => {
        questionContentCache.value[question.id] = question.content
      })
      // 强制更新视图
      examRecord.value = { ...examRecord.value }
    } else {
      ElMessage.error('获取题目内容失败: ' + res.data.msg)
    }
  }).catch(err => {
    ElMessage.error('获取题目内容失败')
    console.error("获取题目内容失败:", err)
  })
}

// 获取题目内容（从缓存或后端获取）
function getQuestionContent(questionId) {
  // 检查questionId是否有效
  if (!questionId || questionId === 'undefined' || questionId === 'null') {
    return '题目ID无效'
  }
  
  // 如果缓存中有，直接返回
  if (questionContentCache.value[questionId]) {
    return questionContentCache.value[questionId]
  }
  
  // 如果缓存中没有，从后端获取
  request({
    method: 'get',
    url: `http://127.0.0.1:8080/findQuestionById?id=${questionId}`
  }).then(res => {
    if (res.data.code === 0) {
      const question = res.data.data
      if (question) {
        questionContentCache.value[questionId] = question.content
        // 强制更新视图
        examRecord.value = { ...examRecord.value }
      }
    }
  }).catch(err => {
    console.error("获取题目内容失败:", err)
    questionContentCache.value[questionId] = '获取题目内容失败'
  })
  
  return '加载中...'
}

// 格式化日期时间
function formatDateTime(date) {
  if (!date) return ''
  return new Date(date).toLocaleString('zh-CN')
}

// 格式化用时
function formatTimeUsed(seconds) {
  if (!seconds) return '0秒'
  const minutes = Math.floor(seconds / 60)
  const remainingSeconds = seconds % 60
  if (minutes > 0) {
    return `${minutes}分${remainingSeconds}秒`
  }
  return `${remainingSeconds}秒`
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

// 计算正确率
function getAccuracyRate() {
  if (!examRecord.value.questionCount) return 0
  return ((examRecord.value.correctCount / examRecord.value.questionCount) * 100).toFixed(2)
}

// 计算得分率
function getScoreRate() {
  if (!examRecord.value.totalScore) return 0
  return ((examRecord.value.userScore / examRecord.value.totalScore) * 100).toFixed(2)
}

// 返回上一页
function goBack() {
  router.go(-1)
}

// 组件挂载时获取数据
onMounted(() => {
  getExamRecordDetail()
})
</script>

<style scoped>
.exam-record-detail-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: 100vh;
}

.main-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.08);
  border-radius: 6px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.answers-section, .statistics-section {
  margin-top: 30px;
}

.answers-section h3, .statistics-section h3 {
  margin: 0 0 15px 0;
  color: #333;
  border-left: 4px solid #409eff;
  padding-left: 10px;
}

.question-content {
  text-align: left;
  white-space: normal;
  word-break: break-all;
}

.stat-card {
  text-align: center;
}

.stat-item {
  padding: 20px 0;
}

.stat-label {
  font-size: 14px;
  color: #666;
  margin-bottom: 5px;
}

.stat-value {
  font-size: 20px;
  font-weight: bold;
  color: #333;
}

.el-row {
  margin-bottom: 20px;
}
</style>