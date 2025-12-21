<template>
  <div class="favorite-question-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <h2 class="page-title">
        <i class="el-icon-star-on"></i>
        我的收藏
      </h2>
      <div class="header-actions">
        <el-button type="primary" @click="startPracticeMode">
          <i class="el-icon-edit"></i>
          开始练习
        </el-button>
      </div>
    </div>

    <!-- 统计信息 -->
    <el-card class="statistics-card">
      <div class="statistics-info">
        <div class="stat-item">
          <span class="stat-label">总收藏：</span>
          <el-tag type="primary" size="large">{{ statistics.totalFavorites || 0 }}</el-tag>
        </div>
        <div class="stat-item">
          <span class="stat-label">学科分布：</span>
          <div class="subject-tags">
            <el-tag
              v-for="(count, subject) in statistics.subjectDistribution"
              :key="subject"
              :type="getSubjectTagType(subject)"
              size="small"
            >
              {{ subject }} ({{ count }})
            </el-tag>
          </div>
        </div>
      </div>
    </el-card>

    <!-- 筛选表单 -->
    <el-card class="filter-card">
      <el-form :inline="true" :model="filterForm" class="filter-form">
        <el-form-item label="学科">
          <el-select v-model="filterForm.subject" placeholder="全部学科" clearable @change="applyFilter">
            <el-option
              v-for="subject in subjects"
              :key="subject"
              :label="subject"
              :value="subject"
            />
          </el-select>
        </el-form-item>
        <el-form-item label="难度">
          <el-select v-model="filterForm.difficulty" placeholder="全部难度" clearable @change="applyFilter">
            <el-option label="简单" value="1" />
            <el-option label="中等" value="2" />
            <el-option label="困难" value="3" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="applyFilter">
            <i class="el-icon-search"></i>
            筛选
          </el-button>
          <el-button @click="resetFilter">
            <i class="el-icon-refresh"></i>
            重置
          </el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 收藏列表 -->
    <el-card class="question-list-card">
      <div class="table-container">
        <el-table
          v-loading="loading"
          :data="paginatedQuestions"
          style="width: 100%"
          empty-text="暂无收藏题目"
          @selection-change="handleSelectionChange"
          table-layout="fixed"
          size="small"
          :row-style="{ height: '60px' }"
          :cell-style="{ padding: '12px 8px' }"
        >
          <el-table-column type="selection" width="60" align="center" />

          <el-table-column prop="question.content" label="题目内容" min-width="280" width="400">
            <template #default="scope">
              <el-tooltip
                :content="scope.row.question.content"
                placement="top"
                :disabled="scope.row.question.content.length <= 50"
              >
                <div class="question-content">
                  <div class="question-text">{{ scope.row.question.content }}</div>
                  <div class="question-meta">
                    <el-tag size="small" type="primary">{{ scope.row.question.subject }}</el-tag>
                    <el-tag size="small" :type="getDifficultyTagType(scope.row.question.difficulty)">
                      {{ getDifficultyText(scope.row.question.difficulty) }}
                    </el-tag>
                    <el-tag size="small" type="info">
                      {{ getQuestionTypeText(scope.row.question.type) }}
                    </el-tag>
                  </div>
                </div>
              </el-tooltip>
            </template>
          </el-table-column>

          <el-table-column prop="question.subject" label="学科" width="120" align="center">
            <template #default="scope">
              <el-tag :type="getSubjectTagType(scope.row.question.subject)" size="small">
                {{ scope.row.question.subject }}
              </el-tag>
            </template>
          </el-table-column>

          <el-table-column prop="question.difficulty" label="难度" width="100" align="center">
            <template #default="scope">
              <el-tag :type="getDifficultyTagType(scope.row.question.difficulty)" size="small">
                {{ getDifficultyText(scope.row.question.difficulty) }}
              </el-tag>
            </template>
          </el-table-column>

          <el-table-column prop="createTime" label="收藏时间" width="180" align="center">
            <template #default="scope">
              {{ formatDateTime(scope.row.createTime) }}
            </template>
          </el-table-column>

          <el-table-column label="操作" width="200" align="center" fixed="right">
            <template #default="scope">
              <div class="action-buttons">
                <el-button size="small" @click="viewQuestionDetail(scope.row)">
                  查看详情
                </el-button>
                <el-button size="small" type="danger" @click="removeFromFavorite(scope.row)">
                  取消收藏
                </el-button>
              </div>
            </template>
          </el-table-column>
        </el-table>
      </div>

      <!-- 分页 -->
      <div class="pagination-container">
        <el-pagination
          v-model:current-page="pagination.pageNum"
          v-model:page-size="pagination.pageSize"
          :page-sizes="[10, 20, 50]"
          :total="pagination.total"
          layout="total, sizes, prev, pager, next, jumper"
          @size-change="handleSizeChange"
          @current-change="handleCurrentChange"
        />
      </div>
    </el-card>

    <!-- 批量操作栏 -->
    <div v-if="selectedQuestions.length > 0" class="batch-actions">
      <el-card>
        <div class="batch-actions-content">
          <span>已选择 {{ selectedQuestions.length }} 道题</span>
          <div class="batch-buttons">
            <el-button type="danger" @click="batchRemove">
              批量取消收藏
            </el-button>
          </div>
        </div>
      </el-card>
    </div>

    <!-- 题目详情对话框 -->
    <el-dialog
      v-model="questionDialog.visible"
      title="题目详情"
      width="85%"
      :destroy-on-close="true"
      class="question-detail-dialog"
    >
      <div v-if="questionDialog.currentQuestion" class="question-detail">
        <!-- 题目基本信息 -->
        <div class="detail-header">
          <div class="question-meta">
            <el-tag size="large" type="primary">{{ questionDialog.currentQuestion.question.subject }}</el-tag>
            <el-tag size="large" :type="getDifficultyTagType(questionDialog.currentQuestion.question.difficulty)">
              {{ getDifficultyText(questionDialog.currentQuestion.question.difficulty) }}
            </el-tag>
            <el-tag size="large" type="info">
              {{ getQuestionTypeText(questionDialog.currentQuestion.question.type) }}
            </el-tag>
          </div>
        </div>

        <!-- 题目内容 -->
        <div class="detail-section">
          <h3><i class="el-icon-document"></i> 题目内容</h3>
          <div class="question-text">{{ questionDialog.currentQuestion.question.content }}</div>
        </div>

        <!-- 选项 -->
        <div v-if="getOptionsList(questionDialog.currentQuestion.question).length > 0" class="detail-section">
          <h3><i class="el-icon-menu"></i> 选项</h3>
          <div class="options-list">
            <div
              v-for="(option, index) in getOptionsList(questionDialog.currentQuestion.question)"
              :key="index"
              class="option-item"
              :class="{ 'is-correct': isCorrectOption(option.key, questionDialog.currentQuestion.question.answer) }"
            >
              <span class="option-key">{{ option.key }}.</span>
              <span class="option-value">{{ option.value }}</span>
              <el-tag v-if="isCorrectOption(option.key, questionDialog.currentQuestion.question.answer)"
                     type="success" size="small" class="correct-tag">正确答案</el-tag>
            </div>
          </div>
        </div>

        <!-- 正确答案 -->
        <div class="detail-section">
          <h3><i class="el-icon-check"></i> 正确答案</h3>
          <div class="correct-answer">
            <el-tag type="success" size="large">
              {{ questionDialog.currentQuestion.question.answer }}
            </el-tag>
          </div>
        </div>

        <!-- 题目解析 -->
        <div v-if="questionDialog.currentQuestion.question.questionInfo && questionDialog.currentQuestion.question.questionInfo.analysis"
             class="detail-section">
          <h3><i class="el-icon-info"></i> 题目解析</h3>
          <div class="analysis-content">
            {{ questionDialog.currentQuestion.question.questionInfo.analysis }}
          </div>
        </div>

        <!-- 收藏信息 -->
        <div class="detail-section">
          <h3><i class="el-icon-time"></i> 收藏信息</h3>
          <div class="collection-info">
            <div class="info-item">
              <span class="label">收藏时间：</span>
              <span class="value">{{ formatDateTime(questionDialog.currentQuestion.createTime) }}</span>
            </div>
            <div class="info-item">
              <span class="label">备注：</span>
              <span class="value">{{ questionDialog.currentQuestion.note || '暂无备注' }}</span>
            </div>
          </div>
        </div>
      </div>

      <template #footer>
        <el-button @click="questionDialog.visible = false">关闭</el-button>
        <el-button type="primary" @click="startPracticeWithThisQuestion">
          开始练习此题
        </el-button>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, computed } from 'vue'
import { useRouter } from 'vue-router'
import request from '../api/request.js'
import { ElMessage, ElMessageBox } from 'element-plus'

const router = useRouter()

// 响应式数据
const loading = ref(false)
const favoriteQuestions = ref([])
const filteredQuestions = ref([])
const subjects = ref([])
const statistics = ref({})
const selectedQuestions = ref([])

// 筛选表单
const filterForm = ref({
  subject: '',
  difficulty: ''
})

// 分页
const pagination = ref({
  pageNum: 1,
  pageSize: 10,
  total: 0
})

// 题目详情对话框
const questionDialog = ref({
  visible: false,
  currentQuestion: null
})

// 计算属性：分页后的题目
const paginatedQuestions = computed(() => {
  const start = (pagination.value.pageNum - 1) * pagination.value.pageSize
  const end = start + pagination.value.pageSize
  return filteredQuestions.value.slice(start, end)
})

// 生命周期
onMounted(() => {
  fetchFavoriteQuestions()
  fetchStatistics()
})

// 方法
// 获取收藏题目列表
const fetchFavoriteQuestions = () => {
  loading.value = true
  const userId = localStorage.getItem('userId') || 1

  request({
    method: 'get',
    url: 'http://127.0.0.1:8088/userQuestionRecord/getUserQuestionRecordsByUserIdAndType',
    params: {
      userId: userId,
      recordType: 2, // 收藏类型
      pageNum: 1,
      pageSize: 1000 // 获取所有收藏题目
    }
  }).then(res => {
    if (res.data.code === 200 && res.data.data) {
      favoriteQuestions.value = res.data.data.list || []
      filteredQuestions.value = [...favoriteQuestions.value]
      pagination.value.total = filteredQuestions.value.length

      // 提取学科列表
      const subjectSet = new Set()
      favoriteQuestions.value.forEach(item => {
        if (item.question && item.question.subject) {
          subjectSet.add(item.question.subject)
        }
      })
      subjects.value = Array.from(subjectSet)
    } else {
      ElMessage.error(res.data.msg || '获取收藏题目列表失败')
    }
  }).catch(err => {
    console.error('获取收藏题目列表失败:', err)
    ElMessage.error('获取收藏题目列表失败')
  }).finally(() => {
    loading.value = false
  })
}

// 获取统计信息
const fetchStatistics = () => {
  const userId = localStorage.getItem('userId') || 1

  request({
    method: 'get',
    url: 'http://127.0.0.1:8088/userQuestionRecord/getUserFavoriteStatistics',
    params: {
      userId: userId
    }
  }).then(res => {
    if (res.data.code === 200 && res.data.data) {
      statistics.value = res.data.data
    }
  }).catch(err => {
    console.error('获取统计信息失败:', err)
  })
}

// 筛选题目
const applyFilter = () => {
  loading.value = true

  // 筛选逻辑
  filteredQuestions.value = favoriteQuestions.value.filter(item => {
    const matchSubject = !filterForm.value.subject ||
      (item.question && item.question.subject === filterForm.value.subject)
    const matchDifficulty = !filterForm.value.difficulty ||
      (item.question && item.question.difficulty === parseInt(filterForm.value.difficulty))
    return matchSubject && matchDifficulty
  })

  pagination.value.total = filteredQuestions.value.length
  pagination.value.pageNum = 1

  loading.value = false
}

// 重置筛选
const resetFilter = () => {
  filterForm.value = {
    subject: '',
    difficulty: ''
  }
  filteredQuestions.value = [...favoriteQuestions.value]
  pagination.value.total = filteredQuestions.value.length
  pagination.value.pageNum = 1
}

// 分页处理
const handleCurrentChange = (page) => {
  pagination.value.pageNum = page
}

const handleSizeChange = (size) => {
  pagination.value.pageSize = size
  pagination.value.pageNum = 1
}

// 多选处理
const handleSelectionChange = (selection) => {
  selectedQuestions.value = selection
}

// 查看题目详情
const viewQuestionDetail = (row) => {
  questionDialog.value.currentQuestion = row
  questionDialog.value.visible = true
}

// 取消收藏
const removeFromFavorite = (row) => {
  ElMessageBox.confirm('确定要取消收藏该题目吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    request({
      method: 'get',
      url: 'http://127.0.0.1:8088/userQuestionRecord/deleteUserQuestionRecordById',
      params: { id: row.id }
    }).then(res => {
      if (res.data.code === 200) {
        ElMessage.success('取消收藏成功')
        fetchFavoriteQuestions()
        fetchStatistics()
      } else {
        ElMessage.error('取消收藏失败: ' + (res.data.msg || '未知错误'))
      }
    }).catch(err => {
      console.error('取消收藏失败:', err)
      ElMessage.error('取消收藏失败')
    })
  }).catch(() => {})
}

// 批量取消收藏
const batchRemove = () => {
  if (selectedQuestions.value.length === 0) {
    ElMessage.warning('请先选择题目')
    return
  }

  ElMessageBox.confirm(`确定要取消收藏选中的 ${selectedQuestions.value.length} 道题吗？`, '批量操作', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    const ids = selectedQuestions.value.map(q => q.id).join(',')

    request({
      method: 'post',
      url: 'http://127.0.0.1:8088/userQuestionRecord/batchDeleteUserQuestionRecords',
      params: { ids: ids }
    }).then(res => {
      if (res.data.code === 200) {
        ElMessage.success(res.data.msg || '批量取消收藏成功')
        fetchFavoriteQuestions()
        fetchStatistics()
        selectedQuestions.value = []
      } else {
        ElMessage.error(res.data.msg || '批量取消收藏失败')
      }
    }).catch(err => {
      console.error('批量取消收藏失败:', err)
      ElMessage.error('批量取消收藏失败')
    })
  }).catch(() => {})
}

// 开始练习模式
const startPracticeMode = () => {
  if (filteredQuestions.value.length === 0) {
    ElMessage.warning('没有可练习的收藏题目')
    return
  }

  // 存储收藏题目到本地，供练习页面使用
  localStorage.setItem('practiceQuestions', JSON.stringify(filteredQuestions.value))

  router.push('/user/wrongQuestionPractice') // 复用错题练习页面
}

// 开始练习此题
const startPracticeWithThisQuestion = () => {
  if (questionDialog.value.currentQuestion) {
    questionDialog.value.visible = false

    // 创建只包含当前题目的练习数据
    const practiceQuestions = [questionDialog.value.currentQuestion]

    // 存储到本地，供练习页面使用
    localStorage.setItem('practiceQuestions', JSON.stringify(practiceQuestions))

    // 跳转到错题练习页面
    router.push('/user/wrongQuestionPractice')

    ElMessage.success('开始针对性练习')
  }
}

// 工具函数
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

const getDifficultyText = (difficulty) => {
  const textMap = {
    1: '简单',
    2: '中等',
    3: '困难'
  }
  return textMap[difficulty] || '未知'
}

const getDifficultyTagType = (difficulty) => {
  const typeMap = {
    1: 'success',
    2: 'warning',
    3: 'danger'
  }
  return typeMap[difficulty] || ''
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

const getQuestionTypeText = (type) => {
  const textMap = {
    1: '单选题',
    2: '多选题',
    3: '判断题'
  }
  return textMap[type] || '未知题型'
}

// 获取选项列表（兼容多种数据格式）
const getOptionsList = (question) => {
  if (!question) return []

  // 首先尝试从 questionInfo 获取结构化选项
  if (question.questionInfo) {
    const options = []
    const optionLetters = ['A', 'B', 'C', 'D', 'E', 'F']

    for (let i = 0; i < optionLetters.length; i++) {
      const letter = optionLetters[i]
      const optionKey = `option${letter}`
      const optionValue = question.questionInfo[optionKey]

      if (optionValue && optionValue.trim()) {
        options.push({
          key: letter,
          value: optionValue.trim()
        })
      }
    }

    if (options.length > 0) {
      return options
    }
  }

  // 如果 questionInfo 没有数据，尝试从 options 字段解析
  if (question.options) {
    return parseOptions(question.options)
  }

  return []
}

const parseOptions = (optionsStr) => {
  if (!optionsStr) return []

  try {
    const options = optionsStr.split(',').map((option, index) => {
      const trimmedOption = option.trim()
      if (!trimmedOption) return null

      // 检查是否已经有格式化的选项（如 "A.选项内容"）
      const parts = trimmedOption.split('.')
      if (parts.length >= 2) {
        const key = parts[0].trim()
        const value = parts.slice(1).join('.').trim()

        // 验证key是否为有效的大写字母
        if (/^[A-F]$/.test(key)) {
          return {
            key: key,
            value: value
          }
        }
      }

      // 如果不是格式化的选项，则自动添加字母
      if (trimmedOption) {
        return {
          key: String.fromCharCode(65 + index), // A, B, C, D...
          value: trimmedOption
        }
      }

      return null
    }).filter(option => option !== null)

    return options
  } catch (error) {
    console.error('解析选项失败:', error)
    return []
  }
}

// 判断选项是否为正确答案
const isCorrectOption = (optionKey, correctAnswer) => {
  if (!correctAnswer) return false
  return correctAnswer.includes(optionKey)
}
</script>

<style scoped>
.favorite-question-container {
  max-width: 1400px;
  margin: 0 auto;
  padding: 20px;
}

.page-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
  padding-bottom: 20px;
  border-bottom: 2px solid #e4e7ed;
}

.page-title {
  margin: 0;
  color: #333;
  font-size: 28px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 10px;
}

.page-title i {
  color: #f7ba2a;
  font-size: 32px;
}

.statistics-card {
  margin-bottom: 20px;
}

.statistics-info {
  display: flex;
  align-items: center;
  gap: 30px;
  flex-wrap: wrap;
}

.stat-item {
  display: flex;
  align-items: center;
  gap: 10px;
}

.stat-label {
  font-weight: 500;
  color: #606266;
}

.subject-tags {
  display: flex;
  gap: 8px;
  flex-wrap: wrap;
}

.filter-card {
  margin-bottom: 20px;
}

.filter-form {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 16px;
}

.question-list-card {
  margin-bottom: 20px;
}

.question-content {
  line-height: 1.4;
}

.question-text {
  margin-bottom: 6px;
  font-weight: 500;
  font-size: 13px;
  word-break: break-word;
  overflow: hidden;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
}

.question-meta {
  display: flex;
  gap: 6px;
  flex-wrap: wrap;
  margin-top: 4px;
}

.pagination-container {
  display: flex;
  justify-content: flex-start;
  margin-top: 20px;
}

.batch-actions {
  position: fixed;
  bottom: 20px;
  left: 50%;
  transform: translateX(-50%);
  z-index: 1000;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.15);
}

.batch-actions-content {
  display: flex;
  justify-content: space-between;
  align-items: center;
  gap: 16px;
}

.batch-buttons {
  display: flex;
  gap: 8px;
}

/* 操作按钮样式 */
.action-buttons {
  display: flex;
  gap: 6px;
  justify-content: center;
  align-items: center;
  flex-wrap: wrap;
}

.action-buttons .el-button {
  padding: 6px 12px;
  font-size: 12px;
  margin: 0;
  min-width: 60px;
}

/* 表格整体样式优化 */
:deep(.el-table) {
  border-radius: 8px;
  overflow: hidden;
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
}

:deep(.el-table thead) {
  background-color: #f5f7fa;
}

:deep(.el-table th) {
  background-color: #f5f7fa !important;
  color: #606266;
  font-weight: 600;
  font-size: 14px;
  border-bottom: 2px solid #e4e7ed;
  padding: 16px 8px;
}

:deep(.el-table tr:nth-child(even)) {
  background-color: #fafafa;
}

:deep(.el-table tr:hover) {
  background-color: #f0f9ff;
}

:deep(.el-table td) {
  border-bottom: 1px solid #f0f0f0;
  vertical-align: middle;
}

:deep(.el-table .cell) {
  padding: 0 8px;
  line-height: 1.4;
  word-break: break-word;
}

/* 表格容器优化 */
.table-container {
  max-width: 1300px;
  margin: 0 auto;
  border-radius: 8px;
  overflow: hidden;
}

.question-list-card :deep(.el-card__body) {
  padding: 16px;
  overflow-x: auto;
}

/* 次数标签样式优化 */
.el-tag {
  font-weight: 500;
  min-width: 65px;
  text-align: center;
  border-radius: 12px;
}

/* 题目内容中的标签优化 */
.question-content .el-tag {
  font-size: 11px;
  padding: 0 6px;
  height: 20px;
  line-height: 20px;
  margin: 0;
  border-radius: 10px;
}

/* 表格中的标签统一样式 */
:deep(.el-table .el-tag) {
  border-radius: 10px;
  font-weight: 500;
}

/* 表格单元格样式优化 */
:deep(.el-table td) {
  padding: 12px 0;
}

/* 选择框列居中 */
:deep(.el-table-column--selection .cell) {
  display: flex;
  justify-content: center;
  align-items: center;
}

/* 题目详情对话框样式 */
.question-detail-dialog :deep(.el-dialog__body) {
  padding: 20px;
  max-height: 80vh;
  overflow-y: auto;
}

.detail-header {
  margin-bottom: 20px;
  padding-bottom: 15px;
  border-bottom: 1px solid #e4e7ed;
}

.detail-header .question-meta {
  display: flex;
  gap: 10px;
  flex-wrap: wrap;
  justify-content: center;
}

.detail-section {
  margin-bottom: 25px;
  padding: 15px;
  background-color: #fafafa;
  border-radius: 8px;
  border: 1px solid #e4e7ed;
}

.detail-section h3 {
  margin: 0 0 15px 0;
  color: #409eff;
  font-size: 16px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 8px;
}

.detail-section h3 i {
  font-size: 18px;
}

.question-text {
  font-size: 15px;
  line-height: 1.6;
  color: #303133;
  padding: 10px;
  background-color: white;
  border-radius: 6px;
  border: 1px solid #dcdfe6;
}

.options-list {
  display: grid;
  gap: 10px;
}

.option-item {
  display: flex;
  align-items: center;
  gap: 12px;
  padding: 12px 15px;
  background-color: white;
  border: 1px solid #dcdfe6;
  border-radius: 6px;
  transition: all 0.3s;
  position: relative;
}

.option-item:hover {
  border-color: #409eff;
  background-color: #f0f9ff;
}

.option-item.is-correct {
  border-color: #67c23a;
  background-color: #f0f9ff;
}

.option-key {
  font-weight: bold;
  color: #409eff;
  min-width: 30px;
  font-size: 16px;
}

.option-value {
  flex: 1;
  font-size: 14px;
  line-height: 1.5;
}

.correct-tag {
  position: absolute;
  right: 15px;
  top: 50%;
  transform: translateY(-50%);
}

.correct-answer {
  text-align: left;
  padding: 15px;
  background-color: white;
  border-radius: 6px;
  border: 1px solid #dcdfe6;
}

.analysis-content {
  padding: 15px;
  background-color: white;
  border-radius: 6px;
  border: 1px solid #dcdfe6;
  font-size: 14px;
  line-height: 1.6;
  color: #606266;
}

.collection-info {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 15px;
}

.info-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 10px 15px;
  background-color: white;
  border-radius: 6px;
  border: 1px solid #dcdfe6;
}

.info-item .label {
  font-weight: 500;
  color: #909399;
  min-width: 80px;
}

.info-item .value {
  color: #303133;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .page-header {
    flex-direction: column;
    gap: 15px;
  }

  .statistics-info {
    flex-direction: column;
    align-items: flex-start;
  }

  .batch-actions {
    width: 90%;
    left: 5%;
    transform: none;
  }

  .collection-info {
    grid-template-columns: 1fr;
  }

  .option-item {
    flex-direction: column;
    align-items: flex-start;
    gap: 8px;
  }

  .correct-tag {
    position: static;
    transform: none;
    align-self: flex-end;
  }
}
</style>