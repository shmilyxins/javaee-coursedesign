<template>
  <div class="exam-result-container">
    <el-card class="result-header">
      <div class="header-content">
        <h1 class="result-title">考试成绩</h1>
        <div class="exam-basic-info">
          <h2>{{ examName }}</h2>
          <p class="exam-time">提交时间：{{ formatDateTime(resultData.examRecord?.endTime) }}</p>
        </div>
      </div>
      <div class="header-actions">
        <el-button @click="goBack" size="large">
          <i class="el-icon-back"></i>
          返回
        </el-button>
        <el-button type="primary" @click="viewDetailedReport" size="large">
          <i class="el-icon-document"></i>
          查看详细报告
        </el-button>
      </div>
    </el-card>

    <!-- 成绩概览 -->
    <el-card class="score-overview">
      <div class="score-display">
        <div class="circular-progress">
          <el-progress
            type="circle"
            :percentage="scorePercentage"
            :color="progressColor"
            :width="180"
            :stroke-width="12"
          >
            <template #default="{ percentage }">
              <div class="progress-content">
                <div class="score-number">{{ resultData.totalScore }}</div>
                <div class="score-total">/ {{ resultData.examRecord?.totalScore || 0 }}分</div>
                <div class="score-percentage">{{ percentage }}%</div>
              </div>
            </template>
          </el-progress>
        </div>

        <div class="score-info">
          <div class="status-badge">
            <el-tag :type="statusTagType" size="large" class="status-tag">
              <i class="el-icon-success" v-if="resultData.passStatus === '通过'"></i>
              <i class="el-icon-error" v-else></i>
              {{ resultData.passStatus }}
            </el-tag>
          </div>

          <div class="score-details">
            <div class="detail-item">
              <span class="label">正确题数：</span>
              <span class="value correct">{{ correctCount }}题</span>
            </div>
            <div class="detail-item">
              <span class="label">错误题数：</span>
              <span class="value wrong">{{ wrongCount }}题</span>
            </div>
            <div class="detail-item">
              <span class="label">正确率：</span>
              <span class="value">{{ accuracyPercentage }}%</span>
            </div>
            <div class="detail-item">
              <span class="label">考试时长：</span>
              <span class="value">{{ examDuration }}</span>
            </div>
          </div>
        </div>
      </div>
    </el-card>

    <!-- 题目分析 -->
    <el-card class="question-analysis">
      <template #header>
        <div class="card-header">
          <h3>答题情况分析</h3>
          <div class="analysis-tabs">
            <el-button-group>
              <el-button
                :type="activeTab === 'overview' ? 'primary' : ''"
                @click="activeTab = 'overview'"
              >
                总览
              </el-button>
              <el-button
                :type="activeTab === 'correct' ? 'primary' : ''"
                @click="activeTab = 'correct'"
              >
                正确题目 ({{ correctCount }})
              </el-button>
              <el-button
                :type="activeTab === 'wrong' ? 'primary' : ''"
                @click="activeTab = 'wrong'"
              >
                错误题目 ({{ wrongCount }})
              </el-button>
            </el-button-group>
          </div>
        </div>
      </template>

      <div class="analysis-content">
        <!-- 总览视图 -->
        <div v-if="activeTab === 'overview'" class="overview-content">
          <div class="question-grid">
            <div
              v-for="(question, index) in questionResults"
              :key="question.id"
              :class="[
                'question-item',
                {
                  'correct': question.isCorrect,
                  'wrong': !question.isCorrect
                }
              ]"
              @click="viewQuestionDetail(question, index)"
            >
              <div class="question-number">{{ index + 1 }}</div>
              <div class="question-type">{{ getQuestionTypeText(question.type) }}</div>
              <div class="question-score">{{ question.score }}分</div>
              <div class="question-status">
                <i class="el-icon-success" v-if="question.isCorrect"></i>
                <i class="el-icon-error" v-else></i>
              </div>
            </div>
          </div>
        </div>

        <!-- 正确题目视图 -->
        <div v-else-if="activeTab === 'correct'" class="question-list">
          <div
            v-for="(question, index) in correctQuestions"
            :key="question.id"
            class="question-card correct"
          >
            <div class="question-header">
              <span class="question-index">题目 {{ question.originalIndex + 1 }}</span>
              <el-tag type="success" size="small">正确</el-tag>
              <span class="question-score">+{{ question.score }}分</span>
              <el-button
                @click.stop="toggleFavorite(question.id)"
                :type="favoriteQuestions[question.id] ? 'warning' : 'info'"
                size="small"
                text
                class="favorite-btn"
              >
                <el-icon class="favorite-icon">
                  <component :is="favoriteQuestions[question.id] ? StarFilled : Star" />
                </el-icon>
                {{ favoriteQuestions[question.id] ? '已收藏' : '收藏' }}
              </el-button>
            </div>
            <div class="question-content">
              <div class="question-text" v-html="question.content"></div>
              <div class="answer-info">
                <div class="user-answer">
                  <span class="label">您的答案：</span>
                  <span class="answer correct">{{ formatAnswer(question.userAnswer, question) }}</span>
                </div>
                <div class="correct-answer">
                  <span class="label">正确答案：</span>
                  <span class="answer">{{ formatAnswer(question.correctAnswer, question) }}</span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- 错误题目视图 -->
        <div v-else-if="activeTab === 'wrong'" class="question-list">
          <div
            v-for="(question, index) in wrongQuestions"
            :key="question.id"
            class="question-card wrong"
          >
            <div class="question-header">
              <span class="question-index">题目 {{ question.originalIndex + 1 }}</span>
              <el-tag type="danger" size="small">错误</el-tag>
              <span class="question-score">0分 ({{ question.score }}分)</span>
              <el-button
                @click.stop="toggleFavorite(question.id)"
                :type="favoriteQuestions[question.id] ? 'warning' : 'info'"
                size="small"
                text
                class="favorite-btn"
              >
                <el-icon class="favorite-icon">
                  <component :is="favoriteQuestions[question.id] ? StarFilled : Star" />
                </el-icon>
                {{ favoriteQuestions[question.id] ? '已收藏' : '收藏' }}
              </el-button>
            </div>
            <div class="question-content">
              <div class="question-text" v-html="question.content"></div>
              <div class="options-display" v-if="question.options">
                <div
                  v-for="option in parseOptions(question.options)"
                  :key="option.key"
                  :class="[
                    'option-item',
                    {
                      'correct-selected': isCorrectOption(option.key, question.correctAnswer),
                      'wrong-selected': isUserSelectedOption(option.key, question.userAnswer) &&
                                      !isCorrectOption(option.key, question.correctAnswer)
                    }
                  ]"
                >
                  <span class="option-key">{{ option.key }}.</span>
                  <span class="option-value" v-html="option.value"></span>
                  <span class="option-indicator">
                    <i class="el-icon-check" v-if="isCorrectOption(option.key, question.correctAnswer)"></i>
                    <i class="el-icon-close" v-else-if="isUserSelectedOption(option.key, question.userAnswer)"></i>
                  </span>
                </div>
              </div>
              <div class="answer-info">
                <div class="user-answer wrong">
                  <span class="label">您的答案：</span>
                  <span class="answer">{{ formatAnswer(question.userAnswer, question) }}</span>
                </div>
                <div class="correct-answer">
                  <span class="label">正确答案：</span>
                  <span class="answer correct">{{ formatAnswer(question.correctAnswer, question) }}</span>
                </div>
              </div>
              <div class="explanation" v-if="question.explanation">
                <div class="explanation-label">解析：</div>
                <div class="explanation-content" v-html="question.explanation"></div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </el-card>

    <!-- 题目详情对话框 -->
    <el-dialog
      v-model="questionDetailVisible"
      :title="`题目 ${currentQuestionIndex + 1} 详情`"
      width="80%"
      top="5vh"
      class="question-detail-dialog"
    >
      <div v-if="currentQuestion" class="question-detail">
        <div class="detail-header">
          <el-tag :type="currentQuestion.isCorrect ? 'success' : 'danger'">
            {{ currentQuestion.isCorrect ? '正确' : '错误' }}
          </el-tag>
          <span class="question-type">{{ getQuestionTypeText(currentQuestion.type) }}</span>
          <span class="question-score">{{ currentQuestion.score }}分</span>
        </div>

        <div class="detail-content">
          <div class="question-text" v-html="currentQuestion.content"></div>

          <div class="options-display" v-if="currentQuestion.options">
            <div
              v-for="option in parseOptions(currentQuestion.options)"
              :key="option.key"
              :class="[
                'option-item',
                {
                  'correct-selected': isCorrectOption(option.key, currentQuestion.correctAnswer),
                  'wrong-selected': isUserSelectedOption(option.key, currentQuestion.userAnswer) &&
                                  !isCorrectOption(option.key, currentQuestion.correctAnswer)
                }
              ]"
            >
              <span class="option-key">{{ option.key }}.</span>
              <span class="option-value" v-html="option.value"></span>
              <span class="option-indicator">
                <i class="el-icon-check" v-if="isCorrectOption(option.key, currentQuestion.correctAnswer)"></i>
                <i class="el-icon-close" v-else-if="isUserSelectedOption(option.key, currentQuestion.userAnswer)"></i>
              </span>
            </div>
          </div>

          <div class="answer-comparison">
            <div class="answer-row">
              <span class="label">您的答案：</span>
              <span :class="['answer', currentQuestion.isCorrect ? 'correct' : 'wrong']">
                {{ formatAnswer(currentQuestion.userAnswer, currentQuestion) }}
              </span>
            </div>
            <div class="answer-row">
              <span class="label">正确答案：</span>
              <span class="answer correct">{{ formatAnswer(currentQuestion.correctAnswer, currentQuestion) }}</span>
            </div>
          </div>

          <div class="explanation" v-if="currentQuestion.explanation">
            <div class="explanation-label">解析：</div>
            <div class="explanation-content" v-html="currentQuestion.explanation"></div>
          </div>
        </div>
      </div>

      <template #footer>
        <el-button @click="questionDetailVisible = false">关闭</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElLoading } from 'element-plus'
import { StarFilled, Star } from '@element-plus/icons-vue'
import request from '../api/request.js'

// 路由
const route = useRoute()
const router = useRouter()

// 响应式数据
const resultData = ref({
  examRecord: null,
  totalScore: 0,
  passStatus: '未通过'
})

const questionResults = ref([])
const activeTab = ref('overview')
const questionDetailVisible = ref(false)
const currentQuestion = ref(null)
const currentQuestionIndex = ref(0)
const favoriteQuestions = ref({}) // Track favorite status for each question: { questionId: boolean }

// 计算属性
const scorePercentage = computed(() => {
  const totalScore = resultData.value.examRecord?.totalScore || 1
  return Math.round((resultData.value.totalScore / totalScore) * 100)
})

const statusTagType = computed(() => {
  return resultData.value.passStatus === '通过' ? 'success' : 'danger'
})

const progressColor = computed(() => {
  const percentage = scorePercentage.value
  if (percentage >= 90) return '#67c23a'
  if (percentage >= 60) return '#e6a23c'
  return '#f56c6c'
})

const correctCount = computed(() => {
  return questionResults.value.filter(q => q.isCorrect).length
})

const wrongCount = computed(() => {
  return questionResults.value.filter(q => !q.isCorrect).length
})

const accuracyPercentage = computed(() => {
  const total = questionResults.value.length || 1
  return Math.round((correctCount.value / total) * 100)
})

const examName = computed(() => {
  // 如果有考试安排名称，优先显示考试安排名称
  if (resultData.value.examArrangement && resultData.value.examArrangement.name) {
    return resultData.value.examArrangement.name
  }
  // 否则显示试卷名称
  return resultData.value.examRecord?.paperName || '考试'
})

const examDuration = computed(() => {
  // 优先使用 timeUsed 字段（后端已计算好的秒数）
  const timeUsed = resultData.value.examRecord?.timeUsed
  if (timeUsed !== undefined && timeUsed !== null) {
    const minutes = Math.floor(timeUsed / 60)
    const seconds = timeUsed % 60
    return `${minutes}分${seconds}秒`
  }

  // 备用方案：从 startTime 和 endTime 计算
  const startTime = resultData.value.examRecord?.startTime
  const endTime = resultData.value.examRecord?.endTime

  if (startTime && endTime) {
    const start = new Date(startTime)
    const end = new Date(endTime)
    const duration = Math.round((end - start) / 1000) // 秒
    const minutes = Math.floor(duration / 60)
    const seconds = duration % 60
    return `${minutes}分${seconds}秒`
  }

  return '未知'
})

const correctQuestions = computed(() => {
  return questionResults.value
    .filter(q => q.isCorrect)
    .map(q => ({ ...q, originalIndex: questionResults.value.indexOf(q) }))
})

const wrongQuestions = computed(() => {
  return questionResults.value
    .filter(q => !q.isCorrect)
    .map(q => ({ ...q, originalIndex: questionResults.value.indexOf(q) }))
})

// 生命周期
onMounted(() => {
  loadExamResult()
})

// 方法
const loadExamResult = async () => {
  try {
    const examRecordId = route.params.examRecordId

    if (!examRecordId) {
      ElMessage.error('缺少考试记录ID')
      router.push('/user/examList')
      return
    }

    ElLoading.service({
      lock: true,
      text: '正在加载考试结果...',
      background: 'rgba(0, 0, 0, 0.7)'
    })

    const res = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/onlineExam/getExamResultDetail',
      params: {
        examRecordId: examRecordId
      }
    })

    ElLoading.service().close()

    if (res.data.code === 0) {
      const data = res.data.data

      // 处理数据
      resultData.value = {
        examRecord: data.examRecord,
        examArrangement: data.examArrangement, // 保存考试安排信息
        totalScore: data.totalScore,
        passStatus: data.passStatus
      }

      questionResults.value = data.questions.map(question => ({
        ...question,
        isCorrect: question.isCorrect
      }))

      // 检查所有题目的收藏状态
      checkAllFavoriteStatus()

    } else {
      ElMessage.error('获取考试结果失败：' + res.data.msg)
      router.push('/user/examList')
    }

  } catch (error) {
    ElLoading.service().close()
    console.error('加载考试结果失败:', error)
    ElMessage.error('加载考试结果失败')
    router.push('/user/examList')
  }
}

// 检查所有题目的收藏状态
const checkAllFavoriteStatus = async () => {
  const userId = localStorage.getItem('userId')
  if (!userId || questionResults.value.length === 0) return

  try {
    // 批量检查每个题目的收藏状态
    const promises = questionResults.value.map(async (question) => {
      if (!question.id) return

      try {
        const response = await request({
          method: 'get',
          url: 'http://127.0.0.1:8080/favoriteQuestion/checkFavorited',
          params: {
            userId: parseInt(userId),
            questionId: question.id
          }
        })

        if (response.data?.code === 0 && response.data?.data) {
          favoriteQuestions.value[question.id] = response.data.data.favorited || false
        }
      } catch (error) {
        console.error(`检查题目 ${question.id} 收藏状态失败:`, error)
      }
    })

    await Promise.all(promises)
  } catch (error) {
    console.error('批量检查收藏状态失败:', error)
  }
}

// 切换收藏状态
const toggleFavorite = async (questionId) => {
  const userId = localStorage.getItem('userId')
  if (!userId) {
    ElMessage.error('请先登录')
    return
  }

  try {
    const currentStatus = favoriteQuestions.value[questionId] || false

    if (currentStatus) {
      // 取消收藏
      const response = await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/cancelFavorite',
        params: {
          userId: parseInt(userId),
          questionId: questionId
        }
      })

      if (response.data?.code === 0) {
        favoriteQuestions.value[questionId] = false
        ElMessage.success('已取消收藏')
      } else {
        ElMessage.error('取消收藏失败: ' + (response.data?.msg || '未知错误'))
      }
    } else {
      // 添加收藏
      const question = questionResults.value.find(q => q.id === questionId)
      const response = await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/addFavoriteQuestion',
        params: {
          userId: parseInt(userId),
          questionId: questionId,
          category: question?.subject || '',
          note: ''
        }
      })

      if (response.data?.code === 0) {
        favoriteQuestions.value[questionId] = true
        ElMessage.success('已添加到收藏')
      } else {
        ElMessage.error('添加收藏失败: ' + (response.data?.msg || '未知错误'))
      }
    }
  } catch (error) {
    console.error('操作收藏失败:', error)
    ElMessage.error('操作失败，请稍后重试')
  }
}

const getQuestionTypeText = (type) => {
  switch (type) {
    case 1: return '单选题'
    case 2: return '多选题'
    case 3: return '判断题'
    default: return '未知题型'
  }
}

const parseOptions = (optionsStr) => {
  if (!optionsStr) return []

  const options = optionsStr.split(',').map((option, index) => {
    const parts = option.trim().split('.')
    if (parts.length >= 2) {
      return {
        key: parts[0].trim().toUpperCase(),
        value: parts.slice(1).join('.').trim()
      }
    }
    return {
      key: String.fromCharCode(65 + index),
      value: option.trim()
    }
  })

  // 过滤掉值为空的选项
  return options.filter(option => option.value && option.value !== '')
}

const formatAnswer = (answer, question) => {
  if (!answer) return '未作答'

  if (question.type === 2) {
    // 多选题
    return answer.split(',').map(a => a.trim().toUpperCase()).join(', ')
  }

  if (question.type === 3) {
    // 判断题 - 选项格式为 "A.正确,B.错误"，答案存储为 A 或 B
    if (answer.toUpperCase() === 'A') {
      return '正确'
    } else if (answer.toUpperCase() === 'B') {
      return '错误'
    }
    // 兼容旧格式
    return answer === '1' ? '正确' : '错误'
  }

  // 单选题
  return answer.toUpperCase()
}

const isCorrectOption = (optionKey, correctAnswer) => {
  if (!correctAnswer) return false
  return correctAnswer.split(',').map(a => a.trim().toUpperCase()).includes(optionKey.toUpperCase())
}

const isUserSelectedOption = (optionKey, userAnswer) => {
  if (!userAnswer) return false
  return userAnswer.split(',').map(a => a.trim().toUpperCase()).includes(optionKey.toUpperCase())
}

const formatDateTime = (dateTime) => {
  if (!dateTime) return ''
  return new Date(dateTime).toLocaleString('zh-CN')
}

const viewQuestionDetail = (question, index) => {
  currentQuestion.value = question
  currentQuestionIndex.value = index
  questionDetailVisible.value = true
}

const viewDetailedReport = () => {
  // 可以跳转到更详细的报告页面
  ElMessage.info('详细报告功能开发中...')
}

const goBack = () => {
  const examType = resultData.value.examRecord?.examType

  if (examType === 2) {
    // 模拟考试，返回到模拟练习页面
    router.push('/user/practiceExam')
  } else {
    // 正式考试，返回到考试列表
    router.push('/user/examList')
  }
}
</script>

<style scoped>
.exam-result-container {
  padding: 16px;
  background: linear-gradient(135deg, #f5f7fa 0%, #c3cfe2 100%);
  min-height: 100vh;
  height: 100vh;
  overflow-y: auto;
  /* 确保在全屏模式下填充整个视口 */
  max-width: none;
  width: 100%;
  box-sizing: border-box;
}

/* 响应式优化 */
@media (max-width: 768px) {
  .exam-result-container {
    padding: 12px;
  }

  .result-header :deep(.el-card__body) {
    flex-direction: column;
    gap: 16px;
    text-align: center;
  }

  .header-actions {
    display: flex;
    flex-direction: column;
    gap: 8px;
  }

  .score-display {
    flex-direction: column;
    text-align: center;
  }

  .question-analysis :deep(.el-card__body) {
    padding: 16px 8px;
  }
}

.result-header {
  margin-bottom: 24px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
}

.result-header :deep(.el-card__body) {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.header-content h1 {
  margin: 0 0 16px 0;
  font-size: 28px;
  font-weight: bold;
}

.exam-basic-info h2 {
  margin: 0 0 8px 0;
  font-size: 20px;
}

.exam-time {
  margin: 0;
  opacity: 0.8;
}

.header-actions {
  display: flex;
  gap: 12px;
}

.score-overview {
  margin-bottom: 24px;
}

.score-display {
  display: flex;
  align-items: center;
  gap: 48px;
  padding: 20px 0;
}

.circular-progress {
  flex-shrink: 0;
}

.progress-content {
  text-align: center;
}

.score-number {
  font-size: 32px;
  font-weight: bold;
  color: #333;
  line-height: 1;
}

.score-total {
  font-size: 14px;
  color: #666;
  margin: 4px 0;
}

.score-percentage {
  font-size: 16px;
  font-weight: 600;
  color: #409eff;
}

.score-info {
  flex: 1;
}

.status-badge {
  margin-bottom: 24px;
}

.status-tag {
  font-size: 18px;
  padding: 12px 24px;
  border-radius: 24px;
}

.score-details {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: 16px;
}

.detail-item {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 16px;
}

.detail-item .label {
  color: #666;
}

.detail-item .value {
  font-weight: 600;
  color: #333;
}

.detail-item .value.correct {
  color: #67c23a;
}

.detail-item .value.wrong {
  color: #f56c6c;
}

.question-analysis {
  margin-bottom: 24px;
}

.card-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.card-header h3 {
  margin: 0;
  color: #333;
}

.overview-content {
  padding: 20px 0;
}

.question-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(120px, 1fr));
  gap: 12px;
}

.question-item {
  background: #f8f9fa;
  border: 2px solid #e9ecef;
  border-radius: 8px;
  padding: 16px;
  text-align: center;
  cursor: pointer;
  transition: all 0.3s;
}

.question-item:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.question-item.correct {
  background: #f0f9ff;
  border-color: #67c23a;
}

.question-item.wrong {
  background: #fef0f0;
  border-color: #f56c6c;
}

.question-number {
  font-size: 18px;
  font-weight: bold;
  margin-bottom: 4px;
}

.question-type {
  font-size: 12px;
  color: #666;
  margin-bottom: 4px;
}

.question-score {
  font-size: 14px;
  font-weight: 600;
  color: #333;
  margin-bottom: 4px;
}

.question-status i {
  font-size: 16px;
}

.question-item.correct .question-status i {
  color: #67c23a;
}

.question-item.wrong .question-status i {
  color: #f56c6c;
}

.question-list {
  padding: 20px 0;
}

.question-card {
  background: #f8f9fa;
  border-radius: 8px;
  padding: 20px;
  margin-bottom: 16px;
  border-left: 4px solid #ddd;
}

.question-card.correct {
  border-left-color: #67c23a;
  background: #f0f9ff;
}

.question-card.wrong {
  border-left-color: #f56c6c;
  background: #fef0f0;
}

.question-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 16px;
}

.question-index {
  font-weight: 600;
  color: #333;
}

.question-score {
  margin-left: auto;
  font-weight: 600;
}

.favorite-btn {
  margin-left: 8px;
  display: flex;
  align-items: center;
  gap: 4px;
  transition: all 0.3s ease;
}

.favorite-btn:hover {
  transform: scale(1.05);
}

.favorite-icon {
  font-size: 16px;
}

.question-text {
  font-size: 16px;
  line-height: 1.6;
  margin-bottom: 16px;
  color: #333;
}

.options-display {
  margin-bottom: 16px;
}

.option-item {
  display: flex;
  align-items: center;
  padding: 8px 12px;
  border-radius: 4px;
  margin-bottom: 4px;
  background: white;
  border: 1px solid #e9ecef;
}

.option-item.correct-selected {
  background: #f0f9ff;
  border-color: #67c23a;
}

.option-item.wrong-selected {
  background: #fef0f0;
  border-color: #f56c6c;
}

.option-key {
  font-weight: 600;
  margin-right: 8px;
  min-width: 20px;
}

.option-value {
  flex: 1;
}

.option-indicator {
  margin-left: 8px;
}

.option-indicator .el-icon-check {
  color: #67c23a;
}

.option-indicator .el-icon-close {
  color: #f56c6c;
}

.answer-info {
  margin-bottom: 12px;
}

.user-answer,
.correct-answer {
  display: flex;
  align-items: center;
  gap: 8px;
  margin-bottom: 4px;
  padding: 8px;
  border-radius: 4px;
}

.user-answer {
  background: #fff3cd;
  border: 1px solid #ffeaa7;
}

.user-answer.wrong {
  background: #f8d7da;
  border: 1px solid #f5c6cb;
}

.correct-answer {
  background: #d4edda;
  border: 1px solid #c3e6cb;
}

.answer-info .label {
  font-weight: 600;
  min-width: 80px;
}

.answer {
  font-weight: 600;
}

.answer.correct {
  color: #67c23a;
}

.answer.wrong {
  color: #f56c6c;
}

.explanation {
  background: #e1f3d8;
  border: 1px solid #c3e6cb;
  border-radius: 4px;
  padding: 12px;
}

.explanation-label {
  font-weight: 600;
  color: #67c23a;
  margin-bottom: 4px;
}

.explanation-content {
  color: #333;
  line-height: 1.5;
}

.question-detail-dialog :deep(.el-dialog__body) {
  max-height: 70vh;
  overflow-y: auto;
}

.detail-header {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 20px;
  padding-bottom: 12px;
  border-bottom: 1px solid #eee;
}

.detail-content {
  font-size: 16px;
  line-height: 1.6;
}

.answer-comparison {
  background: #f8f9fa;
  border-radius: 4px;
  padding: 16px;
  margin: 16px 0;
}

.answer-row {
  display: flex;
  align-items: center;
  gap: 12px;
  margin-bottom: 8px;
}

.answer-row:last-child {
  margin-bottom: 0;
}

.answer-row .label {
  font-weight: 600;
  min-width: 80px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .result-header :deep(.el-card__body) {
    flex-direction: column;
    align-items: stretch;
    gap: 20px;
  }

  .header-actions {
    justify-content: center;
  }

  .score-display {
    flex-direction: column;
    gap: 24px;
    text-align: center;
  }

  .score-details {
    grid-template-columns: 1fr;
  }

  .question-grid {
    grid-template-columns: repeat(auto-fill, minmax(80px, 1fr));
  }

  .question-item {
    padding: 12px;
  }

  .card-header {
    flex-direction: column;
    gap: 16px;
    align-items: stretch;
  }
}
</style>