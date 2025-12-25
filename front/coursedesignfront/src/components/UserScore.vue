<template>
  <div class="user-score-container">
    <div class="score-header">
      <h1>我的成绩单</h1>
    </div>

    <!-- 统计卡片 -->
    <div class="stats-cards">
      <div class="stat-card">
        <div class="stat-icon" style="background: #409eff;">
          <el-icon><Reading /></el-icon>
        </div>
        <div class="stat-content">
          <div class="stat-value">{{ totalExams }}</div>
          <div class="stat-label">考试总数</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: #67c23a;">
          <el-icon><SuccessFilled /></el-icon>
        </div>
        <div class="stat-content">
          <div class="stat-value">{{ passedExams }}</div>
          <div class="stat-label">及格次数</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: #e6a23c;">
          <el-icon><TrendCharts /></el-icon>
        </div>
        <div class="stat-content">
          <div class="stat-value">{{ averageScore }}</div>
          <div class="stat-label">平均分</div>
        </div>
      </div>
      <div class="stat-card">
        <div class="stat-icon" style="background: #f56c6c;">
          <el-icon><Trophy /></el-icon>
        </div>
        <div class="stat-content">
          <div class="stat-value">{{ highestScore }}</div>
          <div class="stat-label">最高分</div>
        </div>
      </div>
    </div>

    <!-- 筛选器 -->
    <div class="filter-bar">
      <el-select v-model="examTypeFilter" placeholder="考试类型" clearable style="width: 150px;">
        <el-option label="全部" :value="0"></el-option>
        <el-option label="正式考试" :value="1"></el-option>
        <el-option label="模拟练习" :value="2"></el-option>
      </el-select>
      <el-select v-model="statusFilter" placeholder="状态筛选" clearable style="width: 150px;">
        <el-option label="全部" :value="0"></el-option>
        <el-option label="及格" :value="1"></el-option>
        <el-option label="不及格" :value="2"></el-option>
      </el-select>
      <div class="filter-divider"></div>
      <div class="filter-item">
        <span class="filter-label">分数区间：</span>
        <el-input-number
          v-model="minScore"
          :min="0"
          :max="100"
          placeholder="最低分"
          style="width: 120px"
          controls-position="right"
        />
        <span class="range-separator">-</span>
        <el-input-number
          v-model="maxScore"
          :min="0"
          :max="100"
          placeholder="最高分"
          style="width: 120px"
          controls-position="right"
        />
      </div>
      <div class="filter-divider"></div>
      <div class="filter-item">
        <span class="filter-label">时间区间：</span>
        <el-date-picker
          v-model="dateRange"
          type="daterange"
          range-separator="至"
          start-placeholder="开始日期"
          end-placeholder="结束日期"
          format="YYYY-MM-DD"
          value-format="YYYY-MM-DD"
          style="width: 260px"
          clearable
        />
      </div>
      <div class="filter-divider"></div>
      <div class="filter-spacer"></div>
      <el-button type="success" :icon="Download" @click="exportToExcel" :disabled="filteredScores.length === 0">
        导出Excel
      </el-button>
    </div>

    <!-- 成绩列表 -->
    <el-card class="score-table-card">
      <el-table :data="filteredScores" v-loading="loading" stripe>
        <el-table-column label="考试名称" min-width="200">
          <template #default="{ row }">
            {{ getExamName(row) }}
          </template>
        </el-table-column>
        <el-table-column label="考试类型" width="100" align="center">
          <template #default="{ row }">
            <el-tag :type="row.examType === 1 ? 'primary' : 'success'" size="small">
              {{ row.examType === 1 ? '正式考试' : '模拟考试' }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column prop="score" label="得分" width="100" align="center">
          <template #default="{ row }">
            <span :class="getScoreClass(row.score, row.totalScore)">{{ row.score }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="totalScore" label="总分" width="80" align="center"></el-table-column>
        <el-table-column label="正确率" width="150" align="center">
          <template #default="{ row }">
            <el-progress
              :percentage="getAccuracyPercentage(row.correctCount, row.questionCount)"
              :color="getProgressColor(getAccuracyPercentage(row.correctCount, row.questionCount))"
              :stroke-width="8"
            />
          </template>
        </el-table-column>
        <el-table-column prop="timeUsed" label="用时" width="100" align="center">
          <template #default="{ row }">
            {{ formatTime(row.timeUsed) }}
          </template>
        </el-table-column>
        <el-table-column prop="createTime" label="考试时间" width="180" align="center">
          <template #default="{ row }">
            {{ formatDateTime(row.createTime) }}
          </template>
        </el-table-column>
        <el-table-column label="状态" width="100" align="center">
          <template #default="{ row }">
            <el-tag :type="getScoreType(row.score, row.totalScore)" size="small">
              {{ getScoreText(row.score, row.totalScore) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="120" align="center">
          <template #default="{ row }">
            <el-button type="primary" link @click="viewDetail(row)">查看详情</el-button>
          </template>
        </el-table-column>
      </el-table>
      <el-empty v-if="!loading && filteredScores.length === 0" description="暂无成绩记录" />
    </el-card>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import { Reading, SuccessFilled, TrendCharts, Trophy, Download } from '@element-plus/icons-vue'
import request from '../api/request.js'
import * as XLSX from 'xlsx'

const router = useRouter()

const loading = ref(false)
const examTypeFilter = ref(0)
const statusFilter = ref(0)
const minScore = ref(null)
const maxScore = ref(null)
const dateRange = ref(null)

const scoreList = ref([])

const totalExams = computed(() => scoreList.value.length)
const passedExams = computed(() => scoreList.value.filter(s => (s.score / s.totalScore) >= 0.6).length)
const averageScore = computed(() => {
  if (scoreList.value.length === 0) return 0
  const sum = scoreList.value.reduce((acc, curr) => acc + curr.score, 0)
  return Math.round(sum / scoreList.value.length)
})
const highestScore = computed(() => {
  if (scoreList.value.length === 0) return 0
  return Math.max(...scoreList.value.map(s => s.score))
})

const filteredScores = computed(() => {
  let result = [...scoreList.value]

  // 考试类型筛选
  if (examTypeFilter.value !== 0) {
    result = result.filter(s => s.examType === examTypeFilter.value)
  }

  // 状态筛选
  if (statusFilter.value !== 0) {
    if (statusFilter.value === 1) {
      result = result.filter(s => (s.score / s.totalScore) >= 0.6)
    } else {
      result = result.filter(s => (s.score / s.totalScore) < 0.6)
    }
  }

  // 分数区间筛选
  if (minScore.value !== null && minScore.value !== undefined && minScore.value !== '') {
    result = result.filter(s => s.score >= minScore.value)
  }
  if (maxScore.value !== null && maxScore.value !== undefined && maxScore.value !== '') {
    result = result.filter(s => s.score <= maxScore.value)
  }

  // 时间区间筛选
  if (dateRange.value && dateRange.value.length === 2) {
    const startDate = new Date(dateRange.value[0])
    startDate.setHours(0, 0, 0, 0)
    const endDate = new Date(dateRange.value[1])
    endDate.setHours(23, 59, 59, 999)

    result = result.filter(s => {
      const examDate = new Date(s.createTime)
      return examDate >= startDate && examDate <= endDate
    })
  }

  return result
})

onMounted(() => {
  loadScoreList()
})

async function loadScoreList() {
  loading.value = true
  try {
    const userId = localStorage.getItem('userId')
    const response = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/score/getUserScores',
      params: { userId }
    })

    if (response.data.code === 0) {
      scoreList.value = response.data.data || []
    } else {
      ElMessage.error(response.data.msg || '获取成绩失败')
    }
  } catch (error) {
    console.error('获取成绩失败:', error)
    ElMessage.error('获取成绩失败')
  } finally {
    loading.value = false
  }
}

function getExamName(row) {
  if (row.examType === 1) {
    // 正式考试：显示考试安排名称
    return row.examArrangement?.name || row.examName || '-'
  } else if (row.examType === 2) {
    // 模拟考试：显示"模拟考试"
    return '模拟考试'
  }
  return row.examName || '-'
}

function getScoreClass(score, totalScore) {
  const percentage = (score / totalScore) * 100
  if (percentage >= 90) return 'score-excellent'
  if (percentage >= 60) return 'score-pass'
  return 'score-fail'
}

function getScoreType(score, totalScore) {
  const percentage = (score / totalScore) * 100
  if (percentage >= 90) return 'success'
  if (percentage >= 60) return 'warning'
  return 'danger'
}

function getScoreText(score, totalScore) {
  const percentage = (score / totalScore) * 100
  if (percentage >= 90) return '优秀'
  if (percentage >= 60) return '及格'
  return '不及格'
}

function getAccuracyPercentage(correct, total) {
  if (!total || total === 0) return 0
  return Math.round((correct / total) * 100)
}

function getProgressColor(percentage) {
  if (percentage >= 90) return '#67c23a'
  if (percentage >= 60) return '#e6a23c'
  return '#f56c6c'
}

function formatTime(seconds) {
  if (!seconds) return '-'
  const minutes = Math.floor(seconds / 60)
  const secs = seconds % 60
  return `${minutes}分${secs}秒`
}

function formatDateTime(dateTime) {
  if (!dateTime) return '-'
  return new Date(dateTime).toLocaleString('zh-CN')
}

function viewDetail(row) {
  router.push(`/user/examResult/${row.id}`)
}

// 导出为Excel
function exportToExcel() {
  try {
    if (filteredScores.value.length === 0) {
      ElMessage.warning('暂无数据可导出')
      return
    }

    // 准备导出数据
    const exportData = filteredScores.value.map(item => {
      const percentage = getAccuracyPercentage(item.correctCount, item.questionCount)
      return {
        '考试名称': getExamName(item),
        '考试类型': item.examType === 1 ? '正式考试' : '模拟练习',
        '得分': item.score,
        '总分': item.totalScore,
        '正确率': `${percentage}%`,
        '正确题数': item.correctCount || 0,
        '总题数': item.questionCount || 0,
        '用时': formatTime(item.timeUsed),
        '考试时间': formatDateTime(item.createTime),
        '状态': getScoreText(item.score, item.totalScore)
      }
    })

    // 创建工作表
    const worksheet = XLSX.utils.json_to_sheet(exportData)

    // 设置列宽
    const colWidths = [
      { wch: 25 }, // 考试名称
      { wch: 12 }, // 考试类型
      { wch: 8 },  // 得分
      { wch: 8 },  // 总分
      { wch: 10 }, // 正确率
      { wch: 10 }, // 正确题数
      { wch: 10 }, // 总题数
      { wch: 12 }, // 用时
      { wch: 20 }, // 考试时间
      { wch: 10 }  // 状态
    ]
    worksheet['!cols'] = colWidths

    // 创建工作簿
    const workbook = XLSX.utils.book_new()
    XLSX.utils.book_append_sheet(workbook, worksheet, '成绩单')

    // 生成文件名（包含时间戳）
    const now = new Date()
    const year = now.getFullYear()
    const month = String(now.getMonth() + 1).padStart(2, '0')
    const day = String(now.getDate()).padStart(2, '0')
    const hours = String(now.getHours()).padStart(2, '0')
    const minutes = String(now.getMinutes()).padStart(2, '0')
    const seconds = String(now.getSeconds()).padStart(2, '0')
    const fileName = `成绩单_${year}${month}${day}_${hours}${minutes}${seconds}.xlsx`

    // 导出文件
    XLSX.writeFile(workbook, fileName)

    ElMessage.success('导出成功！')
  } catch (error) {
    console.error('导出失败:', error)
    ElMessage.error('导出失败，请重试')
  }
}
</script>

<style scoped>
.user-score-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: 100vh;
}

.score-header {
  margin-bottom: 20px;
}

.score-header h1 {
  margin: 0;
  color: #333;
  font-size: 24px;
}

.stats-cards {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
  gap: 20px;
  margin-bottom: 20px;
}

.stat-card {
  background: white;
  border-radius: 8px;
  padding: 20px;
  display: flex;
  align-items: center;
  gap: 15px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.stat-icon {
  width: 50px;
  height: 50px;
  border-radius: 10px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 24px;
  color: white;
}

.stat-content {
  flex: 1;
}

.stat-value {
  font-size: 28px;
  font-weight: bold;
  color: #333;
}

.stat-label {
  font-size: 14px;
  color: #666;
  margin-top: 4px;
}

.filter-bar {
  background: white;
  padding: 15px 20px;
  border-radius: 8px;
  margin-bottom: 20px;
  display: flex;
  gap: 15px;
  align-items: center;
  flex-wrap: wrap;
}

.filter-item {
  display: flex;
  align-items: center;
  gap: 8px;
}

.filter-divider {
  width: 1px;
  height: 30px;
  background: #e0e0e0;
  margin: 0 5px;
}

.filter-spacer {
  flex: 1;
}

.filter-label {
  font-size: 14px;
  color: #606266;
  white-space: nowrap;
}

.range-separator {
  color: #909399;
  margin: 0 8px;
}

.score-table-card {
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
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
</style>
