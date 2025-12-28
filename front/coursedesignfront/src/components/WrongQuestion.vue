<template>
  <div class="wrong-question-container">
    <!-- 页面标题 -->
    <div class="page-header">
      <h2 class="page-title">
        <i class="el-icon-warning"></i>
        我的错题本
      </h2>
    </div>

    <!-- 统计信息 -->
    <el-card class="statistics-card">
      <div class="statistics-info">
        <div class="stat-item stat-item-left">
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
        <div class="stat-item">
          <span class="stat-label">需练习：</span>
          <el-tag type="danger" size="large">{{ statistics.stillNeedPractice || 0 }}</el-tag>
        </div>
        <div class="stat-item">
          <span class="stat-label">已掌握：</span>
          <el-tag type="success" size="large">{{ statistics.mastered || 0 }}</el-tag>
        </div>
        <div class="stat-item">
          <span class="stat-label">总错题：</span>
          <el-tag type="primary" size="large">{{ statistics.totalWrong || 0 }}</el-tag>
        </div>
      </div>
    </el-card>

    <!-- 筛选栏 -->
    <el-card class="filter-card">
      <el-form :inline="true" :model="filterForm" class="filter-form">
        <el-form-item label="学科分类">
          <el-select
            v-model="filterForm.subject"
            placeholder="请选择学科"
            clearable
            @change="handleFilter"
          >
            <el-option label="全部分类" value=""></el-option>
            <el-option
              v-for="subject in subjects"
              :key="subject"
              :label="subject"
              :value="subject"
            />
          </el-select>
        </el-form-item>

        <el-form-item label="难度等级">
          <el-select
            v-model="filterForm.difficulty"
            placeholder="请选择难度"
            clearable
            @change="handleFilter"
          >
            <el-option label="全部难度" value=""></el-option>
            <el-option label="简单" :value="1"></el-option>
            <el-option label="中等" :value="2"></el-option>
            <el-option label="困难" :value="3"></el-option>
            <el-option label="很难" :value="4"></el-option>
            <el-option label="极难" :value="5"></el-option>
          </el-select>
        </el-form-item>

        <el-form-item label="掌握状态">
          <el-select
            v-model="filterForm.status"
            placeholder="请选择状态"
            clearable
            @change="handleFilter"
          >
            <el-option label="全部状态" value=""></el-option>
            <el-option label="仍需练习" :value="1"></el-option>
            <el-option label="已掌握" :value="2"></el-option>
          </el-select>
        </el-form-item>

        <el-form-item>
          <el-button type="primary" @click="handleFilter">筛选</el-button>
          <el-button @click="resetFilter">重置</el-button>
        </el-form-item>

        <el-form-item style="margin-left: auto;">
          <el-button type="warning" @click="startPracticeMode">
            <i class="el-icon-edit"></i>
            开始练习
          </el-button>
        </el-form-item>
      </el-form>
    </el-card>

    <!-- 错题列表 -->
    <el-card class="question-list-card">
      <div class="table-container">
        <el-table
          v-loading="loading"
          :data="paginatedQuestions"
          style="width: 100%"
          empty-text="暂无错题数据"
          @selection-change="handleSelectionChange"
          table-layout="fixed"
          size="small"
          :row-style="{ height: '60px' }"
          :cell-style="{ padding: '12px 8px' }"
        >
        <el-table-column type="selection" width="60" align="center" />

        <el-table-column prop="question.content" label="题目内容" min-width="280" width="500">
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
                  <el-tag size="small" :type="getStatusTagType(scope.row.status)">
                    {{ getStatusText(scope.row.status) }}
                  </el-tag>
                </div>
              </div>
            </el-tooltip>
          </template>
        </el-table-column>

        <el-table-column prop="wrongCount" label="错误次数" width="110" align="center">
          <template #default="scope">
            <el-tag :type="getWrongCountType(scope.row.wrongCount)" size="small">
              {{ scope.row.wrongCount || 0 }} 次
            </el-tag>
          </template>
        </el-table-column>

        <el-table-column prop="correctedCount" label="改正次数" width="110" align="center">
          <template #default="scope">
            <el-tag :type="getCorrectedCountType(scope.row.correctedCount)" size="small">
              {{ scope.row.correctedCount || 0 }} 次
            </el-tag>
          </template>
        </el-table-column>

        <el-table-column prop="lastWrongTime" label="最近错误时间" width="170" align="center">
          <template #default="scope">
            {{ formatDateTime(scope.row.lastWrongTime) }}
          </template>
        </el-table-column>

        <el-table-column label="操作" width="330" align="center" fixed="right">
          <template #default="scope">
            <div class="action-buttons">
              <el-button size="small" @click="viewQuestionDetail(scope.row)">
                详情
              </el-button>
              <el-button
                size="small"
                :type="scope.row.favorited ? 'warning' : 'default'"
                :icon="Star"
                @click="toggleFavorite(scope.row)"
              >
                {{ scope.row.favorited ? '已收藏' : '收藏' }}
              </el-button>
              <el-button
                v-if="scope.row.status === 1"
                size="small"
                type="success"
                @click="markAsMastered(scope.row)"
              >
                标记掌握
              </el-button>
              <el-button size="small" type="danger" @click="removeFromWrongBook(scope.row)">
                移除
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
            <el-button type="warning" @click="batchMarkAsMastered">
              批量标记掌握
            </el-button>
            <el-button type="danger" @click="batchRemove">
              批量移除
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
            <el-tag size="large" :type="getStatusTagType(questionDialog.currentQuestion.status)">
              {{ getStatusText(questionDialog.currentQuestion.status) }}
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

        <!-- 错题统计 -->
        <div class="detail-section">
          <h3><i class="el-icon-data-line"></i> 错题统计</h3>
          <div class="statistics-grid">
            <div class="stat-item">
              <div class="stat-label">错误次数</div>
              <div class="stat-value error">{{ questionDialog.currentQuestion.wrongCount || 0 }}</div>
            </div>
            <div class="stat-item">
              <div class="stat-label">改正次数</div>
              <div class="stat-value success">{{ questionDialog.currentQuestion.correctedCount || 0 }}</div>
            </div>
            <div class="stat-item">
              <div class="stat-label">首次错误</div>
              <div class="stat-value">{{ formatDateTime(questionDialog.currentQuestion.firstWrongTime) }}</div>
            </div>
            <div class="stat-item">
              <div class="stat-label">最近错误</div>
              <div class="stat-value">{{ formatDateTime(questionDialog.currentQuestion.lastWrongTime) }}</div>
            </div>
          </div>
        </div>

        <!-- 学习笔记 -->
        <div class="detail-section">
          <h3><i class="el-icon-edit-outline"></i> 学习笔记</h3>
          <el-input
            v-model="questionDialog.currentQuestion.note"
            type="textarea"
            :rows="4"
            placeholder="在这里记录你的学习心得、易错点提醒等..."
          />
          <div class="note-actions">
            <el-button type="primary" @click="saveNote">
              保存笔记
            </el-button>
            <el-button @click="startPracticeWithThisQuestion">
              针对性练习
            </el-button>
          </div>
        </div>
      </div>

      <template #footer>
        <el-button @click="questionDialog.visible = false">关闭</el-button>
        <el-button
          :type="questionDialog.currentQuestion?.favorited ? 'warning' : 'default'"
          :icon="Star"
          @click="toggleFavorite(questionDialog.currentQuestion)"
        >
          {{ questionDialog.currentQuestion?.favorited ? '取消收藏' : '收藏题目' }}
        </el-button>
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
import { Star } from '@element-plus/icons-vue'

const router = useRouter()

// 响应式数据
const loading = ref(false)
const wrongQuestions = ref([])
const filteredQuestions = ref([])
const subjects = ref([])
const statistics = ref({})
const selectedQuestions = ref([])

// 筛选表单
const filterForm = ref({
  subject: '',
  difficulty: '',
  status: ''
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
  fetchWrongQuestions()
  fetchStatistics()
})

// 获取错题列表
const fetchWrongQuestions = async () => {
  loading.value = true
  const userId = localStorage.getItem('userId') || 1

  try {
    const res = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/wrongQuestion/getWrongQuestionsByUserId',
      params: {
        userId: userId,
        pageNum: 1,
        pageSize: 1000 // 获取所有数据，使用前端分页
      }
    })

    if (res.data.code === 0 && res.data.data) {
      wrongQuestions.value = res.data.data.list || []
      filteredQuestions.value = [...wrongQuestions.value]
      pagination.value.total = res.data.data.total || 0

      // 提取学科列表
      const subjectSet = new Set()
      wrongQuestions.value.forEach(item => {
        if (item.question && item.question.subject) {
          subjectSet.add(item.question.subject)
        }
      })
      subjects.value = Array.from(subjectSet)

      // 检查每道题的收藏状态
      await checkFavoriteStatus()
    } else {
      ElMessage.error('获取错题列表失败: ' + res.data.msg)
    }
  } catch (err) {
    console.error('获取错题列表失败:', err)
    ElMessage.error('获取错题列表失败')
  } finally {
    loading.value = false
  }
}

// 检查收藏状态
const checkFavoriteStatus = async () => {
  const userId = localStorage.getItem('userId') || 1

  for (const item of wrongQuestions.value) {
    try {
      const res = await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/checkFavorited',
        params: {
          userId: userId,
          questionId: item.questionId
        }
      })

      if (res.data.code === 0 && res.data.data) {
        item.favorited = res.data.data.favorited || false
      } else {
        item.favorited = false
      }
    } catch (err) {
      item.favorited = false
    }
  }

  // 同步更新filteredQuestions
  filteredQuestions.value = [...wrongQuestions.value]
}

// 切换收藏状态
const toggleFavorite = async (row) => {
  const userId = localStorage.getItem('userId') || 1

  if (row.favorited) {
    // 取消收藏
    try {
      const res = await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/cancelFavorite',
        params: {
          userId: userId,
          questionId: row.questionId
        }
      })

      if (res.data.code === 0) {
        row.favorited = false
        ElMessage.success('已取消收藏')
      } else {
        ElMessage.error('取消收藏失败: ' + res.data.msg)
      }
    } catch (err) {
      ElMessage.error('取消收藏失败')
    }
  } else {
    // 添加收藏
    try {
      const res = await request({
        method: 'get',
        url: 'http://127.0.0.1:8080/favoriteQuestion/addFavoriteQuestion',
        params: {
          userId: userId,
          questionId: row.questionId,
          category: row.question?.subject || '',
          note: '来自错题本'
        }
      })

      if (res.data.code === 0) {
        row.favorited = true
        ElMessage.success('收藏成功')
      } else {
        ElMessage.error('收藏失败: ' + res.data.msg)
      }
    } catch (err) {
      ElMessage.error('收藏失败')
    }
  }
}

// 获取统计信息
const fetchStatistics = () => {
  const userId = localStorage.getItem('userId') || 1

  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/wrongQuestion/getWrongQuestionStatistics',
    params: {
      userId: userId
    }
  }).then(res => {
    if (res.data.code === 0 && res.data.data) {
      statistics.value = res.data.data
    }
  }).catch(err => {
    console.error('获取统计信息失败:', err)
  })
}

// 筛选题目
const handleFilter = async () => {
  loading.value = true
  const userId = localStorage.getItem('userId') || 1
  let url = 'http://127.0.0.1:8080/wrongQuestion/getWrongQuestionsByUserId'
  let params = {
    userId: userId,
    pageNum: 1,
    pageSize: 1000 // 获取所有数据以便前端筛选
  }

  // 如果选择了学科，使用学科筛选接口
  if (filterForm.value.subject) {
    url = 'http://127.0.0.1:8080/wrongQuestion/getWrongQuestionsBySubject'
    params.subject = filterForm.value.subject
  }

  try {
    const res = await request({
      method: 'get',
      url: url,
      params: params
    })

    if (res.data.code === 0 && res.data.data) {
      let questions = res.data.data.list || []

      // 进一步筛选
      filteredQuestions.value = questions.filter(item => {
        const matchSubject = !filterForm.value.subject ||
          (item.question && item.question.subject === filterForm.value.subject)
        const matchDifficulty = !filterForm.value.difficulty ||
          (item.question && item.question.difficulty === parseInt(filterForm.value.difficulty))
        const matchStatus = !filterForm.value.status ||
          item.status === parseInt(filterForm.value.status)
        return matchSubject && matchDifficulty && matchStatus
      })

      // 检查收藏状态
      for (const item of filteredQuestions.value) {
        try {
          const favRes = await request({
            method: 'get',
            url: 'http://127.0.0.1:8080/favoriteQuestion/checkFavorited',
            params: {
              userId: userId,
              questionId: item.questionId
            }
          })

          if (favRes.data.code === 0 && favRes.data.data) {
            item.favorited = favRes.data.data.favorited || false
          } else {
            item.favorited = false
          }
        } catch (err) {
          item.favorited = false
        }
      }

      pagination.value.total = filteredQuestions.value.length
      pagination.value.pageNum = 1
    }
  } catch (err) {
    ElMessage.error('筛选错题失败')
  } finally {
    loading.value = false
  }
}

// 重置筛选
const resetFilter = () => {
  filterForm.value = {
    subject: '',
    difficulty: '',
    status: ''
  }
  fetchWrongQuestions()
}

// 分页处理
const handleCurrentChange = (page) => {
  pagination.value.pageNum = page
  // 前端分页无需重新请求数据，计算属性会自动更新
  console.log('切换到第', page, '页，每页', pagination.value.pageSize, '条')
}

const handleSizeChange = (size) => {
  pagination.value.pageSize = size
  pagination.value.pageNum = 1
  // 前端分页无需重新请求数据，计算属性会自动更新
  console.log('每页显示数量改为', size, '条')
}

// 多选处理
const handleSelectionChange = (selection) => {
  selectedQuestions.value = selection
}

// 查看题目详情
const viewQuestionDetail = async (row) => {
  questionDialog.value.currentQuestion = row

  // 检查收藏状态
  const userId = localStorage.getItem('userId') || 1
  try {
    const res = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/favoriteQuestion/checkFavorited',
      params: {
        userId: userId,
        questionId: row.questionId
      }
    })

    if (res.data.code === 0 && res.data.data) {
      row.favorited = res.data.data.favorited || false
    }
  } catch (err) {
    row.favorited = false
  }

  questionDialog.value.visible = true
}

// 保存笔记
const saveNote = () => {
  if (!questionDialog.value.currentQuestion) return

  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/wrongQuestion/addNote',
    params: {
      id: questionDialog.value.currentQuestion.id,
      note: questionDialog.value.currentQuestion.note
    }
  }).then(res => {
    if (res.data.code === 0) {
      ElMessage.success('保存笔记成功')
    } else {
      ElMessage.error('保存笔记失败: ' + res.data.msg)
    }
  }).catch(err => {
    ElMessage.error('保存笔记失败')
  })
}

// 标记为已掌握
const markAsMastered = (row) => {
  ElMessageBox.confirm('确定要标记这道题为已掌握吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/wrongQuestion/markAsMastered',
      params: {
        id: row.id
      }
    }).then(res => {
      if (res.data.code === 0) {
        ElMessage.success('标记成功')
        row.status = 2
        fetchStatistics()
      } else {
        ElMessage.error('标记失败: ' + res.data.msg)
      }
    }).catch(err => {
      ElMessage.error('标记失败')
    })
  })
}

// 批量标记掌握
const batchMarkAsMastered = () => {
  if (selectedQuestions.value.length === 0) {
    ElMessage.warning('请先选择题目')
    return
  }

  ElMessageBox.confirm(`确定要将选中的 ${selectedQuestions.value.length} 道题标记为已掌握吗？`, '批量操作', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    let successCount = 0
    const total = selectedQuestions.value.length

    selectedQuestions.value.forEach((question, index) => {
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/wrongQuestion/markAsMastered',
        params: {
          id: question.id
        }
      }).then(res => {
        if (res.data.code === 0) {
          successCount++
        }

        if (index === total - 1) {
          ElMessage.success(`成功标记 ${successCount}/${total} 道题为已掌握`)
          fetchWrongQuestions()
          fetchStatistics()
        }
      }).catch(err => {
        if (index === total - 1) {
          ElMessage.error('批量操作失败')
        }
      })
    })
  })
}

// 从错题本移除
const removeFromWrongBook = (row) => {
  ElMessageBox.confirm('确定要将这道题从错题本中移除吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/wrongQuestion/deleteWrongQuestion',
      params: {
        id: row.id
      }
    }).then(res => {
      if (res.data.code === 0) {
        ElMessage.success('移除成功')
        fetchWrongQuestions()
        fetchStatistics()
      } else {
        ElMessage.error('移除失败: ' + res.data.msg)
      }
    }).catch(err => {
      ElMessage.error('移除失败')
    })
  })
}

// 批量移除
const batchRemove = () => {
  if (selectedQuestions.value.length === 0) {
    ElMessage.warning('请先选择题目')
    return
  }

  ElMessageBox.confirm(`确定要将选中的 ${selectedQuestions.value.length} 道题从错题本中移除吗？`, '批量操作', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    const questionIds = selectedQuestions.value.map(q => q.id).join(',')
    const userId = localStorage.getItem('userId') || 1

    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/wrongQuestion/batchDeleteWrongQuestions',
      params: {
        userId: userId,
        questionIds: questionIds
      }
    }).then(res => {
      if (res.data.code === 0) {
        ElMessage.success('批量移除成功')
        fetchWrongQuestions()
        fetchStatistics()
        selectedQuestions.value = []
      } else {
        ElMessage.error('批量移除失败: ' + res.data.msg)
      }
    }).catch(err => {
      ElMessage.error('批量移除失败')
    })
  })
}

// 开始练习模式
const startPracticeMode = () => {
  if (filteredQuestions.value.length === 0) {
    ElMessage.warning('没有可练习的错题')
    return
  }

  // 只练习未掌握的错题
  const practiceQuestions = filteredQuestions.value.filter(q => q.status !== 2)

  if (practiceQuestions.length === 0) {
    ElMessage.warning('没有需要练习的错题（所有错题已掌握）')
    return
  }

  // 存储练习题目到本地存储
  localStorage.setItem('practiceQuestions', JSON.stringify(practiceQuestions))

  // 跳转到练习页面
  router.push('/user/wrongQuestionPractice')

  ElMessage.success(`开始练习 ${practiceQuestions.length} 道错题`)
}

// 获取错误次数标签类型
const getWrongCountType = (count) => {
  if (!count || count === 0) return 'info'
  if (count >= 5) return 'danger'
  if (count >= 3) return 'warning'
  return 'success'
}

// 获取改正次数标签类型
const getCorrectedCountType = (count) => {
  if (!count || count === 0) return 'info'
  if (count >= 5) return 'success'
  if (count >= 3) return 'primary'
  return 'warning'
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

// 判断选项是否为正确答案
const isCorrectOption = (optionKey, correctAnswer) => {
  if (!correctAnswer) return false
  return correctAnswer.includes(optionKey)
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
          // 过滤掉值为空的选项
          if (value && value !== '') {
            return {
              key: key,
              value: value
            }
          } else {
            return null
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

const formatDateTime = (dateTime) => {
  if (!dateTime) return '-'
  const date = new Date(dateTime)
  return date.toLocaleString('zh-CN')
}

const getDifficultyText = (difficulty) => {
  const difficultyMap = {
    1: '简单',
    2: '中等',
    3: '困难',
    4: '很难',
    5: '极难'
  }
  return difficultyMap[difficulty] || '未知'
}

const getDifficultyTagType = (difficulty) => {
  const typeMap = {
    1: 'success',
    2: 'primary',
    3: 'warning',
    4: 'danger',
    5: 'info'
  }
  return typeMap[difficulty] || 'info'
}

const getStatusText = (status) => {
  const statusMap = {
    1: '仍需练习',
    2: '已掌握'
  }
  return statusMap[status] || '未知'
}

const getStatusTagType = (status) => {
  return status === 2 ? 'success' : 'warning'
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
</script>

<style scoped>
.wrong-question-container {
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
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 20px;
}

.stat-item-left {
  display: flex;
  align-items: center;
  gap: 10px;
  flex: 1;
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

.question-list-card :deep(.el-card__body) {
  padding: 16px;
  overflow-x: auto;
}

/* 表格容器优化 */
.table-container {
  max-width: 1300px;
  margin: 0 auto;
  border-radius: 8px;
  overflow: hidden;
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

.question-detail {
  max-height: 60vh;
  overflow-y: auto;
}

.detail-section {
  margin-bottom: 24px;
  padding-bottom: 16px;
  border-bottom: 1px solid #eee;
}

.detail-section:last-child {
  border-bottom: none;
}

.detail-section h3 {
  margin: 0 0 12px 0;
  color: #333;
  font-size: 16px;
  font-weight: 600;
}

.options-list {
  display: grid;
  gap: 8px;
}

.option-item {
  display: flex;
  align-items: center;
  padding: 8px;
  background: #f8f9fa;
  border-radius: 4px;
}

.option-key {
  font-weight: 600;
  margin-right: 8px;
  min-width: 24px;
}

.correct-answer {
  text-align: center;
  padding: 12px;
  background: #f0f9ff;
  border-radius: 4px;
}

.note-actions {
  margin-top: 12px;
  text-align: right;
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

  .statistics-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .detail-header .question-meta {
    justify-content: flex-start;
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

.statistics-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: 15px;
}

.stat-item {
  text-align: center;
  padding: 15px;
  background-color: white;
  border-radius: 6px;
  border: 1px solid #dcdfe6;
  transition: all 0.3s;
}

.stat-item:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.stat-label {
  font-size: 12px;
  color: #909399;
  margin-bottom: 8px;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.stat-value {
  font-size: 20px;
  font-weight: bold;
  color: #303133;
}

.stat-value.error {
  color: #f56c6c;
}

.stat-value.success {
  color: #67c23a;
}

.note-actions {
  display: flex;
  gap: 10px;
  justify-content: flex-end;
  margin-top: 10px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .statistics-grid {
    grid-template-columns: repeat(2, 1fr);
  }

  .detail-header .question-meta {
    justify-content: flex-start;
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