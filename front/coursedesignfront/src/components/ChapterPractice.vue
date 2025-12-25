<template>
  <div class="chapter-practice-container" v-loading="loading">
    <!-- 练习开始前的设置面板 -->
    <template v-if="!practiceStarted">
      <div class="practice-header">
        <h1>章节练习</h1>
        <el-button @click="backToList" type="primary">返回练习列表</el-button>
      </div>

      <!-- 设置面板 -->
      <el-card class="settings-card">
        <div class="settings-row">
          <div class="setting-item">
            <label>选择学科:</label>
            <el-select v-model="selectedSubject" placeholder="请选择学科" style="width: 200px;">
              <el-option
                v-for="subject in subjects"
                :key="subject"
                :label="subject"
                :value="subject"
              />
            </el-select>
          </div>
          <div class="setting-item">
            <label>题目类型:</label>
            <el-select v-model="selectedType" placeholder="请选择题型" style="width: 150px;">
              <el-option label="全部" :value="0"></el-option>
              <el-option label="单选题" :value="1"></el-option>
              <el-option label="多选题" :value="2"></el-option>
              <el-option label="判断题" :value="3"></el-option>
            </el-select>
          </div>
          <div class="setting-item">
            <label>题目数量:</label>
            <el-input-number v-model="questionCount" :min="1" :max="50" style="width: 120px;" />
          </div>
          <el-button type="primary" @click="startPractice" :disabled="!selectedSubject">
            开始练习
          </el-button>
        </div>
      </el-card>
    </template>

    <!-- 练习开始后的答题界面（完全参考错题本练习页面） -->
    <template v-if="practiceStarted">
      <!-- 练习头部信息 -->
      <el-card class="practice-header">
        <div class="header-content">
          <div class="left">
            <h3>章节练习</h3>
            <div class="progress-info">
              <span>进度：{{ answeredQuestions }} / {{ totalQuestions }}</span>
              <el-progress
                :percentage="progressPercentage"
                :color="'#67C23A'"
                :stroke-width="8"
              />
            </div>
          </div>
          <div class="right">
            <el-button @click="exitPractice" type="info">退出练习</el-button>
          </div>
        </div>
      </el-card>

      <!-- 题目展示区域 -->
      <el-card class="question-card" v-if="currentQuestion">
        <div class="question-header">
          <div class="question-meta">
            <el-tag :type="getQuestionTypeTagType(currentQuestion.type)" class="question-type-tag">
              {{ getQuestionTypeText(currentQuestion.type) }}
            </el-tag>
            <el-tag :type="getSubjectTagType(currentQuestion.subject)" class="subject-tag">
              {{ currentQuestion.subject }}
            </el-tag>
            <el-tag :type="getDifficultyTagType(currentQuestion.difficulty)" class="difficulty-tag">
              {{ getDifficultyText(currentQuestion.difficulty) }}
            </el-tag>
          </div>
        </div>

        <div class="question-content">
          <h4 class="question-title">{{ getQuestionTitle(currentQuestion) }}</h4>

          <!-- 单选题和判断题 -->
          <div v-if="isSingleChoiceQuestion" class="options-container">
            <el-radio-group v-model="userAnswer" @change="handleAnswerChange">
              <div class="options-grid">
                <div
                  v-for="(option, index) in parseOptions(currentQuestion.options)"
                  :key="index"
                  class="option-item"
                >
                  <div class="option-label">{{ option.label }}</div>
                  <div class="option-content">
                    <el-radio :label="option.label" class="option-radio">
                      <span class="option-text">{{ option.text }}</span>
                    </el-radio>
                  </div>
                </div>
              </div>
            </el-radio-group>
          </div>

          <!-- 多选题 -->
          <div v-else-if="isMultipleChoiceQuestion" class="options-container">
            <el-checkbox-group v-model="userAnswers" @change="handleAnswerChange">
              <div class="options-grid">
                <div
                  v-for="(option, index) in parseOptions(currentQuestion.options)"
                  :key="index"
                  class="option-item"
                >
                  <div class="option-label">{{ option.label }}</div>
                  <div class="option-content">
                    <el-checkbox :label="option.label" class="option-checkbox">
                      <span class="option-text">{{ option.text }}</span>
                    </el-checkbox>
                  </div>
                </div>
              </div>
            </el-checkbox-group>
          </div>
        </div>

        <!-- 答案结果展示 -->
        <div v-if="showResult" class="result-container">
          <el-alert
            :type="isCorrect ? 'success' : 'error'"
            :title="isCorrect ? '回答正确！' : '回答错误！'"
            :description="resultDescription"
            show-icon
            :closable="false"
          />

          <div class="correct-answer">
            <strong>正确答案：{{ currentQuestion.answer }}</strong>
          </div>

          <!-- 题目解析显示 -->
          <div class="analysis" :class="{ 'has-content': hasAnalysisContent, 'no-content': !hasAnalysisContent }">
            <strong>解析：</strong>
            <div v-if="hasAnalysisContent" class="analysis-content" v-html="formatAnalysisContent(getQuestionAnalysis(currentQuestion))"></div>
            <div v-else class="no-analysis-content">
              <el-icon class="info-icon"><InfoFilled /></el-icon>
              <span class="no-analysis-text">该题暂无解析内容</span>
              <p class="no-analysis-tip">请继续练习其他题目，掌握更多知识点。</p>
            </div>
          </div>
        </div>

        <!-- 操作按钮 -->
        <div class="action-buttons">
          <el-button
            v-if="!showResult"
            type="primary"
            @click="submitAnswer"
            :disabled="!hasAnswer"
          >
            提交答案
          </el-button>

          <template v-if="showResult">
            <el-button @click="toggleFavorite" :type="isFavorited ? 'warning' : 'info'">
              <el-icon class="favorite-icon">
                <component :is="isFavorited ? StarFilled : Star" />
              </el-icon>
              {{ isFavorited ? '已收藏' : '收藏' }}
            </el-button>
            <el-button @click="nextQuestion" type="primary">
              {{ isLastQuestion ? '完成练习' : '下一题' }}
            </el-button>
          </template>
        </div>
      </el-card>

      <!-- 练习完成 -->
      <el-card v-if="practiceComplete" class="completion-card">
        <div class="completion-content">
          <h3>练习完成！</h3>
          <div class="statistics">
            <div class="stat-item">
              <span class="label">总题数：</span>
              <span class="value">{{ totalQuestions }}</span>
            </div>
            <div class="stat-item">
              <span class="label">正确：</span>
              <span class="value correct">{{ correctCount }}</span>
            </div>
            <div class="stat-item">
              <span class="label">错误：</span>
              <span class="value error">{{ wrongCount }}</span>
            </div>
            <div class="stat-item">
              <span class="label">正确率：</span>
              <span class="value">{{ accuracyPercentage }}%</span>
            </div>
          </div>

          <div class="completion-actions">
            <el-button type="primary" @click="restartPractice">
              再次练习
            </el-button>
            <el-button @click="backToSettings">
              返回设置
            </el-button>
          </div>
        </div>
      </el-card>

      <!-- 空状态 -->
      <el-empty v-if="!currentQuestion && !practiceComplete" description="没有找到题目">
        <el-button type="primary" @click="backToSettings">返回设置</el-button>
      </el-empty>
    </template>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage, ElMessageBox } from 'element-plus'
import { InfoFilled, StarFilled, Star } from '@element-plus/icons-vue'
import request from '../api/request.js'

const router = useRouter()

const loading = ref(false)
const practiceStarted = ref(false)
const selectedSubject = ref('')
const selectedType = ref(0)
const questionCount = ref(10)

const subjects = ref(['中药学', '方剂学', '诊断学', '针灸学', '中医基础理论'])

const questions = ref([])
const currentIndex = ref(0)
const currentQuestion = computed(() => questions.value[currentIndex.value] || null)
const totalQuestions = computed(() => questions.value.length)

const userAnswer = ref('')
const userAnswers = ref([])
const isFavorited = ref(false)
const showResult = ref(false)
const isCorrect = ref(false)
const practiceComplete = ref(false)
const correctCount = ref(0)
const wrongCount = ref(0)
const favoriteQuestionId = ref(null)
const answeredQuestions = ref(0)

// 计算属性
const progressPercentage = computed(() => {
  return totalQuestions.value > 0 ? Math.round((answeredQuestions.value / totalQuestions.value) * 100) : 0
})

const accuracyPercentage = computed(() => {
  const total = correctCount.value + wrongCount.value
  return total > 0 ? Math.round((correctCount.value / total) * 100) : 0
})

const isSingleChoiceQuestion = computed(() => {
  return currentQuestion.value?.type === 1 || currentQuestion.value?.type === 3
})

const isMultipleChoiceQuestion = computed(() => {
  return currentQuestion.value?.type === 2
})

const hasAnswer = computed(() => {
  if (isSingleChoiceQuestion.value) {
    return userAnswer.value !== ''
  } else if (isMultipleChoiceQuestion.value) {
    return userAnswers.value.length > 0
  }
  return false
})

const isLastQuestion = computed(() => {
  return currentIndex.value === totalQuestions.value - 1
})

const hasAnalysisContent = computed(() => {
  if (!currentQuestion.value) return false

  // 检查 questionInfo.analysis 字段
  if (currentQuestion.value.questionInfo && currentQuestion.value.questionInfo.analysis) {
    const content = currentQuestion.value.questionInfo.analysis.toString().trim()
    return content && content !== ''
  }
  return false
})

const resultDescription = computed(() => {
  if (isCorrect.value) {
    return '恭喜你答对了！'
  } else {
    return '很遗憾，回答错误。请查看解析了解更多。'
  }
})

onMounted(() => {
  // 检查是否从模拟练习页面传递了配置
  const route = router.currentRoute.value
  const configParam = route.query.config

  if (configParam) {
    try {
      const config = JSON.parse(configParam)
      // 使用传递的配置开始练习
      startPracticeWithConfig(config)
    } catch (error) {
      console.error('解析配置失败:', error)
      // 使用默认配置
      selectedSubject.value = subjects.value[0]
      startPractice()
    }
  } else {
    // 没有配置，使用默认配置并自动开始
    selectedSubject.value = subjects.value[0]
    startPractice()
  }
})

// 使用配置参数开始练习
async function startPracticeWithConfig(config) {
  loading.value = true
  try {
    const params = {
      subjects: config.subjects || [],
      singleChoiceCount: config.singleChoiceCount || 0,
      multipleChoiceCount: config.multipleChoiceCount || 0,
      judgeCount: config.judgeCount || 0
    }

    const response = await request({
      method: 'post',
      url: 'http://127.0.0.1:8080/getRandomQuestions',
      data: params
    })

    if (response.data.code === 0) {
      questions.value = response.data.data || []
      if (questions.value.length === 0) {
        ElMessage.warning('该条件下没有找到题目')
      } else {
        // 打乱题目顺序，使不同题型混合
        const shuffled = [...questions.value]
        for (let i = shuffled.length - 1; i > 0; i--) {
          const j = Math.floor(Math.random() * (i + 1))
          ;[shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]]
        }
        questions.value = shuffled

        practiceStarted.value = true
        currentIndex.value = 0
        answeredQuestions.value = 0
        resetQuestion()
        checkFavorited()

        const expectedCount = (params.singleChoiceCount + params.multipleChoiceCount + params.judgeCount)
        const actualCount = questions.value.length
        if (actualCount < expectedCount) {
          ElMessage.warning(`题库题目不足，期望 ${expectedCount} 道题目，实际获取 ${actualCount} 道`)
        } else {
          ElMessage.success(`开始练习 ${actualCount} 道题目`)
        }
      }
    } else {
      ElMessage.error(response.data.msg || '获取题目失败')
    }
  } catch (error) {
    console.error('获取题目失败:', error)
    ElMessage.error('获取题目失败')
  } finally {
    loading.value = false
  }
}

async function startPractice() {
  if (!selectedSubject.value) {
    ElMessage.warning('请选择学科')
    return
  }

  loading.value = true
  try {
    const params = {
      subject: selectedSubject.value,
      count: questionCount.value
    }

    if (selectedType.value && selectedType.value > 0) {
      params.type = selectedType.value
    }

    const response = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/getQuestionsByCondition',
      params: params
    })

    if (response.data.code === 0) {
      questions.value = response.data.data || []
      if (questions.value.length === 0) {
        ElMessage.warning('该条件下没有找到题目')
      } else {
        practiceStarted.value = true
        currentIndex.value = 0
        answeredQuestions.value = 0
        resetQuestion()
        checkFavorited()
        ElMessage.success(`开始练习 ${questions.value.length} 道题目`)
      }
    } else {
      ElMessage.error(response.data.msg || '获取题目失败')
    }
  } catch (error) {
    console.error('获取题目失败:', error)
    ElMessage.error('获取题目失败')
  } finally {
    loading.value = false
  }
}

function resetQuestion() {
  userAnswer.value = ''
  userAnswers.value = []
  showResult.value = false
  isCorrect.value = false
  isFavorited.value = false
  favoriteQuestionId.value = null
}

function handleAnswerChange() {
  showResult.value = false
}

async function submitAnswer() {
  if (!currentQuestion.value) return

  const correctAnswer = currentQuestion.value.answer
  let userAnswerStr = ''

  if (isSingleChoiceQuestion.value) {
    userAnswerStr = userAnswer.value
  } else if (isMultipleChoiceQuestion.value) {
    userAnswerStr = [...userAnswers.value].sort().join(',')
  }

  // 比较答案
  isCorrect.value = compareAnswers(correctAnswer, userAnswerStr, currentQuestion.value.type)

  if (isCorrect.value) {
    correctCount.value++
  } else {
    wrongCount.value++
  }

  answeredQuestions.value++
  showResult.value = true
}

function compareAnswers(correct, user, questionType) {
  if (questionType === 2) { // 多选题
    let correctOptions = []
    if (correct.includes(',')) {
      correctOptions = correct.split(',').map(opt => opt.trim()).filter(opt => opt.length > 0)
    } else {
      correctOptions = correct.split('').filter(opt => opt.trim().length > 0)
    }

    let userOptions = []
    if (user.includes(',')) {
      userOptions = user.split(',').map(opt => opt.trim()).filter(opt => opt.length > 0)
    } else if (user.length === 1) {
      userOptions = [user]
    } else {
      userOptions = user.split('').filter(opt => opt.trim().length > 0)
    }

    const sortedCorrect = correctOptions.sort()
    const sortedUser = userOptions.sort()

    return sortedCorrect.length === sortedUser.length &&
           sortedCorrect.every((opt, index) => opt === sortedUser[index])
  } else { // 单选题和判断题
    return correct.trim() === user.trim()
  }
}

async function nextQuestion() {
  if (isLastQuestion.value) {
    practiceComplete.value = true
  } else {
    currentIndex.value++
    resetQuestion()
    checkFavorited()
  }
}

async function exitPractice() {
  try {
    await ElMessageBox.confirm('确定要退出练习吗？当前进度将不会保存。', '确认退出', {
      type: 'warning'
    })
    backToList()
  } catch (error) {
    // 用户取消退出
  }
}

function backToSettings() {
  practiceStarted.value = false
  practiceComplete.value = false
  questions.value = []
  currentIndex.value = 0
  correctCount.value = 0
  wrongCount.value = 0
  answeredQuestions.value = 0
  resetQuestion()
}

function restartPractice() {
  startPractice()
}

function backToList() {
  router.push('/user/practiceExam')
}

// 工具函数
function getQuestionTitle(question) {
  if (!question) return ''
  return question.content || question.title || ''
}

function getQuestionAnalysis(question) {
  if (!question) return ''

  // 只使用 questionInfo.analysis 字段
  if (question.questionInfo && question.questionInfo.analysis) {
    const content = question.questionInfo.analysis.toString().trim()
    if (content && content !== '') {
      return content
    }
  }

  return ''
}

function parseOptions(optionsStr) {
  if (!optionsStr) {
    return []
  }

  try {
    const options = optionsStr.split(',').map((option, index) => {
      const trimmedOption = option.trim()

      if (!trimmedOption || trimmedOption === '') {
        return null
      }

      const match = trimmedOption.match(/^([A-Z])\.(.*)$/)
      if (match) {
        const label = match[1]
        const text = match[2].trim()

        if (!text || text === '') {
          return null
        }

        return {
          label: label,
          text: text
        }
      }

      const text = trimmedOption
      if (!text || text === '') {
        return null
      }

      return {
        label: String.fromCharCode(65 + index),
        text: text
      }
    }).filter(option => option !== null)

    return options
  } catch (error) {
    console.error('解析选项失败:', error)
    return []
  }
}

function getSubjectTagType(subject) {
  const typeMap = {
    '中药学': 'success',
    '方剂学': 'warning',
    '针灸学': 'danger',
    '中医基础理论': 'info',
    '诊断学': 'primary'
  }
  return typeMap[subject] || ''
}

function getDifficultyTagType(difficulty) {
  const typeMap = {
    1: 'success',
    2: 'warning',
    3: 'danger'
  }
  return typeMap[difficulty] || ''
}

function getDifficultyText(difficulty) {
  const textMap = {
    1: '简单',
    2: '中等',
    3: '困难'
  }
  return textMap[difficulty] || '未知'
}

function getQuestionTypeText(type) {
  switch (type) {
    case 1: return '单选题'
    case 2: return '多选题'
    case 3: return '判断题'
    default: return '未知题型'
  }
}

function getQuestionTypeTagType(type) {
  switch (type) {
    case 1: return 'primary'
    case 2: return 'success'
    case 3: return 'warning'
    default: return 'info'
  }
}

function formatAnalysisContent(analysis) {
  if (!analysis) return ''
  return analysis.toString()
    .replace(/\n/g, '<br>')
    .replace(/\r\n/g, '<br>')
    .replace(/\r/g, '<br>')
    .replace(/  /g, '&nbsp;&nbsp;')
}

async function checkFavorited() {
  if (!currentQuestion.value?.id) return

  const userId = localStorage.getItem('userId')
  if (!userId) return

  try {
    const response = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/favoriteQuestion/checkFavorited',
      params: {
        userId: parseInt(userId),
        questionId: currentQuestion.value.id
      }
    })

    if (response.data?.code === 0 && response.data?.data) {
      isFavorited.value = response.data.data.favorited || false
      favoriteQuestionId.value = response.data.data.favoriteQuestion?.id || null
    }
  } catch (error) {
    console.error('检查收藏状态失败:', error)
  }
}

async function toggleFavorite() {
  if (!currentQuestion.value?.id) return

  const userId = localStorage.getItem('userId')
  if (!userId) {
    ElMessage.error('请先登录')
    return
  }

  try {
    if (isFavorited.value) {
      const response = await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/cancelFavorite',
        params: {
          userId: parseInt(userId),
          questionId: currentQuestion.value.id
        }
      })

      if (response.data?.code === 0) {
        isFavorited.value = false
        favoriteQuestionId.value = null
        ElMessage.success('已取消收藏')
      } else {
        ElMessage.error('取消收藏失败: ' + (response.data?.msg || '未知错误'))
      }
    } else {
      const response = await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/addFavoriteQuestion',
        params: {
          userId: parseInt(userId),
          questionId: currentQuestion.value.id,
          category: currentQuestion.value.subject || '',
          note: ''
        }
      })

      if (response.data?.code === 0) {
        isFavorited.value = true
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
</script>

<style scoped>
/* 使用与错题本练习页面完全相同的样式 */
.chapter-practice-container {
  max-width: 1000px;
  margin: 0 auto;
  padding: 24px;
  background: linear-gradient(135deg, #f6f8fb 0%, #ffffff 100%);
  min-height: 100vh;
}

.practice-header {
  margin-bottom: 32px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 16px;
  box-shadow: 0 8px 32px rgba(102, 126, 234, 0.1);
  overflow: hidden;
}

.practice-header :deep(.el-card__body) {
  padding: 24px 32px;
  background: transparent;
  color: white;
}

.header-content {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.left h3 {
  margin: 0 0 16px 0;
  font-size: 28px;
  font-weight: 600;
  color: white;
  text-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
}

.progress-info span {
  color: rgba(255, 255, 255, 0.9);
  font-size: 16px;
  font-weight: 500;
  margin-bottom: 12px;
  display: block;
}

.progress-info :deep(.el-progress-bar__outer) {
  background-color: rgba(255, 255, 255, 0.3);
  border-radius: 10px;
}

.right .el-button {
  background: rgba(255, 255, 255, 0.2);
  border-color: rgba(255, 255, 255, 0.3);
  color: white;
  border-radius: 12px;
  padding: 12px 24px;
  font-weight: 500;
  transition: all 0.3s ease;
}

.right .el-button:hover {
  background: rgba(255, 255, 255, 0.3);
  border-color: rgba(255, 255, 255, 0.5);
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
}

.question-card {
  margin-bottom: 24px;
  border-radius: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
  border: none;
  overflow: hidden;
}

.question-card :deep(.el-card__body) {
  padding: 32px;
}

.question-header {
  margin-bottom: 28px;
  padding-bottom: 20px;
  border-bottom: 2px solid #f0f2f5;
}

.question-meta {
  display: flex;
  gap: 12px;
  align-items: center;
  margin-bottom: 16px;
  flex-wrap: wrap;
}

.question-meta :deep(.el-tag) {
  border-radius: 20px;
  padding: 8px 16px;
  font-weight: 500;
  font-size: 13px;
  border: none;
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
  transition: all 0.3s ease;
}

.question-meta :deep(.el-tag:hover) {
  transform: translateY(-1px);
  box-shadow: 0 4px 8px rgba(0, 0, 0, 0.15);
}

.question-meta :deep(.question-type-tag) {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border-color: transparent;
  color: white;
  font-weight: 600;
  margin-right: 4px;
}

.question-meta :deep(.question-type-tag:hover) {
  background: linear-gradient(135deg, #66b1ff 0%, #8cc8ff 100%);
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.3);
}

.question-meta :deep(.subject-tag) {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  border-color: transparent;
  color: white;
  font-weight: 500;
  margin-right: 4px;
}

.question-meta :deep(.subject-tag:hover) {
  background: linear-gradient(135deg, #85ce61 0%, #a0da79 100%);
  box-shadow: 0 4px 12px rgba(103, 194, 58, 0.3);
}

.question-meta :deep(.difficulty-tag) {
  background: linear-gradient(135deg, #e6a23c 0%, #ebb563 100%);
  border-color: transparent;
  color: white;
  font-weight: 500;
  margin-right: 4px;
}

.question-meta :deep(.difficulty-tag:hover) {
  background: linear-gradient(135deg, #ebb563 0%, #f0c78a 100%);
  box-shadow: 0 4px 12px rgba(230, 162, 60, 0.3);
}

.question-title {
  font-size: 20px;
  font-weight: 600;
  margin-bottom: 32px;
  line-height: 1.6;
  color: #2c3e50;
  padding: 20px 24px;
  background: linear-gradient(135deg, #f8fafc 0%, #ffffff 100%);
  border-left: 4px solid #409eff;
  border-radius: 8px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
}

.options-container {
  margin-bottom: 30px;
}

.options-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
  gap: 20px;
  margin-top: 24px;
}

.option-item {
  display: flex;
  align-items: stretch;
  padding: 0;
  border: 2px solid #e4e7ed;
  border-radius: 16px;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  background: linear-gradient(135deg, #ffffff 0%, #f8fafc 100%);
  overflow: hidden;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
  position: relative;
}

.option-item::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(135deg, rgba(64, 158, 255, 0.05) 0%, rgba(103, 194, 58, 0.05) 100%);
  opacity: 0;
  transition: opacity 0.3s ease;
}

.option-item:hover {
  border-color: #409eff;
  transform: translateY(-4px);
  box-shadow: 0 8px 24px rgba(64, 158, 255, 0.15);
}

.option-item:hover::before {
  opacity: 1;
}

.option-label {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 60px;
  min-height: 80px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
  font-size: 22px;
  font-weight: bold;
  position: relative;
  overflow: hidden;
}

.option-label::after {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  width: 100%;
  height: 100%;
  background: linear-gradient(135deg, rgba(255,255,255,0.2) 0%, transparent 100%);
}

.option-content {
  flex: 1;
  padding: 20px;
  display: flex;
  align-items: center;
  position: relative;
  z-index: 1;
}

.option-radio,
.option-checkbox {
  width: 100%;
  margin: 0;
}

.option-radio :deep(.el-radio__input),
.option-checkbox :deep(.el-checkbox__input) {
  margin-right: 12px;
  transform: scale(1.2);
}

.option-radio :deep(.el-radio__inner),
.option-checkbox :deep(.el-checkbox__inner) {
  border-width: 2px;
  border-color: #dcdfe6;
}

.option-radio :deep(.el-radio__input.is-checked .el-radio__inner),
.option-checkbox :deep(.el-checkbox__input.is-checked .el-checkbox__inner) {
  background-color: #409eff;
  border-color: #409eff;
}

.option-text {
  font-size: 16px;
  line-height: 1.6;
  color: #2c3e50;
  font-weight: 500;
  margin-left: 0;
  letter-spacing: 0.3px;
}

/* 选中状态样式 */
.option-item:has(.el-radio.is-checked),
.option-item:has(.el-checkbox.is-checked) {
  border-color: #409eff;
  background: linear-gradient(135deg, #ecf5ff 0%, #e6f7ff 100%);
  transform: translateY(-2px);
  box-shadow: 0 6px 20px rgba(64, 158, 255, 0.2);
}

.option-item:has(.el-radio.is-checked) .option-label,
.option-item:has(.el-checkbox.is-checked) .option-label {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  animation: selectPulse 0.6s ease-out;
}

@keyframes selectPulse {
  0% {
    transform: scale(1);
  }
  50% {
    transform: scale(1.1);
  }
  100% {
    transform: scale(1);
  }
}

.option-item:has(.el-radio.is-checked)::before,
.option-item:has(.el-checkbox.is-checked)::before {
  opacity: 1;
  background: linear-gradient(135deg, rgba(103, 194, 58, 0.1) 0%, rgba(64, 158, 255, 0.1) 100%);
}

.result-container {
  margin: 32px 0;
  padding: 24px;
  background: linear-gradient(135deg, #f8fafc 0%, #ffffff 100%);
  border-radius: 12px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.06);
  border: 1px solid #e8eaed;
}

.correct-answer {
  margin: 20px 0;
  padding: 16px 20px;
  background: linear-gradient(135deg, #e6f7ff 0%, #f0f9ff 100%);
  border-left: 4px solid #409eff;
  color: #1890ff;
  border-radius: 8px;
  font-size: 16px;
  font-weight: 600;
}

.analysis {
  margin-top: 20px;
  padding: 24px;
  border-radius: 12px;
  border-left: 4px solid;
  transition: all 0.3s ease;
}

/* 有解析内容的样式 */
.analysis.has-content {
  background: linear-gradient(135deg, #fffbf0 0%, #fff9e6 100%);
  border-left-color: #ffc107;
  border: 1px solid rgba(255, 193, 7, 0.2);
  box-shadow: 0 2px 8px rgba(255, 193, 7, 0.1);
}

/* 无解析内容的样式 */
.analysis.no-content {
  background: linear-gradient(135deg, #f8f9fa 0%, #e9ecef 100%);
  border-left-color: #909399;
  border: 1px solid rgba(144, 147, 153, 0.2);
  box-shadow: 0 2px 8px rgba(144, 147, 153, 0.1);
}

.analysis strong {
  font-size: 17px;
  font-weight: 600;
  margin-bottom: 16px;
  display: flex;
  align-items: center;
}

.analysis.has-content strong {
  color: #8a6d3b;
}

.analysis.has-content strong::before {
  content: '💡';
  margin-right: 8px;
  font-size: 18px;
}

.analysis.no-content strong {
  color: #606266;
}

.analysis.no-content strong::before {
  content: '📝';
  margin-right: 8px;
  font-size: 18px;
}

.analysis-content {
  line-height: 1.8;
  font-size: 15px;
  margin-top: 16px;
  padding: 16px 0 0 0;
  border-top: 1px solid rgba(255, 193, 7, 0.2);
}

.no-analysis-content {
  display: flex;
  align-items: center;
  padding: 20px 0;
  flex-direction: column;
  text-align: center;
}

.info-icon {
  font-size: 32px;
  color: #909399;
  margin-bottom: 12px;
}

.no-analysis-text {
  font-size: 16px;
  font-weight: 500;
  color: #606266;
  margin-bottom: 8px;
}

.no-analysis-tip {
  font-size: 14px;
  color: #909399;
  margin: 0;
  line-height: 1.5;
  padding: 0 20px;
}

.action-buttons {
  display: flex;
  gap: 16px;
  justify-content: center;
  margin-top: 32px;
  flex-wrap: wrap;
}

.action-buttons .el-button {
  border-radius: 12px;
  padding: 12px 32px;
  font-weight: 500;
  font-size: 15px;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.action-buttons .el-button:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
}

.action-buttons .el-button--primary {
  background: linear-gradient(135deg, #409eff 0%, #66b1ff 100%);
  border: none;
}

.action-buttons .el-button--success {
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  border: none;
}

.completion-card {
  text-align: center;
  background: linear-gradient(135deg, #ffffff 0%, #f8fafc 100%);
  border-radius: 16px;
  box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
  border: none;
  overflow: hidden;
}

.completion-card :deep(.el-card__body) {
  padding: 40px 32px;
}

.completion-content h3 {
  color: #67c23a;
  margin-bottom: 32px;
  font-size: 32px;
  font-weight: 600;
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.statistics {
  display: flex;
  justify-content: center;
  gap: 48px;
  margin-bottom: 40px;
  flex-wrap: wrap;
}

.stat-item {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 20px;
  background: linear-gradient(135deg, #ffffff 0%, #f8fafc 100%);
  border-radius: 12px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.06);
  border: 1px solid #e8eaed;
  min-width: 120px;
  transition: all 0.3s ease;
}

.stat-item:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.1);
}

.stat-item .label {
  font-size: 14px;
  color: #666;
  margin-bottom: 8px;
  font-weight: 500;
}

.stat-item .value {
  font-size: 28px;
  font-weight: bold;
  color: #2c3e50;
}

.stat-item .value.correct {
  color: #67c23a;
  background: linear-gradient(135deg, #67c23a 0%, #85ce61 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.stat-item .value.error {
  color: #f56c6c;
  background: linear-gradient(135deg, #f56c6c 0%, #ff7875 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.completion-actions {
  display: flex;
  gap: 16px;
  justify-content: center;
  flex-wrap: wrap;
}

.completion-actions .el-button {
  border-radius: 12px;
  padding: 12px 28px;
  font-weight: 500;
  font-size: 15px;
  transition: all 0.3s cubic-bezier(0.4, 0, 0.2, 1);
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.completion-actions .el-button:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 16px rgba(0, 0, 0, 0.15);
}

/* 设置页面样式 */
.settings-card {
  margin-bottom: 20px;
}

.settings-row {
  display: flex;
  align-items: center;
  gap: 20px;
  flex-wrap: wrap;
}

.setting-item {
  display: flex;
  align-items: center;
  gap: 10px;
}

.setting-item label {
  font-weight: 500;
  color: #333;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .chapter-practice-container {
    padding: 16px;
  }

  .practice-header :deep(.el-card__body) {
    padding: 20px;
  }

  .header-content {
    flex-direction: column;
    gap: 20px;
    text-align: center;
  }

  .left h3 {
    font-size: 24px;
  }

  .progress-info span {
    font-size: 14px;
  }

  .question-card :deep(.el-card__body) {
    padding: 20px;
  }

  .question-title {
    font-size: 18px;
    padding: 16px;
    margin-bottom: 24px;
  }

  .question-meta {
    justify-content: center;
  }

  .statistics {
    flex-direction: column;
    gap: 16px;
    align-items: center;
  }

  .stat-item {
    width: 100%;
    max-width: 200px;
  }

  .action-buttons {
    flex-direction: column;
    align-items: center;
    gap: 12px;
  }

  .action-buttons .el-button {
    width: 100%;
    max-width: 280px;
  }

  .completion-actions {
    flex-direction: column;
    align-items: center;
    gap: 12px;
  }

  .completion-actions .el-button {
    width: 100%;
    max-width: 280px;
  }

  /* 移动端选项布局优化 */
  .options-grid {
    grid-template-columns: 1fr;
    gap: 16px;
    margin-top: 20px;
  }

  .option-item {
    min-height: 80px;
  }

  .option-label {
    width: 50px;
    min-height: 80px;
    font-size: 20px;
  }

  .option-content {
    padding: 16px;
  }

  .option-text {
    font-size: 15px;
  }

  .option-radio :deep(.el-radio__input),
  .option-checkbox :deep(.el-checkbox__input) {
    transform: scale(1.1);
    margin-right: 10px;
  }

  .result-container {
    margin: 24px 0;
    padding: 20px;
  }

  .correct-answer {
    padding: 14px 16px;
    font-size: 15px;
  }

  .analysis {
    padding: 16px;
  }

  .analysis strong {
    font-size: 15px;
  }

  .analysis p {
    font-size: 14px;
  }
}
</style>
