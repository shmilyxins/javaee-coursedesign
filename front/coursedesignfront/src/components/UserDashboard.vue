<template>
  <div class="user-dashboard-container" v-loading="loading">
    <h1 class="page-title">我的学习数据面板</h1>

    <!-- 个人信息卡片 -->
    <el-card class="profile-card">
      <div class="profile-content">
        <el-avatar :size="80" :src="userAvatar" class="user-avatar"></el-avatar>
        <div class="user-info">
          <h2 class="username">{{ username }}</h2>
          <p class="user-role">普通用户</p>
          <p class="welcome-text">欢迎回来，继续加油学习！</p>
        </div>
        <div class="profile-stats">
          <div class="stat-item">
            <div class="stat-label">注册天数</div>
            <div class="stat-value">{{ registeredDays }}</div>
          </div>
        </div>
      </div>
    </el-card>

    <!-- 数据概览卡片 -->
    <div class="dashboard-grid">
      <el-card class="data-card">
        <div class="card-header">
          <el-icon class="card-icon" color="#409eff"><Document /></el-icon>
          <h3>考试统计</h3>
        </div>
        <div class="card-content">
          <div class="data-value">{{ examCount }}</div>
          <div class="data-label">已完成考试</div>
        </div>
      </el-card>

      <el-card class="data-card">
        <div class="card-header">
          <el-icon class="card-icon" color="#67c23a"><Reading /></el-icon>
          <h3>练习统计</h3>
        </div>
        <div class="card-content">
          <div class="data-value">{{ practiceCount }}</div>
          <div class="data-label">练习次数</div>
        </div>
      </el-card>

      <el-card class="data-card">
        <div class="card-header">
          <el-icon class="card-icon" color="#909399"><Edit /></el-icon>
          <h3>做题统计</h3>
        </div>
        <div class="card-content">
          <div class="data-value">{{ questionsAnsweredCount }}</div>
          <div class="data-label">已做题目</div>
        </div>
      </el-card>

      <el-card class="data-card">
        <div class="card-header">
          <el-icon class="card-icon" color="#f56c6c"><Warning /></el-icon>
          <h3>错题统计</h3>
        </div>
        <div class="card-content">
          <div class="data-value">{{ wrongQuestionCount }}</div>
          <div class="data-label">错题数量</div>
        </div>
      </el-card>

      <el-card class="data-card">
        <div class="card-header">
          <el-icon class="card-icon" color="#e6a23c"><Star /></el-icon>
          <h3>收藏统计</h3>
        </div>
        <div class="card-content">
          <div class="data-value">{{ favoriteCount }}</div>
          <div class="data-label">收藏题目</div>
        </div>
      </el-card>
    </div>

    <!-- 图表区域 -->
    <div class="charts-container">
      <!-- 第一行：学习时长和每日活跃度 -->
      <el-row :gutter="20">
        <el-col :xs="24" :sm="24" :md="12">
          <el-card class="chart-card">
            <div ref="studyTimeChart" class="chart-wrapper"></div>
          </el-card>
        </el-col>
        <el-col :xs="24" :sm="24" :md="12">
          <el-card class="chart-card">
            <div ref="dailyActivityChart" class="chart-wrapper"></div>
          </el-card>
        </el-col>
      </el-row>

      <!-- 第二行：学科掌握度和题型正确率 -->
      <el-row :gutter="20" style="margin-top: 20px;">
        <el-col :xs="24" :sm="24" :md="12">
          <el-card class="chart-card">
            <div ref="subjectMasteryChart" class="chart-wrapper"></div>
          </el-card>
        </el-col>
        <el-col :xs="24" :sm="24" :md="12">
          <el-card class="chart-card">
            <div ref="questionTypeChart" class="chart-wrapper"></div>
          </el-card>
        </el-col>
      </el-row>

      <!-- 第三行：正式考试和模拟考试成绩统计 -->
      <el-row :gutter="20" style="margin-top: 20px;">
        <el-col :xs="24" :sm="24" :md="12">
          <el-card class="chart-card">
            <div ref="formalExamChart" class="chart-wrapper"></div>
          </el-card>
        </el-col>
        <el-col :xs="24" :sm="24" :md="12">
          <el-card class="chart-card">
            <div ref="practiceExamChart" class="chart-wrapper"></div>
          </el-card>
        </el-col>
      </el-row>
    </div>

    <!-- 学习建议 -->
    <el-card class="tips-card">
      <div class="tips-header">
        <el-icon class="tips-icon"><Promotion /></el-icon>
        <h3>学习建议</h3>
      </div>
      <div class="tips-content">
        <el-row :gutter="20">
          <el-col :xs="24" :sm="12" :md="6" v-for="(tip, index) in studyTips" :key="index">
            <div class="tip-item">
              <el-icon class="tip-icon" :color="tip.color"><component :is="tip.icon" /></el-icon>
              <div class="tip-text">{{ tip.text }}</div>
            </div>
          </el-col>
        </el-row>
      </div>
    </el-card>

    <!-- 最近考试记录 -->
    <el-card class="recent-exam-card">
      <div class="card-header-with-action">
        <h3>最近考试</h3>
        <el-button type="primary" link @click="viewAllScores">查看全部</el-button>
      </div>
      <el-table :data="recentExams" style="width: 100%" v-loading="loading">
        <el-table-column prop="examName" label="考试名称" width="180" />
        <el-table-column label="考试类型" width="120" align="center">
          <template #default="{ row }">
            <el-tag :type="row.examType === 1 ? 'primary' : 'success'" size="small">
              {{ row.examType === 1 ? '正式考试' : '模拟考试' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="得分" width="100" align="center">
          <template #default="{ row }">
            <span :class="getScoreClass(row.score, row.totalScore)">{{ row.score }}/{{ row.totalScore }}</span>
          </template>
        </el-table-column>
        <el-table-column label="正确率" width="120" align="center">
          <template #default="{ row }">
            <el-progress
              :percentage="getAccuracyPercentage(row.correctCount, row.questionCount)"
              :color="getProgressColor(getAccuracyPercentage(row.correctCount, row.questionCount))"
              :stroke-width="6"
            />
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="考试时间" width="180" align="center">
          <template #default="{ row }">
            {{ formatDateTime(row.createTime) }}
          </template>
        </el-table-column>
        <el-table-column label="操作" width="100" align="center">
          <template #default="{ row }">
            <el-button type="primary" link @click="viewExamDetail(row)">查看详情</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-empty v-if="!loading && recentExams.length === 0" description="暂无考试记录" />
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted, nextTick } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import {
  Document,
  Reading,
  Warning,
  Star,
  Edit,
  TrendCharts,
  Calendar,
  DataAnalysis,
  Trophy,
  Timer,
  Promotion
} from '@element-plus/icons-vue'
import * as echarts from 'echarts'
import request from '../api/request.js'

const router = useRouter()

// 加载状态
const loading = ref(false)

// 用户信息
const username = ref(localStorage.getItem('username') || '用户')
const userAvatar = ref('https://picsum.photos/200')
const registeredDays = ref(0)

// 统计数据
const examCount = ref(0)
const practiceCount = ref(0)
const questionsAnsweredCount = ref(0)  // 已做题目数量
const wrongQuestionCount = ref(0)
const favoriteCount = ref(0)

// 最近考试记录
const recentExams = ref([])

// 学习建议
const studyTips = ref([
  { icon: 'TrendCharts', text: '每天坚持练习，保持学习连续性', color: '#409eff' },
  { icon: 'Warning', text: '重点关注错题本中的题目', color: '#f56c6c' },
  { icon: 'Star', text: '利用收藏功能整理重要知识点', color: '#e6a23c' },
  { icon: 'Calendar', text: '制定学习计划，合理安排时间', color: '#67c23a' }
])

// 图表容器引用
const formalExamChart = ref(null)      // 正式考试成绩图表
const practiceExamChart = ref(null)    // 模拟考试成绩图表
const subjectMasteryChart = ref(null)
const studyTimeChart = ref(null)
const questionTypeChart = ref(null)
const dailyActivityChart = ref(null)    // 每日活跃热力图

// 从后端获取的数据
const scoreStatisticsData = ref(null)
const studyTimeData = ref(null)
const wrongQuestionData = ref(null)
const dailyActivityData = ref(null)     // 每日活跃数据
const questionTypeAccuracyData = ref(null)  // 题型正确率数据

onMounted(() => {
  loadDashboardData()
})

// 加载仪表板数据
async function loadDashboardData() {
  loading.value = true
  try {
    const userId = localStorage.getItem('userId')
    console.log('=== 开始加载用户数据面板 ===')
    console.log('用户ID:', userId)

    if (!userId) {
      ElMessage.error('请先登录')
      return
    }

    // 并行请求所有数据
    console.log('发送API请求...')

    const [statisticsRes, scoreRes, studyTimeRes, wrongRes, recentRes, userDetailRes, questionsAnsweredRes, dailyActivityRes, questionTypeAccuracyRes] = await Promise.all([
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/dashboard/getUserStatistics',
        params: { userId }
      }),
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/dashboard/getUserScoreStatistics',
        params: { userId }
      }),
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/dashboard/getUserStudyTime',
        params: { userId }
      }),
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/dashboard/getUserWrongQuestions',
        params: { userId }
      }),
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/dashboard/getUserRecentExams',
        params: { userId }
      }),
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/getUserDetail',
        params: { userId }
      }),
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/dashboard/getUserQuestionsAnswered',
        params: { userId }
      }),
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/dashboard/getUserDailyActivity',
        params: { userId }
      }),
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/dashboard/getUserQuestionTypeAccuracy',
        params: { userId }
      })
    ])

    console.log('统计API响应:', statisticsRes.data)
    console.log('成绩API响应:', scoreRes.data)
    console.log('学习时长API响应:', studyTimeRes.data)
    console.log('错题API响应:', wrongRes.data)
    console.log('最近考试API响应:', recentRes.data)
    console.log('用户详情API响应:', userDetailRes.data)
    console.log('做题统计API响应:', questionsAnsweredRes.data)
    console.log('每日活跃API响应:', dailyActivityRes.data)
    console.log('题型正确率API响应:', questionTypeAccuracyRes.data)

    // 更新统计数据
    if (statisticsRes.data?.code === 0) {
      const data = statisticsRes.data.data || {}
      console.log('统计数据:', data)
      examCount.value = data.examCount || 0
      practiceCount.value = data.practiceCount || 0
      wrongQuestionCount.value = data.wrongQuestionCount || 0
      favoriteCount.value = data.favoriteCount || 0
    } else {
      console.error('统计API返回错误:', statisticsRes.data?.msg)
    }

    // 保存成绩统计数据
    if (scoreRes.data?.code === 0) {
      scoreStatisticsData.value = scoreRes.data.data || {}
    } else {
      console.error('成绩API返回错误:', scoreRes.data?.msg)
    }

    // 保存学习时长数据
    if (studyTimeRes.data?.code === 0) {
      studyTimeData.value = studyTimeRes.data.data || {}
    } else {
      console.error('学习时长API返回错误:', studyTimeRes.data?.msg)
    }

    // 保存错题数据
    if (wrongRes.data?.code === 0) {
      wrongQuestionData.value = wrongRes.data.data || {}
    } else {
      console.error('错题API返回错误:', wrongRes.data?.msg)
    }

    // 更新最近考试记录
    if (recentRes.data?.code === 0) {
      recentExams.value = recentRes.data.data.exams || []
    } else {
      console.error('最近考试API返回错误:', recentRes.data?.msg)
    }

    // 处理用户详情（注册天数和头像）
    if (userDetailRes.data?.code === 0) {
      const userData = userDetailRes.data.data
      console.log('用户详情数据:', userData)

      // 计算注册天数
      if (userData.createTime) {
        const createTime = new Date(userData.createTime)
        const now = new Date()
        const diffTime = now.getTime() - createTime.getTime()
        const diffDays = Math.floor(diffTime / (1000 * 60 * 60 * 24))
        registeredDays.value = diffDays >= 0 ? diffDays : 0
      }

      // 获取用户头像
      if (userData.userInfo && userData.userInfo.avatar) {
        // 构建完整的头像URL：后端地址 + /upload/ + URL编码的文件名
        const avatarFileName = userData.userInfo.avatar
        // 如果avatar已经是完整URL，直接使用；否则构建URL
        if (avatarFileName.startsWith('http://') || avatarFileName.startsWith('https://')) {
          userAvatar.value = avatarFileName
        } else {
          // 对文件名进行URL编码，处理中文字符
          const encodedFileName = encodeURIComponent(avatarFileName)
          userAvatar.value = `http://127.0.0.1:8080/upload/${encodedFileName}`
        }
      }
    } else {
      console.error('用户详情API返回错误:', userDetailRes.data?.msg)
    }

    // 处理做题统计数据
    if (questionsAnsweredRes.data?.code === 0) {
      const data = questionsAnsweredRes.data.data || {}
      questionsAnsweredCount.value = data.totalQuestions || 0
      console.log('做题统计数据:', data)
    } else {
      console.error('做题统计API返回错误:', questionsAnsweredRes.data?.msg)
    }

    // 处理每日活跃数据
    if (dailyActivityRes.data?.code === 0) {
      dailyActivityData.value = dailyActivityRes.data.data || {}
      console.log('每日活跃数据:', dailyActivityData.value)
    } else {
      console.error('每日活跃API返回错误:', dailyActivityRes.data?.msg)
    }

    // 处理题型正确率数据
    if (questionTypeAccuracyRes.data?.code === 0) {
      questionTypeAccuracyData.value = questionTypeAccuracyRes.data.data || {}
      console.log('题型正确率数据:', questionTypeAccuracyData.value)
    } else {
      console.error('题型正确率API返回错误:', questionTypeAccuracyRes.data?.msg)
    }

    console.log('=== 数据加载完成 ===')
    console.log('最终统计:', {
      examCount: examCount.value,
      practiceCount: practiceCount.value,
      wrongQuestionCount: wrongQuestionCount.value,
      favoriteCount: favoriteCount.value
    })

    // 初始化图表
    nextTick(() => {
      initCharts()
    })
  } catch (err) {
    console.error('=== 加载数据失败 ===')
    console.error('错误详情:', err)
    ElMessage.error('加载数据失败: ' + (err.message || '未知错误'))
    // 失败时使用默认数据初始化图表
    nextTick(() => {
      initCharts()
    })
  } finally {
    loading.value = false
  }
}

// 初始化图表
function initCharts() {
  initFormalExamChart()
  initPracticeExamChart()
  initSubjectMasteryChart()
  initStudyTimeChart()
  initQuestionTypeChart()
  initDailyActivityChart()
}

// 正式考试成绩统计图
function initFormalExamChart() {
  if (!formalExamChart.value) return

  const chart = echarts.init(formalExamChart.value)

  // 检查后端数据是否存在且非空
  const hasValidScoreData = scoreStatisticsData.value &&
                            scoreStatisticsData.value.examNames &&
                            scoreStatisticsData.value.examNames.length > 0

  let examNames = []
  let scores = []

  if (hasValidScoreData) {
    // 筛选正式考试（examType === 1）的数据
    const allExamNames = scoreStatisticsData.value.examNames
    const allScores = scoreStatisticsData.value.scores || []
    const allExamTypes = scoreStatisticsData.value.examTypes || []

    for (let i = 0; i < allExamNames.length; i++) {
      if (allExamTypes[i] === 1) {
        examNames.push(allExamNames[i])
        scores.push(allScores[i] || 0)
      }
    }
  }

  // 如果没有数据，显示空状态
  if (examNames.length === 0) {
    chart.setOption({
      title: {
        text: '正式考试成绩',
        left: 'center'
      },
      xAxis: { type: 'category', data: [] },
      yAxis: { type: 'value' },
      series: [],
      graphic: {
        type: 'text',
        left: 'center',
        top: 'middle',
        style: {
          text: '暂无数据',
          fontSize: 16,
          fill: '#999'
        }
      }
    })
    return
  }

  const option = {
    title: {
      text: '正式考试成绩',
      left: 'center'
    },
    tooltip: {
      trigger: 'axis',
      axisPointer: {
        type: 'shadow'
      },
      formatter: (params) => {
        const param = params[0]
        return `${param.name}<br/>分数: ${param.value}分`
      }
    },
    xAxis: {
      type: 'category',
      data: examNames,
      axisLabel: {
        interval: 0,
        rotate: examNames.length > 4 ? 30 : 0
      }
    },
    yAxis: {
      type: 'value',
      name: '分数',
      max: 100
    },
    series: [
      {
        name: '正式考试',
        type: 'bar',
        data: scores,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: '#5470c6' },
            { offset: 1, color: '#3a6dc9' }
          ]),
          borderRadius: [4, 4, 0, 0]
        },
        label: {
          show: true,
          position: 'top',
          formatter: '{c}分',
          fontSize: 12
        }
      }
    ]
  }

  chart.setOption(option)
}

// 模拟考试成绩统计图
function initPracticeExamChart() {
  if (!practiceExamChart.value) return

  const chart = echarts.init(practiceExamChart.value)

  // 检查后端数据是否存在且非空
  const hasValidScoreData = scoreStatisticsData.value &&
                            scoreStatisticsData.value.examNames &&
                            scoreStatisticsData.value.examNames.length > 0

  let examNames = []
  let scores = []

  if (hasValidScoreData) {
    // 筛选模拟考试（examType === 2）的数据
    const allExamNames = scoreStatisticsData.value.examNames
    const allScores = scoreStatisticsData.value.scores || []
    const allExamTypes = scoreStatisticsData.value.examTypes || []

    for (let i = 0; i < allExamNames.length; i++) {
      if (allExamTypes[i] === 2) {
        examNames.push(allExamNames[i])
        scores.push(allScores[i] || 0)
      }
    }
  }

  // 如果没有数据，显示空状态
  if (examNames.length === 0) {
    chart.setOption({
      title: {
        text: '模拟考试成绩',
        left: 'center'
      },
      xAxis: { type: 'category', data: [] },
      yAxis: { type: 'value' },
      series: [],
      graphic: {
        type: 'text',
        left: 'center',
        top: 'middle',
        style: {
          text: '暂无数据',
          fontSize: 16,
          fill: '#999'
        }
      }
    })
    return
  }

  const option = {
    title: {
      text: '模拟考试成绩',
      left: 'center'
    },
    tooltip: {
      trigger: 'axis',
      axisPointer: {
        type: 'shadow'
      },
      formatter: (params) => {
        const param = params[0]
        return `${param.name}<br/>分数: ${param.value}分`
      }
    },
    xAxis: {
      type: 'category',
      data: examNames,
      axisLabel: {
        interval: 0,
        rotate: examNames.length > 4 ? 30 : 0
      }
    },
    yAxis: {
      type: 'value',
      name: '分数',
      max: 100
    },
    series: [
      {
        name: '模拟考试',
        type: 'bar',
        data: scores,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: '#91cc75' },
            { offset: 1, color: '#67c23a' }
          ]),
          borderRadius: [4, 4, 0, 0]
        },
        label: {
          show: true,
          position: 'top',
          formatter: '{c}分',
          fontSize: 12
        }
      }
    ]
  }

  chart.setOption(option)
}

// 学科掌握度（基于题目难度权重计算）
function initSubjectMasteryChart() {
  if (!subjectMasteryChart.value) return

  const chart = echarts.init(subjectMasteryChart.value)

  // 检查后端数据是否存在且非空
  const hasValidData = wrongQuestionData.value &&
                       wrongQuestionData.value.subjects &&
                       wrongQuestionData.value.subjects.length > 0

  let subjects = []
  let masteryLevels = []

  if (hasValidData) {
    subjects = wrongQuestionData.value.subjects
    // 使用后端计算的掌握度数据
    if (wrongQuestionData.value.masteryLevels) {
      masteryLevels = wrongQuestionData.value.masteryLevels
    } else {
      // 兼容旧数据：如果没有 masteryLevels，使用 counts 计算
      const wrongCounts = wrongQuestionData.value.counts || []
      masteryLevels = subjects.map((_, index) => {
        const wrongCount = wrongCounts[index] || 0
        return Math.max(0, Math.min(100, 100 - wrongCount))
      })
    }
  }

  // 如果没有数据，显示空状态
  if (subjects.length === 0) {
    chart.setOption({
      title: {
        text: '学科掌握度',
        left: 'center'
      },
      xAxis: { type: 'value' },
      yAxis: { type: 'category', data: [] },
      series: [],
      graphic: {
        type: 'text',
        left: 'center',
        top: 'middle',
        style: {
          text: '暂无数据',
          fontSize: 16,
          fill: '#999'
        }
      }
    })
    return
  }

  // 根据掌握度设置颜色
  const getMasteryColor = (mastery) => {
    if (mastery >= 90) return '#67c23a'  // 优秀 - 绿色
    if (mastery >= 75) return '#409eff'  // 良好 - 蓝色
    if (mastery >= 60) return '#e6a23c'  // 及格 - 橙色
    return '#f56c6c'  // 不及格 - 红色
  }

  const masteryData = masteryLevels.map((mastery, index) => ({
    value: mastery,
    itemStyle: { color: getMasteryColor(mastery) }
  }))

  const option = {
    title: {
      text: '学科掌握度',
      left: 'center'
    },
    tooltip: {
      trigger: 'axis',
      axisPointer: {
        type: 'shadow'
      },
      formatter: (params) => {
        const param = params[0]
        return `${param.name}<br/>掌握度: ${param.value}%<br/>评价: ${param.value >= 90 ? '优秀' : param.value >= 75 ? '良好' : param.value >= 60 ? '及格' : '需加强'}`
      }
    },
    grid: {
      left: '15%',
      right: '10%',
      bottom: '10%',
      top: '15%'
    },
    xAxis: {
      type: 'value',
      max: 100,
      name: '掌握度 (%)',
      nameLocation: 'middle',
      nameGap: 30
    },
    yAxis: {
      type: 'category',
      data: subjects,
      inverse: true  // 掌握度高的在上方
    },
    series: [{
      type: 'bar',
      data: masteryData,
      label: {
        show: true,
        position: 'right',
        formatter: '{c}%',
        fontSize: 14,
        fontWeight: 'bold'
      },
      itemStyle: {
        borderRadius: [0, 4, 4, 0]
      },
      barWidth: '60%'
    }]
  }

  chart.setOption(option)
}

// 学习时长统计
function initStudyTimeChart() {
  if (!studyTimeChart.value) return

  const chart = echarts.init(studyTimeChart.value)

  // 使用后端数据
  let dates = []
  let studyHours = []

  // 检查后端数据是否存在且非空
  const hasValidDates = studyTimeData.value &&
                        studyTimeData.value.dates &&
                        studyTimeData.value.dates.length > 0
  const hasValidHours = studyTimeData.value &&
                        studyTimeData.value.studyHours &&
                        studyTimeData.value.studyHours.length > 0

  if (hasValidDates && hasValidHours) {
    dates = studyTimeData.value.dates
    studyHours = studyTimeData.value.studyHours
  }

  // 如果没有数据，显示空状态
  if (dates.length === 0) {
    chart.setOption({
      title: {
        text: '本周学习时长',
        left: 'center'
      },
      xAxis: { type: 'category', data: [] },
      yAxis: { type: 'value' },
      series: [],
      graphic: {
        type: 'text',
        left: 'center',
        top: 'middle',
        style: {
          text: '暂无数据',
          fontSize: 16,
          fill: '#999'
        }
      }
    })
    return
  }

  // 计算Y轴最大值
  const maxHours = Math.max(...studyHours, 1)

  const option = {
    title: {
      text: '本周学习时长',
      left: 'center',
      textStyle: {
        fontSize: 18,
        color: '#333333',
        fontWeight: 'bold'
      }
    },
    tooltip: {
      trigger: 'axis',
      axisPointer: {
        type: 'cross'
      },
      textStyle: {
        fontSize: 13,
        color: '#333333'
      },
      formatter: (params) => {
        let result = `${params[0].name}<br/>`
        params.forEach(param => {
          if (param.seriesName === '学习时长') {
            result += `${param.marker}柱状图: ${param.value}小时<br/>`
          } else if (param.seriesName === '时长趋势') {
            result += `${param.marker}趋势线: ${param.value}小时`
          }
        })
        return result
      }
    },
    grid: {
      left: '10%',
      right: '5%',
      top: '18%',
      bottom: '10%',
      containLabel: true
    },
    xAxis: {
      type: 'category',
      data: dates,
      axisLabel: {
        fontSize: 12,
        color: '#555555'
      },
      axisLine: {
        lineStyle: {
          color: '#cccccc',
          width: 1
        }
      }
    },
    yAxis: {
      type: 'value',
      name: '小时',
      nameTextStyle: {
        fontSize: 12,
        color: '#333333',
        fontWeight: 'bold'
      },
      max: Math.ceil(maxHours * 10) / 10 + 0.5,
      splitLine: {
        lineStyle: {
          color: '#e0e0e0',
          type: 'dashed'
        }
      },
      axisLine: {
        lineStyle: {
          color: '#cccccc',
          width: 1
        }
      },
      axisLabel: {
        fontSize: 11,
        color: '#555555'
      }
    },
    series: [
      {
        name: '学习时长',
        type: 'bar',
        data: studyHours,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: '#83bff6' },
            { offset: 1, color: '#188df0' }
          ]),
          borderRadius: [4, 4, 0, 0]
        },
        barWidth: '50%',
        emphasis: {
          itemStyle: {
            color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
              { offset: 0, color: '#91cc75' },
              { offset: 1, color: '#67c23a' }
            ])
          }
        }
      },
      {
        name: '时长趋势',
        type: 'line',
        data: studyHours,
        smooth: true,
        symbol: 'circle',
        symbolSize: 6,
        lineStyle: {
          color: '#ff6b6b',
          width: 2
        },
        itemStyle: {
          color: '#ff6b6b',
          borderColor: '#fff',
          borderWidth: 2
        },
        emphasis: {
          focus: 'series'
        }
      }
    ]
  }

  chart.setOption(option)
}

// 题型正确率
function initQuestionTypeChart() {
  if (!questionTypeChart.value) return

  const chart = echarts.init(questionTypeChart.value)

  // 检查后端数据是否存在且非空
  const hasValidData = questionTypeAccuracyData.value &&
                       questionTypeAccuracyData.value.questionTypes &&
                       questionTypeAccuracyData.value.questionTypes.length > 0

  let questionTypes = []
  let accuracyRates = []

  if (hasValidData) {
    questionTypes = questionTypeAccuracyData.value.questionTypes
    accuracyRates = questionTypeAccuracyData.value.accuracyRates
  }

  // 如果没有数据，显示空状态
  if (!hasValidData || questionTypes.length === 0) {
    chart.setOption({
      title: {
        text: '题型正确率',
        left: 'center'
      },
      xAxis: { type: 'category', data: [] },
      yAxis: { type: 'value' },
      series: [],
      graphic: {
        type: 'text',
        left: 'center',
        top: 'middle',
        style: {
          text: '暂无数据',
          fontSize: 16,
          fill: '#999'
        }
      }
    })
    return
  }

  chart.setOption({
    title: {
      text: '题型正确率',
      left: 'center'
    },
    tooltip: {
      trigger: 'axis',
      axisPointer: {
        type: 'shadow'
      },
      formatter: '{b}: {c}%'
    },
    xAxis: {
      type: 'category',
      data: questionTypes,
      axisLabel: {
        interval: 0,
        rotate: 0,
        fontSize: 12
      }
    },
    yAxis: {
      type: 'value',
      max: 100,
      axisLabel: {
        formatter: '{value}%'
      }
    },
    series: [
      {
        name: '正确率',
        type: 'bar',
        data: accuracyRates,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: '#83bff6' },
            { offset: 0.5, color: '#188df0' },
            { offset: 1, color: '#188df0' }
          ]),
          borderRadius: [4, 4, 0, 0]
        },
        barWidth: '40%',
        label: {
          show: true,
          position: 'top',
          formatter: '{c}%',
          fontSize: 12
        }
      }
    ]
  })
}

// 每日活跃度柱状图（用长度体现活跃度）
function initDailyActivityChart() {
  if (!dailyActivityChart.value) return

  const chart = echarts.init(dailyActivityChart.value)

  // 检查后端数据
  let dates = []
  let questionCounts = []

  const hasValidData = dailyActivityData.value &&
                       dailyActivityData.value.dates &&
                       dailyActivityData.value.dates.length > 0 &&
                       dailyActivityData.value.questionCounts

  if (hasValidData) {
    // 使用后端数据：只取最近30天
    const allDates = dailyActivityData.value.dates || []
    const allCounts = dailyActivityData.value.questionCounts || []

    // 取最近30天
    const startIndex = Math.max(0, allDates.length - 30)
    dates = []
    questionCounts = []

    for (let i = startIndex; i < allDates.length; i++) {
      const date = new Date(allDates[i])
      const dateStr = `${date.getMonth() + 1}/${date.getDate()}`
      dates.push(dateStr)
      questionCounts.push(allCounts[i] || 0)
    }
  }

  // 如果没有数据，显示空状态
  if (dates.length === 0) {
    chart.setOption({
      title: {
        text: '每日学习活跃度',
        left: 'center'
      },
      xAxis: { type: 'category', data: [] },
      yAxis: { type: 'value' },
      series: [],
      graphic: {
        type: 'text',
        left: 'center',
        top: 'middle',
        style: {
          text: '暂无数据',
          fontSize: 16,
          fill: '#999'
        }
      }
    })
    return
  }

  // 计算Y轴最大值
  const maxCount = Math.max(...questionCounts, 10)

  const option = {
    title: {
      text: '每日学习活跃度',
      left: 'center',
      textStyle: {
        fontSize: 18,
        color: '#333333',
        fontWeight: 'bold'
      }
    },
    tooltip: {
      trigger: 'axis',
      axisPointer: {
        type: 'cross'
      },
      textStyle: {
        fontSize: 13,
        color: '#333333'
      },
      formatter: (params) => {
        let result = `${params[0].name}<br/>`
        params.forEach(param => {
          if (param.seriesName === '做题数量') {
            result += `${param.marker}柱状图: ${param.value}题<br/>`
          } else if (param.seriesName === '活跃趋势') {
            result += `${param.marker}趋势线: ${param.value}题`
          }
        })
        return result
      }
    },
    grid: {
      left: '10%',
      right: '5%',
      top: '18%',
      bottom: '15%',
      containLabel: true
    },
    xAxis: {
      type: 'category',
      data: dates,
      axisLabel: {
        interval: 2, // 每隔2个显示一个标签，避免拥挤
        rotate: 0,
        fontSize: 11,
        color: '#555555'
      },
      axisLine: {
        lineStyle: {
          color: '#cccccc',
          width: 1
        }
      },
      nameTextStyle: {
        fontSize: 12,
        color: '#333333'
      }
    },
    yAxis: {
      type: 'value',
      name: '做题数量',
      nameTextStyle: {
        fontSize: 12,
        color: '#333333',
        fontWeight: 'bold',
        padding: [0, 0, 0, -15]
      },
      max: Math.ceil(maxCount / 10) * 10, // 向上取整到10的倍数
      splitLine: {
        lineStyle: {
          color: '#e0e0e0',
          type: 'dashed'
        }
      },
      axisLine: {
        lineStyle: {
          color: '#cccccc',
          width: 1
        }
      },
      axisLabel: {
        fontSize: 11,
        color: '#555555'
      }
    },
    series: [
      {
        name: '做题数量',
        type: 'bar',
        data: questionCounts,
        itemStyle: {
          color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
            { offset: 0, color: '#83bff6' },
            { offset: 1, color: '#188df0' }
          ]),
          borderRadius: [4, 4, 0, 0]
        },
        barWidth: '50%',
        label: {
          show: false
        },
        emphasis: {
          itemStyle: {
            color: new echarts.graphic.LinearGradient(0, 0, 0, 1, [
              { offset: 0, color: '#91cc75' },
              { offset: 1, color: '#67c23a' }
            ])
          }
        }
      },
      {
        name: '活跃趋势',
        type: 'line',
        data: questionCounts,
        smooth: true,
        symbol: 'circle',
        symbolSize: 6,
        lineStyle: {
          color: '#ff6b6b',
          width: 2
        },
        itemStyle: {
          color: '#ff6b6b',
          borderColor: '#fff',
          borderWidth: 2
        },
        emphasis: {
          focus: 'series'
        }
      }
    ]
  }

  chart.setOption(option)
}

// 格式化日期时间
function formatDateTime(dateTime) {
  if (!dateTime) return '-'
  return new Date(dateTime).toLocaleString('zh-CN')
}

// 计算正确率百分比
function getAccuracyPercentage(correct, total) {
  if (!total || total === 0) return 0
  return Math.round((correct / total) * 100)
}

// 获取分数样式类
function getScoreClass(score, totalScore) {
  const percentage = (score / (totalScore || 1)) * 100
  if (percentage >= 90) return 'score-excellent'
  if (percentage >= 60) return 'score-pass'
  return 'score-fail'
}

// 获取进度条颜色
function getProgressColor(percentage) {
  if (percentage >= 90) return '#67c23a'
  if (percentage >= 60) return '#e6a23c'
  return '#f56c6c'
}

// 查看考试详情
function viewExamDetail(row) {
  router.push({
    path: `/user/examResult/${row.id}`
  })
}

// 查看全部成绩
function viewAllScores() {
  router.push('/user/userScore')
}
</script>

<style scoped>
.user-dashboard-container {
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

/* 个人信息卡片 */
.profile-card {
  margin-bottom: 20px;
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
}

.profile-content {
  display: flex;
  align-items: center;
  gap: 20px;
}

.user-avatar {
  flex-shrink: 0;
}

.user-info {
  flex: 1;
}

.username {
  margin: 0 0 8px 0;
  font-size: 24px;
  color: #333;
}

.user-role {
  margin: 0 0 8px 0;
  color: #666;
  font-size: 14px;
}

.welcome-text {
  margin: 0;
  color: #999;
  font-size: 14px;
}

.profile-stats {
  display: flex;
  gap: 40px;
}

.stat-item {
  text-align: center;
}

.stat-item .stat-label {
  font-size: 14px;
  color: #666;
  margin-bottom: 5px;
}

.stat-item .stat-value {
  font-size: 24px;
  font-weight: bold;
  color: #409eff;
}

/* 数据概览网格 */
.dashboard-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
  gap: 20px;
  margin-bottom: 20px;
}

.data-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
  transition: all 0.3s;
}

.data-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 4px 20px 0 rgba(0, 0, 0, 0.15);
}

.card-header {
  display: flex;
  align-items: center;
  margin-bottom: 15px;
}

.card-icon {
  font-size: 24px;
  margin-right: 10px;
}

.card-header h3 {
  margin: 0;
  color: #333;
  font-size: 16px;
}

.card-content {
  text-align: center;
}

.data-value {
  font-size: 36px;
  font-weight: bold;
  color: #409eff;
  margin-bottom: 8px;
}

.data-label {
  color: #666;
  font-size: 14px;
}

/* 图表容器 */
.charts-container {
  margin-bottom: 20px;
}

.chart-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
  margin-bottom: 20px;
}

.chart-wrapper {
  width: 100%;
  height: 300px;
}

/* 学习建议卡片 */
.tips-card {
  margin-bottom: 20px;
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
}

.tips-header {
  display: flex;
  align-items: center;
  margin-bottom: 20px;
}

.tips-icon {
  font-size: 24px;
  color: #e6a23c;
  margin-right: 10px;
}

.tips-header h3 {
  margin: 0;
  color: #333;
}

.tip-item {
  display: flex;
  align-items: center;
  padding: 15px;
  background: #f8f9fa;
  border-radius: 8px;
  margin-bottom: 10px;
}

.tip-icon {
  font-size: 20px;
  margin-right: 10px;
  flex-shrink: 0;
}

.tip-text {
  color: #333;
  font-size: 14px;
  line-height: 1.5;
}

/* 最近考试卡片 */
.recent-exam-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
}

.card-header-with-action {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.card-header-with-action h3 {
  margin: 0;
  color: #333;
}

.score-excellent {
  color: #67c23a;
  font-weight: bold;
}

.score-pass {
  color: #e6a23c;
  font-weight: bold;
}

.score-fail {
  color: #f56c6c;
  font-weight: bold;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .user-dashboard-container {
    padding: 12px;
  }

  .profile-content {
    flex-direction: column;
    text-align: center;
  }

  .profile-stats {
    justify-content: center;
    gap: 20px;
  }

  .dashboard-grid {
    grid-template-columns: 1fr;
  }

  .tip-item {
    margin-bottom: 10px;
  }
}
</style>
