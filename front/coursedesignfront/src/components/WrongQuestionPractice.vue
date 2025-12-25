<template>
  <div class="wrong-question-practice">
    <!-- 练习头部信息 -->
    <el-card class="practice-header">
      <div class="header-content">
        <div class="left">
          <h3>错题练习</h3>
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
          <el-tag :type="getQuestionTypeTagType(currentQuestion.question?.type)" class="question-type-tag">
            {{ getQuestionTypeText(currentQuestion.question?.type) }}
          </el-tag>
          <el-tag :type="getSubjectTagType(getQuestionSubject(currentQuestion.question))" class="subject-tag">
            {{ getQuestionSubject(currentQuestion.question) }}
          </el-tag>
          <el-tag :type="getDifficultyTagType(currentQuestion.question?.difficulty)" class="difficulty-tag">
            {{ getDifficultyText(currentQuestion.question?.difficulty) }}
          </el-tag>
          <span class="wrong-count">
            错误次数：{{ currentQuestion.wrongCount || 0 }}
          </span>
        </div>
      </div>

      <div class="question-content">
        <h4 class="question-title">{{ getQuestionTitle(currentQuestion.question) }}</h4>

        <!-- 单选题和判断题 -->
        <div v-if="isSingleChoiceQuestion" class="options-container">
          <el-radio-group v-model="userAnswer" @change="handleAnswerChange">
            <div class="options-grid">
              <div
                v-for="(option, index) in parseOptions(currentQuestion.question?.options)"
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
                v-for="(option, index) in parseOptions(currentQuestion.question?.options)"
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
          <strong>正确答案：{{ currentQuestion.question?.answer }}</strong>
        </div>

        <!-- 题目解析显示 - 始终显示 -->
        <div class="analysis" :class="{ 'has-content': hasAnalysisContent, 'no-content': !hasAnalysisContent }">
          <strong>解析：</strong>
          <div v-if="hasAnalysisContent" class="analysis-content" v-html="formatAnalysisContent(getQuestionAnalysis(currentQuestion.question))"></div>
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
          <el-button @click="removeFromWrongBook" type="success">
            已掌握，移出错题本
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
          <el-button type="primary" @click="reviewWrongQuestions" v-if="wrongCount > 0">
            再次练习错题
          </el-button>
          <el-button @click="backToWrongBook">
            返回错题本
          </el-button>
        </div>
      </div>
    </el-card>

    <!-- 空状态 -->
    <el-empty v-if="!currentQuestion && !practiceComplete" description="没有找到错题">
      <el-button type="primary" @click="backToWrongBook">返回错题本</el-button>
    </el-empty>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import request from '../api/request.js'
import { ElMessage, ElMessageBox } from 'element-plus'
import { InfoFilled, StarFilled, Star } from '@element-plus/icons-vue'

const router = useRouter()

// 响应式数据
const wrongQuestions = ref([])
const currentIndex = ref(0)
const userAnswer = ref('')
const userAnswers = ref([])
const showResult = ref(false)
const isCorrect = ref(false)
const practiceComplete = ref(false)
const correctCount = ref(0)
const wrongCount = ref(0)
const hasShownStartMessage = ref(false) // 防止重复显示开始练习消息
const answeredQuestions = ref(0) // 已回答的题目数量
const answeredQuestionsInSession = ref([]) // 本次练习中已答错的题目ID列表
const isFavorited = ref(false) // 当前题目是否已收藏
const favoriteQuestionId = ref(null) // 收藏记录ID（用于取消收藏）

// 计算属性
const currentQuestion = computed(() => {
  return wrongQuestions.value[currentIndex.value]
})

const totalQuestions = computed(() => {
  return wrongQuestions.value.length
})

const progressPercentage = computed(() => {
  return totalQuestions.value > 0 ? Math.round((answeredQuestions.value / totalQuestions.value) * 100) : 0
})

const isSingleChoiceQuestion = computed(() => {
  return currentQuestion.value?.question?.type === 1 || currentQuestion.value?.question?.type === 3
})

const isMultipleChoiceQuestion = computed(() => {
  return currentQuestion.value?.question?.type === 2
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

const accuracyPercentage = computed(() => {
  const total = correctCount.value + wrongCount.value
  return total > 0 ? Math.round((correctCount.value / total) * 100) : 0
})

const resultDescription = computed(() => {
  if (isCorrect.value) {
    return '恭喜你答对了！这道题已经掌握了。'
  } else {
    // 显示实际的错误次数，答错时会在updateWrongCount中更新到后端
    const currentWrongCount = currentQuestion.value?.wrongCount || 0
    return `这道题你已经答错了${currentWrongCount}次，需要加强练习。`
  }
})

// 检查是否有解析内容
const hasAnalysisContent = computed(() => {
  if (!currentQuestion.value?.question) return false

  // 只检查 questionInfo.analysis 字段
  if (currentQuestion.value.question.questionInfo && currentQuestion.value.question.questionInfo.analysis) {
    const content = currentQuestion.value.question.questionInfo.analysis.toString().trim()
    if (content && content !== '') {
      return true
    }
  }

  return false
})

// 生命周期
onMounted(() => {
  loadWrongQuestions()
})

// 方法
const loadWrongQuestions = async () => {
  try {
    // 首先检查是否有本地存储的练习题目（针对单个题目的练习）
    const practiceQuestions = localStorage.getItem('practiceQuestions')

    if (practiceQuestions) {
      // 清除本地存储，避免下次访问时重复加载
      localStorage.removeItem('practiceQuestions')

      try {
        const questions = JSON.parse(practiceQuestions)
        wrongQuestions.value = questions.filter(q => q.question)
        answeredQuestions.value = 0 // 重置已回答题目计数

        if (wrongQuestions.value.length > 0) {
          return
        }
      } catch (parseError) {
        console.error('解析练习题目失败:', parseError)
        localStorage.removeItem('practiceQuestions')
      }
    }

    // 如果没有本地题目，则加载所有错题
    const userId = localStorage.getItem('userId')
    if (!userId) {
      ElMessage.error('请先登录')
      router.push('/login')
      return
    }

    const response = await request.get('/wrongQuestion/getWrongQuestionsByUserId', {
      params: {
        userId: parseInt(userId),
        pageNum: 1,
        pageSize: 1000 // 获取所有错题进行练习
      }
    })

    if (response.data && response.data.data && response.data.data.list) {
      wrongQuestions.value = response.data.data.list.filter(q =>
        q.question && q.status !== 2 // 过滤掉已掌握的题目
      )
      answeredQuestions.value = 0 // 重置已回答题目计数

      if (wrongQuestions.value.length === 0) {
        ElMessage.info('没有需要练习的错题')
        router.push('/user/wrongQuestion')
      } else if (!hasShownStartMessage.value) {
        // 只有在初次从服务器加载错题时才显示消息
        ElMessage.success(`开始练习 ${wrongQuestions.value.length} 道错题`)
        hasShownStartMessage.value = true
        // 检查第一道题的收藏状态
        checkFavorited()
      }
    }
  } catch (error) {
    console.error('加载错题失败:', error)
    ElMessage.error('加载错题失败')
  }
}

const handleAnswerChange = () => {
  // 清除之前的结果
  showResult.value = false
}

const submitAnswer = async () => {
  if (!currentQuestion.value) return

  const correctAnswer = currentQuestion.value.question.answer
  let userAnswerStr = ''

  console.log('=== 开始提交答案 ===')
  console.log('题目信息:', {
    题目ID: currentQuestion.value.question.id,
    题目类型: currentQuestion.value.question.type,
    正确答案: correctAnswer,
    选项字符串: currentQuestion.value.question.options
  })

  if (isSingleChoiceQuestion.value) {
    userAnswerStr = userAnswer.value
    console.log('单选题用户选择:', userAnswerStr)
  } else if (isMultipleChoiceQuestion.value) {
    // 确保多选题答案格式正确
    userAnswerStr = [...userAnswers.value].sort().join(',')
    console.log('多选题答案检查:', {
      正确答案: correctAnswer,
      用户答案: userAnswerStr,
      用户原始答案数组: userAnswers.value,
      排序后的用户数组: [...userAnswers.value].sort()
    })
  }

  isCorrect.value = compareAnswers(correctAnswer, userAnswerStr, currentQuestion.value.question.type)

  // 增加已回答题目计数
  if (!currentQuestion.value.hasBeenAnswered) {
    answeredQuestions.value++
    currentQuestion.value.hasBeenAnswered = true
  }

  console.log('答案比较结果:', {
    正确: correctAnswer,
    用户: userAnswerStr,
    题目类型: currentQuestion.value.question.type,
    是否正确: isCorrect.value,
    已回答题目数: answeredQuestions.value
  })

  // 调试当前题目数据
  console.log('=== 当前题目数据调试 ===')
  console.log('currentQuestion.value:', currentQuestion.value)
  console.log('currentQuestion.value.userId:', currentQuestion.value.userId)
  console.log('currentQuestion.value.questionId:', currentQuestion.value.questionId)
  console.log('=== 题目数据调试结束 ===')

  // 调试解析内容
  const analysisContent = getQuestionAnalysis(currentQuestion.value.question)
  console.log('=== 解析内容调试 ===')
  console.log('showResult:', showResult.value)
  console.log('hasAnalysisContent:', hasAnalysisContent.value)
  console.log('原始explanation字段:', currentQuestion.value.question.explanation)
  console.log('解析内容:', analysisContent)
  console.log('解析内容长度:', analysisContent ? analysisContent.length : 0)
  console.log('=== 解析调试结束 ===')

  if (isCorrect.value) {
    correctCount.value++
    // 更新改正次数
    await updateCorrectedCount(currentQuestion.value.id)
  } else {
    wrongCount.value++
    // 先在本地更新错误次数，确保显示正确
    if (!answeredQuestionsInSession.value.includes(currentQuestion.value.id)) {
      answeredQuestionsInSession.value.push(currentQuestion.value.id)
    }
    // 立即更新本地显示的错误次数
    currentQuestion.value.wrongCount = (currentQuestion.value.wrongCount || 0) + 1
    // 异步更新到后端
    await updateWrongCount(currentQuestion.value.id)
  }

  // 最后显示结果，确保错误次数已经更新
  showResult.value = true
}

const compareAnswers = (correct, user, questionType) => {
  console.log('开始比较答案:', {
    正确答案原始: correct,
    用户答案原始: user,
    题目类型: questionType
  })

  if (questionType === 2) { // 多选题
    // 处理正确答案 - 支持两种格式: "ABCD" 和 "A,B,C,D"
    let correctOptions = []
    if (correct.includes(',')) {
      // 格式: "A,B,C,D" - 用逗号分隔
      correctOptions = correct.split(',').map(opt => opt.trim()).filter(opt => opt.length > 0)
    } else {
      // 格式: "ABCD" - 无分隔符，需要拆分单个字符
      correctOptions = correct.split('').filter(opt => opt.trim().length > 0)
    }

    // 处理用户答案 - 用户答案通常是 "A,B,C,D" 格式
    let userOptions = []
    if (user.includes(',')) {
      // 格式: "A,B,C,D"
      userOptions = user.split(',').map(opt => opt.trim()).filter(opt => opt.length > 0)
    } else if (user.length === 1) {
      // 单个字符: "A"
      userOptions = [user]
    } else {
      // 无分隔符: "ABCD" - 拆分单个字符
      userOptions = user.split('').filter(opt => opt.trim().length > 0)
    }

    console.log('多选题详细比较:', {
      正确答案处理前: correct,
      正确选项处理后: correctOptions,
      用户答案处理前: user,
      用户选项处理后: userOptions,
      正确选项排序: correctOptions.sort(),
      用户选项排序: userOptions.sort()
    })

    // 排序后比较
    const sortedCorrect = correctOptions.sort()
    const sortedUser = userOptions.sort()

    const isCorrect = sortedCorrect.length === sortedUser.length &&
                     sortedCorrect.every((opt, index) => opt === sortedUser[index])

    console.log('多选题比较结果:', {
      排序后正确: sortedCorrect,
      排序后用户: sortedUser,
      最终结果: isCorrect
    })
    return isCorrect
  } else { // 单选题和判断题
    const isCorrect = correct.trim() === user.trim()
    console.log('单选题/判断题比较结果:', {
      正确答案trimmed: correct.trim(),
      用户答案trimmed: user.trim(),
      比较结果: isCorrect
    })
    return isCorrect
  }
}

const nextQuestion = () => {
  if (isLastQuestion.value) {
    practiceComplete.value = true
  } else {
    currentIndex.value++
    resetQuestion()
  }
}

const resetQuestion = () => {
  userAnswer.value = ''
  userAnswers.value = []
  showResult.value = false
  isCorrect.value = false
  // 重置收藏状态并检查新题目的收藏状态
  isFavorited.value = false
  favoriteQuestionId.value = null
  checkFavorited()
}

const removeFromWrongBook = async () => {
  try {
    await ElMessageBox.confirm('确定要将这道题移出错题本吗？', '确认操作', {
      type: 'warning'
    })

    await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/wrongQuestion/markAsMastered',
      params: {
        id: currentQuestion.value.id
      }
    }).then(res => {
      if (res.data.code === 0) {
        ElMessage.success('已标记为掌握并移出错题本')
        nextQuestion()
      } else {
        ElMessage.error('标记失败: ' + res.data.msg)
      }
    }).catch(err => {
      ElMessage.error('标记失败')
    })
  } catch (error) {
    if (error !== 'cancel') {
      console.error('移除失败:', error)
      ElMessage.error('移除失败')
    }
  }
}

const updateCorrectedCount = async (wrongQuestionId) => {
  try {
    // 根据错题记录ID找到对应的错题记录
    const wrongQuestion = wrongQuestions.value.find(wq => wq.id === wrongQuestionId)

    if (!wrongQuestion) {
      console.error('未找到对应的错题记录')
      return
    }

    console.log('更新改正次数 - 数据检查:', {
      wrongQuestionId: wrongQuestionId,
      wrongQuestionData: {
        id: wrongQuestion.id,
        userId: wrongQuestion.userId,
        questionId: wrongQuestion.questionId,
        correctedCount: wrongQuestion.correctedCount
      }
    })

    if (!wrongQuestion.userId || !wrongQuestion.questionId) {
      console.error('userId或questionId为空，无法更新改正次数')
      return
    }

    await request({
      method: 'post',
      url: 'http://127.0.0.1:8080/wrongQuestion/incrementCorrectedCount',
      params: {
        userId: wrongQuestion.userId,
        questionId: wrongQuestion.questionId
      }
    }).then(res => {
      if (res.data.code === 0) {
        // 更新本地数据
        wrongQuestion.correctedCount = (wrongQuestion.correctedCount || 0) + 1
        wrongQuestion.updateTime = new Date().toISOString()
        console.log('更新改正次数成功')
      } else {
        console.error('更新改正次数失败:', res.data.msg)
      }
    }).catch(err => {
      console.error('更新改正次数请求失败:', err)
    })
  } catch (error) {
    console.error('更新改正次数失败:', error)
  }
}

const updateWrongCount = async (wrongQuestionId) => {
  try {
    // 根据错题记录ID找到对应的错题记录
    const wrongQuestion = wrongQuestions.value.find(wq => wq.id === wrongQuestionId)

    if (!wrongQuestion) {
      console.error('未找到对应的错题记录')
      return
    }

    console.log('更新错误次数 - 数据检查:', {
      wrongQuestionId: wrongQuestionId,
      wrongQuestionData: {
        id: wrongQuestion.id,
        userId: wrongQuestion.userId,
        questionId: wrongQuestion.questionId,
        wrongCount: wrongQuestion.wrongCount
      }
    })

    if (!wrongQuestion.userId || !wrongQuestion.questionId) {
      console.error('userId或questionId为空，无法更新错误次数')
      return
    }

    await request({
      method: 'post',
      url: 'http://127.0.0.1:8080/wrongQuestion/incrementWrongCount',
      params: {
        userId: wrongQuestion.userId,
        questionId: wrongQuestion.questionId
      }
    }).then(res => {
      if (res.data.code === 0) {
        // 本地数据已经在submitAnswer中更新了，这里只需要更新时间戳
        wrongQuestion.lastWrongTime = new Date().toISOString()
        console.log('更新错误次数成功')
      } else {
        console.error('更新错误次数失败:', res.data.msg)
        // 如果后端更新失败，回滚本地数据
        wrongQuestion.wrongCount = (wrongQuestion.wrongCount || 0) - 1
      }
    }).catch(err => {
      console.error('更新错误次数请求失败:', err)
      // 如果请求失败，回滚本地数据
      wrongQuestion.wrongCount = (wrongQuestion.wrongCount || 0) - 1
    })
  } catch (error) {
    console.error('更新错误次数失败:', error)
  }
}

const reviewWrongQuestions = () => {
  // 重新开始练习本次答错的题目
  const userId = localStorage.getItem('userId')
  if (!userId) {
    ElMessage.error('请先登录')
    router.push('/login')
    return
  }

  // 重新加载所有需要练习的错题
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/wrongQuestion/getWrongQuestionsByUserId',
    params: {
      userId: parseInt(userId),
      pageNum: 1,
      pageSize: 1000
    }
  }).then(response => {
    if (response.data && response.data.data && response.data.data.list) {
      const questions = response.data.data.list.filter(q =>
        q.question && q.status !== 2 // 过滤掉已掌握的题目
      )

      if (questions.length === 0) {
        ElMessage.info('没有需要练习的错题')
        router.push('/user/wrongQuestion')
        return
      }

      // 重新设置练习数据
      wrongQuestions.value = questions
      currentIndex.value = 0
      practiceComplete.value = false
      correctCount.value = 0
      wrongCount.value = 0
      answeredQuestions.value = 0 // 重置已回答题目计数
      answeredQuestionsInSession.value = [] // 重置本次练习已答错题目列表
      resetQuestion()

      // 重置消息标记，允许显示新的开始消息
      hasShownStartMessage.value = false
      ElMessage.success(`重新开始练习 ${questions.length} 道错题`)
    }
  }).catch(error => {
    console.error('重新加载错题失败:', error)
    ElMessage.error('重新加载错题失败')
  })
}

const exitPractice = async () => {
  try {
    await ElMessageBox.confirm('确定要退出练习吗？当前进度将不会保存。', '确认退出', {
      type: 'warning'
    })
    backToWrongBook()
  } catch (error) {
    // 用户取消退出
  }
}

const backToWrongBook = () => {
  router.push('/user/wrongQuestion')
}

// 检查当前题目是否已收藏
const checkFavorited = async () => {
  if (!currentQuestion.value?.question?.id) return

  const userId = localStorage.getItem('userId')
  if (!userId) return

  try {
    const response = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/favoriteQuestion/checkFavorited',
      params: {
        userId: parseInt(userId),
        questionId: currentQuestion.value.question.id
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

// 切换收藏状态
const toggleFavorite = async () => {
  if (!currentQuestion.value?.question?.id) return

  const userId = localStorage.getItem('userId')
  if (!userId) {
    ElMessage.error('请先登录')
    return
  }

  try {
    if (isFavorited.value) {
      // 取消收藏
      const response = await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/cancelFavorite',
        params: {
          userId: parseInt(userId),
          questionId: currentQuestion.value.question.id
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
      // 添加收藏
      const response = await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/addFavoriteQuestion',
        params: {
          userId: parseInt(userId),
          questionId: currentQuestion.value.question.id,
          category: currentQuestion.value.question.subject || '',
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

// 工具函数
const getQuestionTitle = (question) => {
  if (!question) return ''
  // 兼容不同的字段名
  return question.title || question.content || ''
}

const getQuestionSubject = (question) => {
  if (!question) return ''
  // 兼容不同的字段名
  return question.subject || question.categoryName || ''
}

const parseOptions = (optionsStr) => {
  if (!optionsStr) {
    console.log('选项字符串为空')
    return []
  }

  try {
    console.log('解析选项原始字符串:', optionsStr)
    const options = optionsStr.split(',').map((option, index) => {
      const trimmedOption = option.trim()

      // 跳过空选项
      if (!trimmedOption || trimmedOption === '') {
        console.log('跳过空选项:', option)
        return null
      }

      const match = trimmedOption.match(/^([A-Z])\.(.*)$/)
      if (match) {
        const label = match[1]
        const text = match[2].trim()

        // 再次检查选项文本是否为空
        if (!text || text === '') {
          console.log('跳过文本为空的选项:', trimmedOption)
          return null
        }

        return {
          label: label,
          text: text
        }
      }

      // 如果不匹配标准格式，但不是空字符串，也生成选项
      const text = trimmedOption
      if (!text || text === '') {
        console.log('跳过文本为空的选项（无格式）:', trimmedOption)
        return null
      }

      return {
        label: String.fromCharCode(65 + index),
        text: text
      }
    }).filter(option => option !== null) // 过滤掉null值

    console.log('过滤后的有效选项:', options)
    return options
  } catch (error) {
    console.error('解析选项失败:', error)
    return []
  }
}

const getSubjectTagType = (subject) => {
  const typeMap = {
    '中药学': 'success',
    '方剂学': 'warning',
    '针灸学': 'danger',
    '中医基础理论': 'info',
    '中医诊断学': 'primary'
  }
  return typeMap[subject] || ''
}

const getDifficultyTagType = (difficulty) => {
  const typeMap = {
    1: 'success',
    2: 'warning',
    3: 'danger'
  }
  return typeMap[difficulty] || ''
}

const getDifficultyText = (difficulty) => {
  const textMap = {
    1: '简单',
    2: '中等',
    3: '困难'
  }
  return textMap[difficulty] || '未知'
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

// 获取题目解析内容
const getQuestionAnalysis = (question) => {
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

// 调试函数：输出题目解析相关字段
const debugQuestionData = (question) => {
  if (!question) {
    console.log('题目数据为空')
    return
  }

  console.log('=== 题目解析调试 ===')
  console.log('题目ID:', question.id)
  console.log('题目标题:', getQuestionTitle(question))

  // 重点检查 explanation 字段
  console.log('explanation 字段:', question.explanation)
  console.log('explanation 类型:', typeof question.explanation)
  console.log('explanation 长度:', question.explanation ? question.explanation.toString().length : 0)

  // 检查其他可能的解析字段
  const analysisFields = ['analysis', '解析', 'explain', 'solution', 'reasoning', 'answerExplain', 'answerExplanation']
  console.log('其他解析字段检查:')
  analysisFields.forEach(field => {
    if (question[field]) {
      console.log(`${field}:`, question[field])
    }
  })

  console.log('=== 调试结束 ===')
}

// 获取其他可能的解析字段（用于调试）
const getOtherAnalysisFields = (question) => {
  if (!question) return {}

  const fields = {}
  const analysisFields = [
    'analysis',
    'explain',
    'explanation',
    'answerExplain',
    'answerExplanation',
    'solution',
    'reasoning',
    '解析',
    '答案解析'
  ]

  analysisFields.forEach(field => {
    if (question[field]) {
      fields[field] = question[field]
    }
  })

  return fields
}

// 格式化解析内容
const formatAnalysisContent = (analysis) => {
  if (!analysis) return ''

  // 将换行符转换为HTML换行
  let formatted = analysis.toString()
    .replace(/\n/g, '<br>')
    .replace(/\r\n/g, '<br>')
    .replace(/\r/g, '<br>')

  // 处理缩进
  formatted = formatted.replace(/  /g, '&nbsp;&nbsp;')

  return formatted
}
</script>

<style scoped>
.wrong-question-practice {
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

.wrong-count {
  color: #f56c6c;
  font-weight: 600;
  font-size: 15px;
  background: rgba(245, 108, 108, 0.1);
  padding: 6px 12px;
  border-radius: 12px;
  border: 1px solid rgba(245, 108, 108, 0.2);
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

/* 添加选中时的背景动画 */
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

/* 无解析内容的提示区域 */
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

.debug-btn {
  margin-top: 8px;
  font-size: 11px;
  opacity: 0.7;
  color: #409eff;
}

.analysis-content :deep(p) {
  margin: 8px 0;
}

.analysis-content :deep(br) {
  line-height: 1.8;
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

@media (max-width: 768px) {
  .wrong-question-practice {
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