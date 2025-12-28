<template>
  <div class="online-exam-container">
    <el-card class="exam-header">
      <div class="exam-info">
        <!-- 正式考试：显示考试安排名称；模拟考试：显示用户设置的名称 -->
        <h2 v-if="examData.examArrangement">{{ examData.examArrangement.name }}</h2>
        <h2 v-else-if="examData.examRecord && examData.examRecord.paperName">{{ examData.examRecord.paperName }}</h2>
        <h2 v-else>{{ examData.paper?.name || '在线考试' }}</h2>
        <div class="exam-meta">
          <span class="paper-name">试卷：{{ examData.paper?.name || '未知试卷' }}</span>
          <span class="total-score">总分：{{ examData.paper?.totalScore || 100 }}分</span>
          <span class="question-count">题目数量：{{ examData.questions?.length || 0 }}题</span>
          <span v-if="examData.totalExamDuration" class="exam-duration">
            考试时长：{{ Math.round(examData.totalExamDuration) }}分钟
          </span>
        </div>
      </div>
      <div class="exam-controls">
        <el-button
          type="warning"
          size="small"
          @click="handleExitExam"
          class="exit-btn"
        >
          <i class="el-icon-back"></i>
          退出考试
        </el-button>
        <div class="exam-timer">
          <div class="timer-display">
            <i class="el-icon-time"></i>
            <span :class="{'time-warning': remainingTime <= 300, 'time-danger': remainingTime <= 60}">
              剩余时间：{{ formatTime(remainingTime) }}
            </span>
          </div>
          <div class="timer-progress">
            <el-progress
              :percentage="timePercentage"
              :color="timeProgressColor"
              :show-text="false"
              :stroke-width="8"
            />
          </div>
        </div>
      </div>
    </el-card>

    <div class="exam-content">
      <!-- 左侧题目导航 -->
      <div class="question-nav">
        <div class="nav-header">
          <h3>题目导航</h3>
          <div class="nav-stats">
            <div class="stat-item">
              <span class="stat-label">已答题</span>
              <span class="stat-value answered">{{ answeredCount }}</span>
            </div>
            <div class="stat-item">
              <span class="stat-label">未答题</span>
              <span class="stat-value unanswered">{{ unansweredCount }}</span>
            </div>
            <div class="stat-item">
              <span class="stat-label">已标记</span>
              <span class="stat-value marked">{{ markedCount }}</span>
            </div>
          </div>
        </div>
        <div class="nav-grid">
          <div
            v-for="(question, index) in examData.questions"
            :key="question.id"
            :class="[
              'nav-item',
              getQuestionNavClass(question.id, index)
            ]"
            @click="handleNavClick(index)"
          >
            <span class="nav-number">{{ index + 1 }}</span>
            <span v-if="markedQuestions.has(question.id)" class="nav-mark">📌</span>
          </div>
        </div>
        <div class="nav-legend">
          <div class="legend-item">
            <span class="legend-box current"></span>
            <span>当前</span>
          </div>
          <div class="legend-item">
            <span class="legend-box answered"></span>
            <span>已答</span>
          </div>
          <div class="legend-item">
            <span class="legend-box unanswered"></span>
            <span>未答</span>
          </div>
          <div class="legend-item">
            <span class="legend-emoji">📌</span>
            <span>标记</span>
          </div>
        </div>
      </div>

      <!-- 右侧题目内容 -->
      <div class="question-content">

        <div v-if="currentQuestion" class="question-wrapper">
          <div class="question-header">
            <div class="question-info">
              <div class="question-title-wrapper">
                <h3>题目 {{ currentQuestionIndex + 1 }} / {{ examData.questions?.length || 0 }}</h3>
                <el-tag :type="getQuestionTypeTagType(currentQuestion.type)" size="small" class="question-type-tag">
                  {{ getQuestionTypeText(currentQuestion.type) }}
                </el-tag>
              </div>
            </div>
            <div class="question-actions">
              <el-button
                :type="currentQuestion.isMarked ? 'danger' : 'info'"
                size="small"
                @click="toggleMarkQuestion"
                class="mark-button"
                :class="{ 'marked': currentQuestion.isMarked }"
              >
                <span class="mark-icon">{{ currentQuestion.isMarked ? '📌' : '○' }}</span>
                <span class="mark-text">{{ currentQuestion.isMarked ? '取消标记' : '标记此题' }}</span>
              </el-button>
              <el-button
                :type="isQuestionFavorited(currentQuestion.id) ? 'warning' : 'info'"
                size="small"
                @click="toggleFavoriteQuestion"
                class="favorite-button"
              >
                <span class="favorite-icon">{{ isQuestionFavorited(currentQuestion.id) ? '⭐' : '☆' }}</span>
                <span class="favorite-text">{{ isQuestionFavorited(currentQuestion.id) ? '已收藏' : '收藏' }}</span>
              </el-button>
            </div>
          </div>

          <div class="question-body">

            <div class="question-title">
              <span v-html="formatQuestionTitle(currentQuestion.content, currentQuestionIndex + 1)"></span>
            </div>

            <!-- 单选题 -->
            <div v-if="currentQuestion.type === 1" class="question-options">
              <el-radio-group
                v-model="currentAnswer"
                @change="handleAnswerChange"
                class="options-container"
              >
                <div
                  v-for="(option, index) in parseOptions(currentQuestion.options)"
                  :key="`${currentQuestion.id}-${option.key}-${index}`"
                  class="option-wrapper"
                >
                  <el-radio :label="option.key" class="option-item">
                    <span class="option-label">{{ option.key }}.</span>
                    <span class="option-text" v-html="option.value"></span>
                  </el-radio>
                </div>
              </el-radio-group>
            </div>

            <!-- 多选题 -->
            <div v-else-if="currentQuestion.type === 2" class="question-options">
              <el-checkbox-group
                v-model="multiSelectAnswers"
                @change="handleMultiAnswerChange"
                class="options-container"
              >
                <div
                  v-for="(option, index) in parseOptions(currentQuestion.options)"
                  :key="`${currentQuestion.id}-${option.key}-${index}`"
                  class="option-wrapper"
                >
                  <el-checkbox :label="option.key" class="option-item">
                    <span class="option-label">{{ option.key }}.</span>
                    <span class="option-text" v-html="option.value"></span>
                  </el-checkbox>
                </div>
              </el-checkbox-group>
            </div>

            <!-- 判断题 -->
            <div v-else-if="currentQuestion.type === 3" class="question-options">
              <el-radio-group
                v-model="currentAnswer"
                @change="handleAnswerChange"
                class="options-container judge-options-vertical"
              >
                <div
                  v-for="(option, index) in parseOptions(currentQuestion.options)"
                  :key="`${currentQuestion.id}-${option.key}-${index}`"
                  class="option-wrapper judge-vertical"
                >
                  <el-radio :label="option.key" class="option-item judge-option-vertical">
                    <span class="option-label judge-label">{{ option.key }}</span>
                    <span class="option-text" v-html="option.value"></span>
                  </el-radio>
                </div>
              </el-radio-group>
            </div>
          </div>

          <div class="question-footer">
            <div class="footer-left">
              <div class="progress-info">
                <span class="progress-text">答题进度</span>
                <el-progress
                  :percentage="progressPercentage"
                  :stroke-width="6"
                  :show-text="false"
                  class="progress-bar"
                />
                <span class="progress-count">{{ answeredCount }}/{{ examData.questions?.length || 0 }}</span>
              </div>
            </div>
            <div class="footer-right">
              <div class="prev-next-buttons">
                <el-button
                  :disabled="currentQuestionIndex === 0"
                  @click="handlePrevQuestion"
                  size="large"
                  class="nav-btn"
                >
                  <i class="el-icon-arrow-left"></i>
                  上一题
                </el-button>
                <el-button
                  type="primary"
                  :disabled="currentQuestionIndex === examData.questions?.length - 1"
                  @click="handleNextQuestion"
                  size="large"
                  class="nav-btn"
                >
                  下一题
                  <i class="el-icon-arrow-right"></i>
                </el-button>
              </div>
              <el-button
                type="success"
                size="large"
                @click="handleSubmitExam"
                class="submit-btn"
              >
                <i class="el-icon-check"></i>
                提交考试
              </el-button>
            </div>
          </div>
        </div>
      </div>
    </div>

    <!-- 提交确认对话框 -->
    <el-dialog
      v-model="submitDialogVisible"
      title="提交考试确认"
      width="400px"
      :close-on-click-modal="false"
    >
      <div class="submit-confirm">
        <el-icon class="warning-icon"><WarningFilled /></el-icon>
        <p>确定要提交考试吗？提交后将无法修改答案。</p>
        <div class="submit-stats">
          <p>总题数：{{ examData.questions?.length || 0 }}题</p>
          <p>已答题：{{ answeredCount }}题</p>
          <p>未答题：{{ unansweredCount }}题</p>
        </div>
      </div>
      <template #footer>
        <el-button @click="submitDialogVisible = false">取消</el-button>
        <el-button type="primary" @click="confirmSubmitExam">确认提交</el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, onBeforeUnmount, computed, nextTick, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, ElMessageBox, ElLoading } from 'element-plus'
import { WarningFilled } from '@element-plus/icons-vue'
import request from '../api/request.js'

// 组件名称
const name = 'OnlineExam'

// 路由
const route = useRoute()
const router = useRouter()

// 响应式数据
const examData = ref({
  examRecord: null,
  examArrangement: null,
  paper: null,
  questions: [],
  userAnswers: []
})

const currentQuestionIndex = ref(0)
const currentAnswer = ref('')
const multiSelectAnswers = ref([])
const userAnswersMap = ref(new Map())
const markedQuestions = ref(new Set())
const favoriteQuestions = ref(new Set())  // 收藏的题目ID集合

const remainingTime = ref(0)  // 剩余时间（秒）
const timerInterval = ref(null)
const autoSaveInterval = ref(null)  // 自动保存定时器
const submitDialogVisible = ref(false)
const examStartTime = ref(null)  // 考试开始时间
const examDataLoaded = ref(false)  // 考试数据是否已完全加载
const isSubmitting = ref(false)  // 是否正在提交（防止重复提交）

// 计算属性
const currentQuestion = computed(() => {
  return examData.value.questions[currentQuestionIndex.value] || null
})

const answeredCount = computed(() => {
  return examData.value.questions?.filter(q => userAnswersMap.value.has(q.id)).length || 0
})

const unansweredCount = computed(() => {
  return (examData.value.questions?.length || 0) - answeredCount.value
})

const markedCount = computed(() => {
  return markedQuestions.value.size
})

const progressPercentage = computed(() => {
  const total = examData.value.questions?.length || 0
  return total > 0 ? Math.round((answeredCount.value / total) * 100) : 0
})

// 获取考试总时长（秒）
const getTotalExamTime = () => {
  // 优先使用考试安排的总时长
  if (examData.value.totalExamDuration) {
    return examData.value.totalExamDuration * 60  // 转换为秒
  }

  // 备用方案：从考试记录中获取
  if (examData.value.examRecord?.totalTime) {
    return examData.value.examRecord.totalTime * 60  // 转换为秒
  }

  // 最后备用：根据开始和结束时间计算
  const recordStartTime = examData.value.examRecord?.startTime ? new Date(examData.value.examRecord.startTime).getTime() : examStartTime.value
  const examEndTime = examData.value.examRecord?.endTime ? new Date(examData.value.examRecord.endTime).getTime() : 0

  if (examEndTime && recordStartTime) {
    return Math.round((examEndTime - recordStartTime) / 1000)  // 转换为秒
  }

  return 3600  // 默认1小时
}

const timePercentage = computed(() => {
  const totalTime = getTotalExamTime()
  const elapsedTime = totalTime - remainingTime.value  // 已用时间
  const percentage = Math.round((elapsedTime / totalTime) * 100)

  return Math.max(0, Math.min(100, percentage))
})

const timeProgressColor = computed(() => {
  const percentage = timePercentage.value

  // 使用线性渐变色彩，提供更丰富的视觉反馈
  if (percentage < 50) {
    // 绿色渐变：充足时间
    return 'linear-gradient(90deg, #67c23a 0%, #85ce61 100%)'
  } else if (percentage < 75) {
    // 黄色渐变：时间适中
    return 'linear-gradient(90deg, #e6a23c 0%, #ebb563 100%)'
  } else if (percentage < 90) {
    // 橙色渐变：时间紧张
    return 'linear-gradient(90deg, #ff9800 0%, #ffb74d 100%)'
  } else {
    // 红色渐变：时间危急
    return 'linear-gradient(90deg, #f56c6c 0%, #ff8a80 100%)'
  }
})

// 监听剩余时间变化，确保进度条正常更新
watch(remainingTime, (newTime, oldTime) => {
  // 添加调试信息
  const totalTime = getTotalExamTime()
  const percentage = Math.round(((totalTime - newTime) / totalTime) * 100)
  console.log(`进度条更新: 剩余时间 ${newTime}s, 总时长 ${totalTime}s, 进度 ${percentage}%`)
})

// 生命周期
// 监听页面离开事件，提醒用户保存状态
const handleBeforeUnload = (event) => {
  // 如果有答题记录，显示离开提示并自动保存
  if (answeredCount.value > 0) {
    // 自动保存当前答题进度
    saveExamProgress()

    event.preventDefault()
    event.returnValue = '您已经开始了答题，离开页面将保存您的答题进度。确定要离开吗？'
    return event.returnValue
  }
}

// 监听页面可见性变化，处理页面切换
const handleVisibilityChange = () => {
  if (document.visibilityState === 'hidden') {
    // 页面隐藏时，自动保存所有答案
    console.log('页面隐藏，自动保存答题进度')
    saveExamProgress()
  } else if (document.visibilityState === 'visible') {
    // 页面重新可见时，检查考试状态
    console.log('页面重新可见')
    if (remainingTime.value <= 0) {
      ElMessage.warning('考试时间已到')
      autoSubmitExam()
    }
  }
}

onMounted(() => {
  const examArrangementId = route.params.examId
  const practiceExamRecordId = route.params.examRecordId

  if (practiceExamRecordId) {
    // 模拟考试：直接加载已有考试记录
    loadPracticeExam(practiceExamRecordId)
  } else if (examArrangementId) {
    // 正式考试：通过考试安排开始考试
    startExam(examArrangementId)
  }

  // 添加页面离开监听
  window.addEventListener('beforeunload', handleBeforeUnload)
  window.addEventListener('visibilitychange', handleVisibilityChange)
})

onBeforeUnmount(() => {
  // 移除事件监听
  window.removeEventListener('beforeunload', handleBeforeUnload)
  window.removeEventListener('visibilitychange', handleVisibilityChange)

  // 清理定时器
  if (timerInterval.value) {
    clearInterval(timerInterval.value)
  }
  if (autoSaveInterval.value) {
    clearInterval(autoSaveInterval.value)
  }
})

// 开始考试
const startExam = async (examArrangementId) => {
  try {
    // 检查是否已有未完成的考试记录
    try {
      // 先尝试获取用户在该考试安排下的未完成记录
      const statusCheckRes = await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/onlineExam/checkExistingExam',
        params: {
          examArrangementId: parseInt(examArrangementId)
        }
      })

      if (statusCheckRes.data.code === 0 && statusCheckRes.data.data) {
        // 发现未完成的考试记录，询问用户是否继续
        try {
          await ElMessageBox.confirm(
            '检测到您有未完成的考试记录，是否继续之前的考试？',
            '继续考试',
            {
              confirmButtonText: '继续考试',
              cancelButtonText: '重新开始',
              type: 'info'
            }
          )

          // 用户选择继续，直接使用已有的考试记录
          const existingExamRecordId = statusCheckRes.data.data.examRecordId
          console.log('继续已有考试，记录ID:', existingExamRecordId)

          // 加载已有考试数据（内部已包含恢复状态检查）
          await loadExistingExam(existingExamRecordId)
          return

        } catch (error) {
          // 用户选择重新开始，继续创建新的考试记录
          console.log('用户选择重新开始考试')
        }
      }
    } catch (error) {
      // 检查失败，继续创建新考试
      console.log('检查现有考试记录失败，创建新考试:', error)
    }

    // 创建新的考试记录
    const startRes = await request({
      method: 'post',
      url: 'http://127.0.0.1:8080/onlineExam/startExam',
      data: {
        examArrangementId: parseInt(examArrangementId)
      }
    })

    if (startRes.data.code !== 0) {
      ElMessage.error('开始考试失败：' + startRes.data.msg)
      router.push('/user/examList')
      return
    }

    const examRecordId = startRes.data.data.examRecordId
    console.log('创建新考试记录，ID:', examRecordId)

    // 加载考试数据
    await loadNewExam(examRecordId, startRes.data.data.examArrangement)

  } catch (error) {
    console.error('开始考试失败:', error)
    ElMessage.error('开始考试失败')
    router.push('/user/examList')
  }
}

// 加载已有考试数据
const loadExistingExam = async (examRecordId) => {
  try {
    // 先获取恢复信息以获取准确的剩余时间
    const resumeRes = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/onlineExam/getExamResumeInfo',
      params: {
        examRecordId: examRecordId
      }
    })

    if (resumeRes.data.code !== 0) {
      ElMessage.error('获取考试恢复信息失败：' + resumeRes.data.msg)
      router.push('/user/examList')
      return
    }

    const resumeInfo = resumeRes.data.data
    console.log('考试恢复信息:', resumeInfo)

    // 检查是否可以继续考试
    if (!resumeInfo.canResume) {
      ElMessage.warning(resumeInfo.reason || '无法继续考试')
      router.push('/user/examList')
      return
    }

    // 设置准确的剩余时间
    if (resumeInfo.remainingTime !== undefined) {
      remainingTime.value = Math.round(resumeInfo.remainingTime * 60)
      console.log('设置剩余时间:', remainingTime.value, '秒')
    }

    // 获取考试题目和已保存的答案
    const questionsRes = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/onlineExam/getExamQuestions',
      params: {
        examRecordId: examRecordId
      }
    })

    if (questionsRes.data.code !== 0) {
      ElMessage.error('获取考试题目失败：' + questionsRes.data.msg)
      router.push('/user/examList')
      return
    }

    // 使用后端返回的数据（已包含 examArrangement）
    examData.value = questionsRes.data.data

    console.log('加载已有考试完成，paper 数据:', examData.value.paper)
    console.log('加载已有考试完成，试卷名称:', examData.value.paper?.name)
    console.log('加载已有考试完成，考试安排信息:', examData.value.examArrangement)

    // 初始化数据
    await initializeExamData()

  } catch (error) {
    console.error('加载已有考试失败:', error)
    ElMessage.error('加载考试失败')
    router.push('/user/examList')
  }
}

// 加载新考试数据
const loadNewExam = async (examRecordId, examArrangement) => {
  try {
    console.log('=== 开始加载新考试 ===')
    console.log('传入的考试安排信息:', examArrangement)
    console.log('考试安排名称:', examArrangement.name)

    examStartTime.value = new Date().getTime()

    // 获取考试题目和准确的时间信息
    const questionsRes = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/onlineExam/getExamQuestions',
      params: {
        examRecordId: examRecordId
      }
    })

    if (questionsRes.data.code !== 0) {
      ElMessage.error('获取考试题目失败：' + questionsRes.data.msg)
      router.push('/user/examList')
      return
    }

    console.log('后端返回的完整数据:', questionsRes.data.data)
    console.log('后端返回的 paper:', questionsRes.data.data.paper)
    console.log('后端返回的 examArrangement:', questionsRes.data.data.examArrangement)

    // 先保存考试安排信息，再赋值其他数据
    examData.value = {
      ...questionsRes.data.data,
      examArrangement: examArrangement  // 确保考试安排信息被保存
    }

    console.log('最终 examData.value.paper:', examData.value.paper)
    console.log('最终试卷名称:', examData.value.paper?.name)
    console.log('最终 examData.value.examArrangement:', examData.value.examArrangement)
    console.log('最终考试安排名称:', examData.value.examArrangement?.name)

    // 使用后端返回的考试总时长
    if (questionsRes.data.data.totalExamDuration !== undefined) {
      const totalDurationMinutes = questionsRes.data.data.totalExamDuration
      console.log('✅ 后端返回的考试总时长:', totalDurationMinutes, '分钟')

      // 将总时长保存到组件数据中，供前端显示使用
      examData.value.totalExamDuration = totalDurationMinutes
    } else {
      // 备用方案：前端计算考试总时长
      if (examArrangement.startTime && examArrangement.endTime) {
        const startTime = new Date(examArrangement.startTime).getTime()
        const endTime = new Date(examArrangement.endTime).getTime()
        const totalDurationMinutes = Math.round((endTime - startTime) / (60 * 1000))

        console.log('✅ 前端计算的考试总时长:', {
          开始时间: new Date(startTime),
          结束时间: new Date(endTime),
          总时长: totalDurationMinutes + ' 分钟'
        })

        examData.value.totalExamDuration = totalDurationMinutes
      }
    }

    // 设置剩余时间：从当前时间到考试结束时间
    if (examArrangement.endTime) {
      const endTime = new Date(examArrangement.endTime).getTime()
      const now = new Date().getTime()
      const remainingSeconds = Math.round((endTime - now) / 1000)

      if (remainingSeconds > 0) {
        remainingTime.value = remainingSeconds
        console.log('✅ 设置剩余时间（当前时间到结束时间）:', remainingTime.value, '秒 (' + Math.round(remainingSeconds / 60) + ' 分钟)')
        console.log('  当前时间:', new Date(now).toLocaleString())
        console.log('  结束时间:', new Date(endTime).toLocaleString())
      } else {
        // 考试已结束
        remainingTime.value = 0
        console.warn('⚠️ 考试已结束')
        ElMessage.error('考试已结束')
        router.push('/user/examList')
        return
      }
    } else if (examData.value.totalExamDuration) {
      // 备用方案：使用考试总时长
      remainingTime.value = examData.value.totalExamDuration * 60
      console.log('✅ 设置剩余时间（使用总时长）:', remainingTime.value, '秒 (' + examData.value.totalExamDuration + ' 分钟)')
    }

    // 初始化数据
    await initializeExamData()

  } catch (error) {
    console.error('加载新考试失败:', error)
    ElMessage.error('加载考试失败')
    router.push('/user/examList')
  }
}

// 加载模拟考试
const loadPracticeExam = async (examRecordId) => {
  try {
    console.log('=== 开始加载模拟考试，记录ID:', examRecordId, '===')

    // 先获取恢复信息以检查考试状态
    const resumeRes = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/onlineExam/getExamResumeInfo',
      params: {
        examRecordId: examRecordId
      }
    })

    if (resumeRes.data.code !== 0) {
      ElMessage.error('获取考试信息失败：' + resumeRes.data.msg)
      router.push('/user/practiceExam')
      return
    }

    const resumeInfo = resumeRes.data.data
    console.log('考试状态信息:', resumeInfo)

    // 检查考试是否已完成
    if (resumeInfo.examRecord && resumeInfo.examRecord.status === 1) {
      ElMessage.info('该考试已完成，正在跳转到结果页...')
      setTimeout(() => {
        router.push(`/user/examResult/${examRecordId}`)
      }, 1000)
      return
    }

    // 检查是否可以继续考试
    if (!resumeInfo.canResume) {
      ElMessage.warning(resumeInfo.reason || '无法继续考试')
      router.push('/user/practiceExam')
      return
    }

    // 保存当前考试记录ID到 localStorage，用于刷新后恢复
    localStorage.setItem('currentPracticeExamId', examRecordId)
    console.log('已保存模拟考试ID到 localStorage:', examRecordId)

    // 设置准确的剩余时间
    if (resumeInfo.remainingTime !== undefined) {
      remainingTime.value = Math.round(resumeInfo.remainingTime * 60)
      console.log('设置剩余时间:', remainingTime.value, '秒')
    }

    // 获取考试题目和已保存的答案
    const questionsRes = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/onlineExam/getExamQuestions',
      params: {
        examRecordId: examRecordId
      }
    })

    if (questionsRes.data.code !== 0) {
      ElMessage.error('获取考试题目失败：' + questionsRes.data.msg)
      router.push('/user/practiceExam')
      return
    }

    console.log('模拟考试 - 后端返回的数据:', questionsRes.data.data)
    console.log('模拟考试 - 后端返回的 paper:', questionsRes.data.data.paper)

    examData.value = questionsRes.data.data

    console.log('模拟考试 - 最终试卷数据:', examData.value.paper)
    console.log('模拟考试 - 最终试卷名称:', examData.value.paper?.name)

    // 使用后端返回的准确时间信息（覆盖之前的设置）
    if (questionsRes.data.data.remainingTime !== undefined) {
      remainingTime.value = Math.round(questionsRes.data.data.remainingTime * 60)
      console.log('✅ 模拟考试剩余时间:', remainingTime.value, '秒')
    }

    // 设置模拟考试的总时长（从考试记录获取）
    if (questionsRes.data.data.examRecord && questionsRes.data.data.examRecord.totalTime) {
      examData.value.totalExamDuration = questionsRes.data.data.examRecord.totalTime
      console.log('✅ 模拟考试总时长:', examData.value.totalExamDuration, '分钟')
    }

    // 初始化数据
    await initializeExamData()

    console.log('模拟考试加载完成')

  } catch (error) {
    console.error('加载模拟考试失败:', error)
    ElMessage.error('加载模拟考试失败')
    router.push('/user/practiceExam')
  }
}

// 初始化考试数据
const initializeExamData = async () => {
  console.log('=== 最终时间信息汇总 ===')
  console.log('剩余时间:', remainingTime.value, '秒 (' + Math.round(remainingTime.value / 60) + ' 分钟)')
  console.log('考试总时长:', examData.value.totalExamDuration || examData.value.examRecord?.totalTime, '分钟')
  console.log('考试记录时长:', examData.value.examRecord?.totalTime, '分钟')

  console.log('考试数据加载完成:', {
    examRecord: examData.value.examRecord,
    examRecordId: examData.value.examRecord?.id,
    paper: examData.value.paper,
    questionsCount: examData.value.questions?.length || 0,
    userAnswersCount: examData.value.userAnswers?.length || 0
  })

  // 初始化用户答案映射
  if (examData.value.userAnswers) {
    console.log('从后端获取的已保存答案:', examData.value.userAnswers)
    examData.value.userAnswers.forEach(answer => {
      console.log('恢复答案:', {
        questionId: answer.questionId,
        userAnswer: answer.userAnswer
      })
      userAnswersMap.value.set(answer.questionId, answer.userAnswer)
    })
    console.log('答案映射初始化完成，总数:', userAnswersMap.value.size)
  } else {
    console.log('没有找到已保存的答案')
  }

  console.log('第一道题目:', examData.value.questions[0])

  // 初始化当前题目答案
  initCurrentAnswer()

  // 恢复标记状态
  restoreMarkedQuestions()

  // 标记数据已完全加载
  examDataLoaded.value = true
  console.log('考试数据加载完成，设置 examDataLoaded = true')

  // 启动倒计时
  startTimer()

  // 启动自动保存
  startAutoSave()
}

// 初始化当前题目答案
const initCurrentAnswer = () => {
  if (!currentQuestion.value) return

  const questionId = currentQuestion.value.id
  const savedAnswer = userAnswersMap.value.get(questionId) || ''

  console.log('初始化答案:', {
    questionId,
    questionType: currentQuestion.value.type,
    savedAnswer
  })

  if (currentQuestion.value.type === 2) {
    // 多选题 (type=2)
    multiSelectAnswers.value = savedAnswer ? savedAnswer.split(',').filter(s => s.trim()) : []
  } else {
    // 单选题 (type=1) 和判断题 (type=3)
    currentAnswer.value = savedAnswer
  }

  console.log('初始化后的答案状态:', {
    currentAnswer: currentAnswer.value,
    multiSelectAnswers: multiSelectAnswers.value
  })
}

// 启动倒计时
const startTimer = () => {
  // 立即更新一次时间显示
  updateRemainingTime()

  timerInterval.value = setInterval(() => {
    updateRemainingTime()
  }, 1000) // 每秒更新一次
}

// 启动自动保存
const startAutoSave = () => {
  // 每30秒自动保存一次答题进度
  autoSaveInterval.value = setInterval(() => {
    saveExamProgress()
  }, 30000) // 30秒自动保存一次
}

// 更新剩余时间
const updateRemainingTime = () => {
  // 如果正在提交，不再执行任何操作
  if (isSubmitting.value) {
    return
  }

  remainingTime.value--

  // 每60秒同步一次服务器时间，确保准确性
  if (remainingTime.value > 0 && remainingTime.value % 60 === 0) {
    syncTimeWithServer()
  }

  if (remainingTime.value <= 0) {
    // 标记为正在提交，防止重复触发
    isSubmitting.value = true
    // 在自动提交前再次验证服务器时间
    remainingTime.value = 0

    // 清除定时器
    if (timerInterval.value) {
      clearInterval(timerInterval.value)
      timerInterval.value = null
    }

    // 验证服务器时间，确认考试确实已结束
    validateTimeBeforeSubmit()
  } else if (remainingTime.value === 300) {
    ElMessage.warning('距离考试结束还有5分钟，请注意时间！')
  } else if (remainingTime.value === 60) {
    ElMessage.warning('距离考试结束还有1分钟，请尽快完成答题！')
  } else if (remainingTime.value === 30) {
    ElMessage.warning('距离考试结束还有30秒！')
  } else if (remainingTime.value === 10) {
    ElMessage.warning('距离考试结束还有10秒！')
  }
}

// 与服务器同步时间
const syncTimeWithServer = async () => {
  try {
    const response = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/onlineExam/getExamQuestions',
      params: {
        examRecordId: examData.value.examRecord.id
      }
    })

    if (response.data.code === 0 && response.data.data.remainingTime !== undefined) {
      const serverRemainingTime = Math.round(response.data.data.remainingTime * 60)
      // 如果服务器时间与前端时间差异超过10秒，使用服务器时间
      if (Math.abs(serverRemainingTime - remainingTime.value) > 10) {
        remainingTime.value = serverRemainingTime
        console.log('时间已同步:', remainingTime.value, '秒')
      }
    }
  } catch (error) {
    console.error('同步时间失败:', error)
    // 同步失败时继续使用前端计时
  }
}

// 提交前验证时间
const validateTimeBeforeSubmit = async () => {
  // 如果正在提交，不再执行
  if (isSubmitting.value) {
    return
  }

  try {
    ElMessage.info('正在验证考试时间...')

    const response = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/onlineExam/getExamQuestions',
      params: {
        examRecordId: examData.value.examRecord.id
      }
    })

    if (response.data.code === 0) {
      const serverRemainingTime = response.data.data.remainingTime
      console.log('提交前服务器时间验证:', serverRemainingTime, '分钟')

      // 如果服务器显示还有时间，继续考试
      if (serverRemainingTime > 0) {
        remainingTime.value = Math.round(serverRemainingTime * 60)
        isSubmitting.value = false // 重置提交标志
        ElMessage.success('时间验证完成，继续考试')
        startTimer() // 重新开始计时
        return
      }
    }

    // 确认时间已到，自动提交
    ElMessage.warning('考试时间已到，系统将自动提交考试')
    autoSubmitExam()

  } catch (error) {
    console.error('验证时间失败:', error)
    // 验证失败时为了安全，不自动提交，而是继续考试
    ElMessage.warning('时间验证失败，继续考试以确保数据安全')
    remainingTime.value = 300 // 给5分钟额外时间
    isSubmitting.value = false // 重置提交标志
    startTimer()
  }
}

// 自动提交考试
const autoSubmitExam = async () => {
  let loadingInstance = null
  try {
    ElMessage.warning('考试时间已到，系统正在自动提交...')

    loadingInstance = ElLoading.service({
      lock: true,
      text: '考试时间已到，正在自动提交并计算成绩...',
      background: 'rgba(0, 0, 0, 0.7)'
    })

    console.log('自动提交考试，考试记录对象:', examData.value.examRecord)
    console.log('自动提交考试，考试记录ID:', examData.value.examRecord?.id)

    if (!examData.value.examRecord || !examData.value.examRecord.id) {
      console.error('考试记录ID不存在')
      if (loadingInstance) {
        loadingInstance.close()
      }
      ElMessage.error('考试记录异常')
      router.push('/user/examList')
      return
    }

    // 在自动提交前最后一次保存所有答案，确保最后一题的答案也能保存
    console.log('=== 自动提交前最后一次保存答案 ===')
    try {
      await saveExamProgress()
      console.log('自动提交前答案保存完成')
    } catch (error) {
      console.error('自动提交前保存答案失败:', error)
    }

    const res = await request({
      method: 'post',
      url: 'http://127.0.0.1:8080/onlineExam/submitExam',
      data: {
        examRecordId: examData.value.examRecord.id
      }
    })

    // 关闭加载
    if (loadingInstance) {
      loadingInstance.close()
    }

    // 清除本地存储的标记数据
    clearMarkedQuestions()

    // 清除模拟考试ID（如果是模拟考试）
    localStorage.removeItem('currentPracticeExamId')

    // 清理定时器
    if (timerInterval.value) {
      clearInterval(timerInterval.value)
    }
    if (autoSaveInterval.value) {
      clearInterval(autoSaveInterval.value)
    }

    if (res.data.code === 0) {
      // 停止定时器，防止重复提交
      timerInterval.value = null
      autoSaveInterval.value = null

      // 显示自动提交成功消息
      ElMessageBox.alert(
        `考试时间已到，系统已自动提交！\n您的得分：${res.data.data.totalScore}分\n考试状态：${res.data.data.passStatus}`,
        '自动提交成功',
        {
          confirmButtonText: '查看详细结果',
          type: 'success',
          callback: () => {
            // 跳转到考试结果页面
            router.push(`/user/examResult/${examData.value.examRecord.id}`)
          }
        }
      )
    } else {
      ElMessage.error('自动提交考试失败：' + res.data.msg)
      // 提交失败也跳转到考试列表，防止用户留在页面
      setTimeout(() => {
        router.push('/user/examList')
      }, 2000)
    }
  } catch (error) {
    // 确保关闭加载
    if (loadingInstance) {
      loadingInstance.close()
    }

    // 清理定时器
    if (timerInterval.value) {
      clearInterval(timerInterval.value)
      timerInterval.value = null
    }
    if (autoSaveInterval.value) {
      clearInterval(autoSaveInterval.value)
      autoSaveInterval.value = null
    }

    console.error('自动提交考试失败:', error)
    ElMessage.error('自动提交考试失败，系统将返回考试列表')

    // 出错后也跳转到考试列表
    setTimeout(() => {
      router.push('/user/examList')
    }, 2000)
  }
}

// 处理答案变化（单选题和判断题）
const handleAnswerChange = async (value) => {
  console.log('handleAnswerChange 调用 - 调试信息:', {
    currentQuestion: currentQuestion.value,
    examData: examData.value,
    examRecord: examData.value?.examRecord,
    questionId: currentQuestion.value?.id,
    answerValue: value,
    examDataLoaded: examDataLoaded.value
  })

  // 确保数据已完全加载
  if (!examDataLoaded.value) {
    console.log('考试数据未完全加载，跳过API调用')
    return
  }

  if (!currentQuestion.value || !examData.value.examRecord) {
    console.log('条件检查失败，跳过API调用')
    return
  }

  console.log('单选/判断题答案变化:', {
    questionId: currentQuestion.value.id,
    questionType: currentQuestion.value.type,
    selectedValue: value
  })

  try {
    await request({
      method: 'post',
      url: 'http://127.0.0.1:8080/onlineExam/saveAnswer',
      data: {
        examRecordId: examData.value.examRecord.id,
        questionId: currentQuestion.value.id,
        answer: value
      }
    })

    // 更新本地答案映射
    userAnswersMap.value.set(currentQuestion.value.id, value)
    currentAnswer.value = value // 确保本地状态同步

    console.log('答案保存成功')

  } catch (error) {
    console.error('保存答案失败:', error)
    ElMessage.error('保存答案失败')
  }
}

// 处理多选题答案变化
const handleMultiAnswerChange = async (values) => {
  console.log('handleMultiAnswerChange 调用 - 调试信息:', {
    currentQuestion: currentQuestion.value,
    examData: examData.value,
    examRecord: examData.value?.examRecord,
    questionId: currentQuestion.value?.id,
    selectedValues: values,
    examDataLoaded: examDataLoaded.value
  })

  // 确保数据已完全加载
  if (!examDataLoaded.value) {
    console.log('多选题考试数据未完全加载，跳过API调用')
    return
  }

  if (!currentQuestion.value || !examData.value.examRecord) {
    console.log('多选题条件检查失败，跳过API调用')
    return
  }

  const answer = values.join(',')
  console.log('多选题答案变化:', {
    questionId: currentQuestion.value.id,
    selectedValues: values,
    joinedAnswer: answer
  })

  try {
    await request({
      method: 'post',
      url: 'http://127.0.0.1:8080/onlineExam/saveAnswer',
      data: {
        examRecordId: examData.value.examRecord.id,
        questionId: currentQuestion.value.id,
        answer: answer
      }
    })

    // 更新本地答案映射
    userAnswersMap.value.set(currentQuestion.value.id, answer)
    multiSelectAnswers.value = [...values] // 确保本地状态同步

    console.log('多选题答案保存成功')

  } catch (error) {
    console.error('保存答案失败:', error)
    ElMessage.error('保存答案失败')
  }
}

// 导航点击
const handleNavClick = (index) => {
  currentQuestionIndex.value = index
  initCurrentAnswer()
}

// 上一题
const handlePrevQuestion = () => {
  if (currentQuestionIndex.value > 0) {
    currentQuestionIndex.value--
    initCurrentAnswer()
  }
}

// 下一题
const handleNextQuestion = () => {
  if (currentQuestionIndex.value < examData.value.questions.length - 1) {
    currentQuestionIndex.value++
    initCurrentAnswer()
  }
}

// 标记题目
const toggleMarkQuestion = () => {
  if (!currentQuestion.value) return

  const questionId = currentQuestion.value.id
  const wasMarked = markedQuestions.value.has(questionId)

  // 动画效果：先移除再添加，确保Vue能检测到变化
  markedQuestions.value.delete(questionId)
  currentQuestion.value.isMarked = false

  if (!wasMarked) {
    // 添加标记
    nextTick(() => {
      markedQuestions.value.add(questionId)
      currentQuestion.value.isMarked = true
      ElMessage.success('题目已标记 📌')
    })
  } else {
    ElMessage.info('已取消标记')
  }

  console.log('标记状态切换:', {
    questionId,
    wasMarked,
    isNowMarked: !wasMarked,
    totalMarked: markedQuestions.value.size
  })

  // 保存标记状态到本地存储
  saveMarkedQuestions()
}

// 保存标记状态到本地存储
const saveMarkedQuestions = () => {
  const examRecordId = examData.value.examRecord?.id
  if (!examRecordId) return

  const markedArray = Array.from(markedQuestions.value)
  const storageKey = `exam_marks_${examRecordId}`
  localStorage.setItem(storageKey, JSON.stringify(markedArray))
  console.log('保存标记状态:', { examRecordId, markedCount: markedArray.length })
}

// 恢复标记状态从本地存储
const restoreMarkedQuestions = () => {
  const examRecordId = examData.value.examRecord?.id
  if (!examRecordId) return

  const storageKey = `exam_marks_${examRecordId}`
  const savedMarks = localStorage.getItem(storageKey)

  if (savedMarks) {
    try {
      const markedArray = JSON.parse(savedMarks)
      markedQuestions.value = new Set(markedArray)

      // 更新题目的标记状态
      examData.value.questions?.forEach(question => {
        question.isMarked = markedQuestions.value.has(question.id)
      })

      console.log('恢复标记状态:', { examRecordId, restoredCount: markedArray.length })
    } catch (error) {
      console.error('恢复标记状态失败:', error)
      localStorage.removeItem(storageKey) // 清除损坏的数据
    }
  }
}

// 清除标记状态
const clearMarkedQuestions = () => {
  const examRecordId = examData.value.examRecord?.id
  if (!examRecordId) return

  const storageKey = `exam_marks_${examRecordId}`
  localStorage.removeItem(storageKey)
  markedQuestions.value.clear()

  console.log('清除标记状态:', { examRecordId })
}

// ==================== 收藏功能 ====================

// 检查题目是否已收藏
const isQuestionFavorited = (questionId) => {
  return favoriteQuestions.value.has(questionId)
}

// 切换收藏状态
const toggleFavoriteQuestion = async () => {
  if (!currentQuestion.value) return

  const questionId = currentQuestion.value.id
  const userId = localStorage.getItem('userId')

  if (!userId) {
    ElMessage.warning('请先登录')
    return
  }

  const isFavorited = favoriteQuestions.value.has(questionId)

  try {
    if (isFavorited) {
      // 取消收藏
      await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/cancelFavorite',
        params: {
          userId: userId,
          questionId: questionId
        }
      })

      // 从收藏集合中移除
      favoriteQuestions.value.delete(questionId)

      ElMessage.success('已取消收藏')
      console.log('取消收藏题目:', { questionId, totalFavorited: favoriteQuestions.value.size })
    } else {
      // 添加收藏
      await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/addFavoriteQuestion',
        params: {
          userId: userId,
          questionId: questionId,
          category: '',
          note: ''
        }
      })

      // 添加到收藏集合
      favoriteQuestions.value.add(questionId)

      ElMessage.success('已添加到收藏 ⭐')
      console.log('收藏题目:', { questionId, totalFavorited: favoriteQuestions.value.size })
    }
  } catch (error) {
    console.error('收藏操作失败:', error)
    ElMessage.error('收藏操作失败')
  }
}

// 获取题目导航样式
const getQuestionNavClass = (questionId, index) => {
  const classes = []
  if (index === currentQuestionIndex.value) {
    classes.push('current')
  }
  if (userAnswersMap.value.has(questionId)) {
    classes.push('answered')
  } else {
    classes.push('unanswered')
  }
  // 移除标记题目的样式，只显示标记符号
  return classes
}

// 提交考试
const handleSubmitExam = () => {
  submitDialogVisible.value = true
}

// 确认提交考试
const confirmSubmitExam = async () => {
  let loadingInstance = null
  try {
    submitDialogVisible.value = false

    ElMessage.info('正在提交考试，请稍候...')
    loadingInstance = ElLoading.service({
      lock: true,
      text: '正在提交考试并计算成绩...',
      background: 'rgba(0, 0, 0, 0.7)'
    })

    console.log('提交考试，考试记录对象:', examData.value.examRecord)
    console.log('提交考试，考试记录ID:', examData.value.examRecord?.id)

    if (!examData.value.examRecord || !examData.value.examRecord.id) {
      console.error('考试记录ID不存在')
      if (loadingInstance) {
        loadingInstance.close()
      }
      ElMessage.error('考试记录异常，请重新开始考试')
      return
    }

    // 在提交前最后一次保存所有答案，确保最后一题的答案也能保存
    console.log('=== 提交前最后一次保存答案 ===')
    try {
      await saveExamProgress()
      console.log('提交前答案保存完成')
    } catch (error) {
      console.error('提交前保存答案失败:', error)
      ElMessage.warning('保存最后答案时出现问题，但将继续提交...')
    }

    const res = await request({
      method: 'post',
      url: 'http://127.0.0.1:8080/onlineExam/submitExam',
      data: {
        examRecordId: examData.value.examRecord.id
      }
    })

    // 关闭加载
    if (loadingInstance) {
      loadingInstance.close()
    }

    if (res.data.code === 0) {
      ElMessage.success('考试提交成功！')

      // 清除本地存储的标记数据
      clearMarkedQuestions()

      // 清除模拟考试ID（如果是模拟考试）
      localStorage.removeItem('currentPracticeExamId')

      // 清理定时器
      if (timerInterval.value) {
        clearInterval(timerInterval.value)
      }
      if (autoSaveInterval.value) {
        clearInterval(autoSaveInterval.value)
      }

      // 显示简短的成功提示，然后跳转到结果页面
      ElMessageBox.alert(
        `考试已提交！\n您的得分：${res.data.data.totalScore}分\n考试状态：${res.data.data.passStatus}`,
        '提交成功',
        {
          confirmButtonText: '查看详细结果',
          type: 'success',
          callback: () => {
            // 跳转到考试结果页面
            router.push(`/user/examResult/${examData.value.examRecord.id}`)
          }
        }
      )
    } else {
      ElMessage.error('提交考试失败：' + res.data.msg)
    }
  } catch (error) {
    // 确保关闭加载
    if (loadingInstance) {
      loadingInstance.close()
    }
    console.error('提交考试失败:', error)
    ElMessage.error('提交考试失败，请重试')
  }
}

// 获取题目类型文本
const getQuestionTypeText = (type) => {
  switch (type) {
    case 1: return '单选题'
    case 2: return '多选题'
    case 3: return '判断题'
    default: return '未知题型'
  }
}

// 获取题目类型标签颜色
const getQuestionTypeTagType = (type) => {
  switch (type) {
    case 1: return 'primary'  // 单选题 - 蓝色
    case 2: return 'success'  // 多选题 - 绿色
    case 3: return 'warning'  // 判断题 - 橙色
    default: return 'info'
  }
}

// 解析选项
const parseOptions = (optionsStr) => {
  if (!optionsStr) {
    console.warn('选项字符串为空:', optionsStr)
    return []
  }

  try {
    console.log('解析选项原始字符串:', optionsStr)

    // 假设选项格式为 "A.选项1内容,B.选项2内容,C.选项3内容,D.选项4内容"
    const options = optionsStr.split(',').map((option, index) => {
      const trimmedOption = option.trim()
      if (!trimmedOption) return null

      const parts = trimmedOption.split('.')
      if (parts.length >= 2) {
        return {
          key: parts[0].trim().toUpperCase(),
          value: parts.slice(1).join('.').trim()
        }
      } else {
        // 如果没有点号分隔符，使用序号作为key
        return {
          key: String.fromCharCode(65 + index), // A, B, C, D
          value: trimmedOption
        }
      }
    }).filter(option => option !== null && option.key)

    console.log('解析后的选项:', options)
    return options
  } catch (error) {
    console.error('解析选项失败:', error, optionsStr)
    return []
  }
}

// 格式化题目标题
const formatQuestionTitle = (title, index) => {
  if (!title) return ''
  return `${index}. ${title}`
}

// 格式化时间（支持小时、分钟、秒显示）
const formatTime = (seconds) => {
  if (seconds <= 0) return '00:00:00'

  const hours = Math.floor(seconds / 3600)
  const minutes = Math.floor((seconds % 3600) / 60)
  const secs = Math.floor(seconds % 60)

  // 根据时间长短选择显示格式
  if (hours > 0) {
    return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`
  } else {
    return `${minutes.toString().padStart(2, '0')}:${secs.toString().padStart(2, '0')}`
  }
}


// 保存考试进度（批量保存）
const saveExamProgress = async () => {
  if (!examDataLoaded.value || !examData.value.examRecord) {
    console.log('考试数据未完全加载，跳过进度保存')
    return
  }

  try {
    // 收集所有已答题目
    const answers = {}

    // 从 userAnswersMap 中收集答案
    for (const [questionId, answer] of userAnswersMap.value.entries()) {
      if (answer && answer.trim()) {
        answers[questionId.toString()] = answer
      }
    }

    if (Object.keys(answers).length === 0) {
      console.log('没有需要保存的答案')
      return
    }

    console.log('保存考试进度:', {
      examRecordId: examData.value.examRecord.id,
      answersCount: Object.keys(answers).length,
      answers: answers
    })

    const res = await request({
      method: 'post',
      url: 'http://127.0.0.1:8080/onlineExam/saveExamProgress',
      data: {
        examRecordId: examData.value.examRecord.id,
        answers: answers
      }
    })

    if (res.data.code === 0) {
      console.log('考试进度保存成功:', res.data.data)
      // 可以在这里显示保存成功的提示（可选）
    } else {
      console.error('考试进度保存失败:', res.data.msg)
    }
  } catch (error) {
    console.error('保存考试进度失败:', error)
  }
}


// 退出考试
const handleExitExam = async () => {
  try {
    // 判断是否是模拟考试
    const isPracticeExam = !!route.params.examRecordId

    const confirmMessage = isPracticeExam
      ? '确定要退出模拟考试吗？退出后本次考试的所有数据将被删除，不会保存任何记录。'
      : '确定要退出考试吗？退出后当前的答题进度将被保存，您可以稍后继续考试。'

    await ElMessageBox.confirm(
      confirmMessage,
      '退出考试确认',
      {
        confirmButtonText: '确定退出',
        cancelButtonText: '继续考试',
        type: 'warning'
      }
    )

    // 清理定时器
    if (timerInterval.value) {
      clearInterval(timerInterval.value)
    }

    if (isPracticeExam) {
      // 模拟考试：删除草稿数据
      const examRecordId = examData.value.examRecord?.id
      const paperId = examData.value.paper?.id

      if (examRecordId || paperId) {
        try {
          await request({
            method: 'post',
            url: 'http://127.0.0.1:8080/onlineExam/deletePracticeExamDraft',
            data: {
              examRecordId: examRecordId,
              paperId: paperId
            }
          })
          console.log('模拟考试草稿数据已删除')
        } catch (error) {
          console.error('删除草稿数据失败:', error)
        }
      }

      // 清除 localStorage 中的模拟考试ID
      localStorage.removeItem('currentPracticeExamId')

      ElMessage.success('模拟考试已退出，所有数据已清除')
      router.push('/user/practiceExam')
    } else {
      // 正式考试：保存答题进度
      await saveExamProgress()
      ElMessage.success('考试进度已保存，您可以稍后继续完成')
      router.push('/user/examList')
    }

  } catch (error) {
    // 用户取消退出操作
  }
}
</script>

<style scoped>
.online-exam-container {
  padding: 20px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  height: 100vh;
  width: 100vw;
  margin: 0;
  box-sizing: border-box;
  overflow: hidden;
}

/* 全屏模式下的额外优化 */
.online-exam-container * {
  box-sizing: border-box;
}

/* 调试信息样式 */
.debug-info {
  margin-bottom: 20px;
}

.debug-info :deep(.el-alert__content) p {
  margin: 5px 0;
}


/* 标记脉冲动画 */
@keyframes markPulse {
  0% {
    transform: scale(1);
  }
  50% {
    transform: scale(1.2);
  }
  100% {
    transform: scale(1);
  }
}

.exam-header {
  margin-bottom: 20px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: white;
}

.exam-header :deep(.el-card__body) {
  display: flex;
  justify-content: space-between;
  align-items: center;
}

.exam-info h2 {
  margin: 0 0 10px 0;
  font-size: 24px;
  font-weight: bold;
}

.exam-meta {
  display: flex;
  gap: 20px;
  font-size: 14px;
  opacity: 0.9;
}

.exam-controls {
  display: flex;
  align-items: center;
  gap: 20px;
}

.exit-btn {
  background-color: #e6a23c;
  border-color: #e6a23c;
  color: white;
}

.exit-btn:hover {
  background-color: #cf9236;
  border-color: #cf9236;
}

.exam-timer {
  text-align: right;
  flex: 1;
}

.timer-display {
  display: flex;
  align-items: center;
  justify-content: flex-end;
  gap: 8px;
  font-size: 18px;
  font-weight: bold;
  margin-bottom: 10px;
}

.timer-progress {
  width: 200px;
  margin-top: 8px;
}

/* 增强进度条视觉效果 */
.timer-progress :deep(.el-progress-bar__outer) {
  background-color: #f0f0f0;
  border-radius: 10px;
  overflow: hidden;
  box-shadow: inset 0 1px 3px rgba(0, 0, 0, 0.1);
  position: relative;
}

.timer-progress :deep(.el-progress-bar__inner) {
  border-radius: 10px;
  transition: width 1s linear, background 0.3s ease;
  position: relative;
  overflow: hidden;
}

/* 添加进度条走动光效动画 */
.timer-progress :deep(.el-progress-bar__inner)::before {
  content: '';
  position: absolute;
  top: 0;
  left: -100%;
  width: 100%;
  height: 100%;
  background: linear-gradient(
    90deg,
    transparent 0%,
    rgba(255, 255, 255, 0.4) 30%,
    rgba(255, 255, 255, 0.6) 50%,
    rgba(255, 255, 255, 0.4) 70%,
    transparent 100%
  );
  animation: progress-move 3s linear infinite;
}

/* 进度条脉冲效果 */
.timer-progress :deep(.el-progress-bar__inner)::after {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: radial-gradient(
    ellipse at center,
    rgba(255, 255, 255, 0.2) 0%,
    transparent 70%
  );
  animation: progress-pulse 2s ease-in-out infinite;
}

@keyframes progress-move {
  0% {
    left: -100%;
  }
  100% {
    left: 100%;
  }
}

@keyframes progress-pulse {
  0%, 100% {
    opacity: 0.3;
  }
  50% {
    opacity: 0.8;
  }
}

/* 进度条文本样式 */
.timer-progress :deep(.el-progress__text) {
  font-size: 12px;
  font-weight: 600;
  color: #333;
  text-shadow: 0 1px 2px rgba(255, 255, 255, 0.8);
}

.time-warning {
  color: #e6a23c !important;
  animation: pulse 2s infinite;
}

.time-danger {
  color: #f56c6c !important;
  animation: pulse 1s infinite;
}

@keyframes pulse {
  0% {
    opacity: 1;
  }
  50% {
    opacity: 0.6;
  }
  100% {
    opacity: 1;
  }
}

.timer-progress {
  width: 200px;
}

.exam-content {
  display: grid;
  grid-template-columns: 280px 1fr;
  gap: 24px;
  min-height: calc(100vh - 200px);
  height: calc(100vh - 200px);
}

.question-nav {
  background: rgba(255, 255, 255, 0.95);
  border-radius: 12px;
  padding: 20px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
  backdrop-filter: blur(10px);
  display: flex;
  flex-direction: column;
  height: 100%;
}

.nav-header {
  margin-bottom: 20px;
  padding-bottom: 15px;
  border-bottom: 2px solid #f0f0f0;
}

.nav-header h3 {
  margin: 0 0 15px 0;
  text-align: center;
  color: #333;
  font-size: 18px;
  font-weight: 600;
}

.nav-stats {
  display: flex;
  justify-content: space-between;
  gap: 8px;
}

.stat-item {
  text-align: center;
  flex: 1;
}

.stat-label {
  display: block;
  font-size: 12px;
  color: #666;
  margin-bottom: 4px;
}

.stat-value {
  display: block;
  font-size: 16px;
  font-weight: bold;
}

.stat-value.answered {
  color: #67c23a;
}

.stat-value.unanswered {
  color: #f56c6c;
}

.stat-value.marked {
  color: #e6a23c;
}

.nav-grid {
  display: grid;
  grid-template-columns: repeat(5, 1fr);
  gap: 8px;
  margin-bottom: 20px;
  flex: 1;
  overflow-y: auto;
}

.nav-item {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 30px;
  height: 30px;
  border-radius: 4px;
  cursor: pointer;
  font-weight: bold;
  transition: all 0.3s;
  border: 2px solid #ddd;
  background-color: white;
  position: relative;
  font-size: 12px;
}

.nav-number {
  z-index: 5;
  font-weight: normal;
  line-height: 1;
}

.nav-item.current {
  background-color: #409eff;
  color: white;
  border-color: #409eff;
}

.nav-item.answered {
  background-color: #67c23a;
  color: white;
  border-color: #67c23a;
}

.nav-item.unanswered {
  background-color: #f56c6c;
  color: white;
  border-color: #f56c6c;
}


.nav-mark {
  position: absolute;
  bottom: -2px;
  left: -2px;
  font-size: 10px;
  z-index: 10;
  background: white;
  border-radius: 50%;
  width: 12px;
  height: 12px;
  display: flex;
  align-items: center;
  justify-content: center;
  line-height: 1;
}

.nav-legend {
  font-size: 12px;
  border-top: 2px solid #f0f0f0;
  padding-top: 15px;
  margin-top: auto;
}

.legend-item {
  display: flex;
  align-items: center;
  gap: 5px;
  margin-bottom: 5px;
}

.legend-box {
  width: 12px;
  height: 12px;
  border-radius: 2px;
  border: 1px solid #ddd;
}

.legend-box.current {
  background-color: #409eff;
  border-color: #409eff;
}

.legend-box.answered {
  background-color: #67c23a;
  border-color: #67c23a;
}

.legend-box.unanswered {
  background-color: #f56c6c;
  border-color: #f56c6c;
}


.legend-emoji {
  font-size: 14px;
  width: 12px;
  height: 12px;
  display: inline-block;
  text-align: center;
}

/* 题目内容区域样式 */
.question-content {
  background: rgba(255, 255, 255, 0.95);
  border-radius: 12px;
  padding: 24px;
  box-shadow: 0 8px 32px rgba(0, 0, 0, 0.1);
  backdrop-filter: blur(10px);
  height: 100%;
  display: flex;
  flex-direction: column;
}

/* 标记按钮学习通风格 */
.mark-button {
  display: flex;
  align-items: center;
  gap: 4px;
  transition: all 0.3s ease;
}

.mark-button.marked {
  background-color: #ff4d4f;
  border-color: #ff4d4f;
  color: white;
  font-weight: bold;
}

.mark-button.marked:hover {
  background-color: #ff7875;
  border-color: #ff7875;
  transform: scale(1.05);
}

.mark-icon {
  font-size: 16px;
  line-height: 1;
  display: inline-block;
  vertical-align: middle;
}

/* 为已标记的题目添加视觉强调 */
.mark-button.marked .mark-icon {
  animation: markPulse 0.3s ease;
}

.mark-text {
  font-size: 12px;
}

/* 收藏按钮样式 */
.favorite-button {
  display: flex;
  align-items: center;
  gap: 4px;
  transition: all 0.3s ease;
}

.favorite-button:hover {
  transform: scale(1.05);
}

.favorite-icon {
  font-size: 16px;
  line-height: 1;
  display: inline-block;
  vertical-align: middle;
}

.favorite-text {
  font-size: 12px;
}

/* 按钮容器样式 - 设置按钮间距 */
.question-actions {
  display: flex;
  gap: 12px;
  align-items: center;
}

.question-wrapper {
  height: 100%;
  display: flex;
  flex-direction: column;
}

.question-header {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  margin-bottom: 24px;
  padding-bottom: 16px;
  border-bottom: 2px solid #f0f0f0;
}

.question-title-wrapper {
  display: flex;
  align-items: center;
  gap: 12px;
}

.question-title-wrapper h3 {
  margin: 0;
  font-size: 18px;
  color: #333;
  font-weight: 600;
}

.question-type-tag {
  font-weight: 500;
}

.question-header h3 {
  margin: 0;
  color: #333;
  font-size: 18px;
}

.question-type {
  color: #409eff;
  font-weight: bold;
  margin-right: 10px;
}

.question-index {
  margin-right: 10px;
}

.question-score {
  color: #e6a23c;
  font-weight: bold;
}

.question-body {
  flex: 1;
  margin-bottom: 20px;
}

.question-title {
  font-size: 16px;
  line-height: 1.6;
  margin-bottom: 20px;
  padding: 15px;
  background-color: #f9f9f9;
  border-radius: 4px;
  border-left: 4px solid #409eff;
}

.question-options {
  margin: 20px 0;
  flex: 1;
  text-align: left !important;
}

.options-container {
  display: flex;
  flex-direction: column;
  gap: 12px;
  width: 100%;
  text-align: left !important;
  align-items: flex-start !important;
}

.option-wrapper {
  background: #f8f9fa;
  border: 2px solid #e9ecef;
  border-radius: 8px;
  padding: 16px;
  transition: all 0.2s ease;
  text-align: left;
}

.option-wrapper:hover {
  border-color: #409eff;
  background: #ecf5ff;
}

.judge-options {
  flex-direction: column;
  gap: 12px;
}

.judge-options-vertical {
  flex-direction: column;
  gap: 12px;
}

.judge-vertical {
  width: 100%;
  text-align: left;
}

.judge-option-vertical {
  width: 100%;
  justify-content: flex-start;
  text-align: left;
}

/* 保留原有的水平布局样式以备将来使用 */
.judge-options-horizontal {
  flex-direction: row;
  gap: 20px;
}

.judge-options-horizontal .option-wrapper {
  flex: 1;
  text-align: center;
}

.judge-option-horizontal {
  width: 100%;
  justify-content: center;
}

.judge-label.correct {
  color: #67c23a;
  font-weight: bold;
  font-size: 18px;
}

.judge-label.wrong {
  color: #f56c6c;
  font-weight: bold;
  font-size: 18px;
}

.option-item {
  padding: 0;
  border: none;
  border-radius: 0;
  transition: all 0.3s;
  cursor: pointer;
  width: 100%;
  text-align: left;
  justify-content: flex-start;
  align-items: flex-start;
}

.option-item:hover {
  background-color: transparent;
}

.option-label {
  font-weight: bold;
  margin-right: 8px;
  color: #333;
  flex-shrink: 0;
  min-width: 20px;
}

.option-text {
  line-height: 1.5;
  text-align: left;
  flex: 1;
}

/* Element Plus Radio 和 Checkbox 左对齐 */
.option-item :deep(.el-radio),
.option-item :deep(.el-checkbox) {
  width: 100%;
  margin-right: 0;
  display: flex !important;
  align-items: flex-start !important;
}

.option-item :deep(.el-radio__input),
.option-item :deep(.el-checkbox__input) {
  margin-right: 8px;
  margin-top: 2px;
  flex-shrink: 0;
}

.option-item :deep(.el-radio__label),
.option-item :deep(.el-checkbox__label) {
  width: 100%;
  padding-left: 0;
  text-align: left;
  display: block !important;
  line-height: 1.5;
}

/* 额外的强制左对齐样式 */
.question-options :deep(.el-radio-group),
.question-options :deep(.el-checkbox-group) {
  width: 100%;
  text-align: left !important;
  display: flex !important;
  flex-direction: column !important;
  align-items: flex-start !important;
}

.question-options :deep(.el-radio),
.question-options :deep(.el-checkbox) {
  text-align: left !important;
  width: 100% !important;
  margin-right: 0 !important;
  justify-content: flex-start !important;
}

.question-footer {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding-top: 24px;
  border-top: 2px solid #f0f0f0;
  margin-top: auto;
}

.footer-left {
  flex: 1;
}

.progress-info {
  display: flex;
  align-items: center;
  gap: 12px;
}

.progress-text {
  font-size: 14px;
  color: #666;
  white-space: nowrap;
}

.progress-bar {
  width: 120px;
}

.progress-count {
  font-size: 14px;
  font-weight: 600;
  color: #333;
  white-space: nowrap;
}

.footer-right {
  display: flex;
  align-items: center;
  gap: 16px;
}

.nav-btn {
  min-width: 100px;
}

.submit-btn {
  min-width: 100px;
  font-weight: 600;
}

.prev-next-buttons {
  display: flex;
  gap: 10px;
}

.submit-confirm {
  text-align: center;
}

.warning-icon {
  font-size: 48px;
  color: #e6a23c;
  margin-bottom: 15px;
}

.submit-stats {
  background-color: #f9f9f9;
  padding: 15px;
  border-radius: 4px;
  margin-top: 15px;
  text-align: left;
}

.submit-stats p {
  margin: 5px 0;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .online-exam-container {
    padding: 10px;
  }

  .exam-controls {
    flex-direction: column;
    gap: 10px;
    align-items: stretch;
  }

  .exam-timer {
    text-align: center;
  }

  .exam-info h2 {
    font-size: 18px;
  }

  .exam-meta {
    flex-wrap: wrap;
    gap: 10px;
    font-size: 12px;
  }

  .exam-content {
    grid-template-columns: 1fr;
    gap: 15px;
  }

  .question-nav {
    order: 2;
    margin-bottom: 10px;
  }

  .question-content {
    order: 1;
  }

  .nav-grid {
    grid-template-columns: repeat(8, 1fr);
    gap: 6px;
  }

  .nav-item {
    width: 28px;
    height: 28px;
    font-size: 12px;
  }

  .question-header {
    flex-direction: column;
    align-items: stretch;
    gap: 10px;
  }

  .question-footer {
    flex-direction: column;
    gap: 15px;
  }

  .timer-progress {
    width: 100%;
  }

  .timer-progress :deep(.el-progress-bar) {
    height: 8px;
  }

  .timer-progress :deep(.el-progress__text) {
    font-size: 11px;
  }

  .exit-btn {
    width: 100%;
  }

  .mark-button {
    width: 100%;
    justify-content: center;
  }

  /* 移动端强制左对齐 */
  .question-options :deep(.el-radio-group),
  .question-options :deep(.el-checkbox-group) {
    align-items: flex-start !important;
  }

  .question-options :deep(.el-radio),
  .question-options :deep(.el-checkbox) {
    justify-content: flex-start !important;
  }

  .nav-item {
    width: 28px;
    height: 28px;
    font-size: 11px;
  }

  .nav-mark {
    bottom: -2px;
    left: -2px;
    font-size: 9px;
    width: 10px;
    height: 10px;
  }
}
</style>