<template>
	<div class="practice-exam-container">
		<h1 class="page-title">模拟练习</h1>
		<el-card class="main-card">
			<div class="exam-mode-selector">
				<h3>选择练习模式</h3>
				<div class="mode-options">
					<el-card
						class="mode-card"
						:class="{ 'active': selectedMode === 'simulation' }"
						@click="selectMode('simulation')"
					>
						<div class="mode-content">
							<el-icon class="mode-icon"><Document /></el-icon>
							<h4>模拟考试</h4>
							<p>全真模拟正式考试环境，检验学习成果</p>
						</div>
					</el-card>

					<el-card
						class="mode-card"
						:class="{ 'active': selectedMode === 'chapter' }"
						@click="selectMode('chapter')"
					>
						<div class="mode-content">
							<el-icon class="mode-icon"><Collection /></el-icon>
							<h4>章节练习</h4>
							<p>按章节知识点进行专项练习，巩固基础</p>
						</div>
					</el-card>
				</div>
			</div>

			<div v-if="selectedMode === 'simulation'" class="simulation-exam">
				<h3>模拟考试设置</h3>

				<!-- 基本信息卡片 -->
				<div class="card-grid">
					<el-card class="setting-card" shadow="hover">
						<template #header>
							<div class="card-header">
								<el-icon class="header-icon"><Edit /></el-icon>
								<span>基本信息</span>
							</div>
						</template>
						<el-form :model="simulationForm" label-width="100px" class="compact-form">
							<el-form-item label="试卷名称">
								<el-input v-model="simulationForm.paperName" placeholder="请输入试卷名称" />
							</el-form-item>
							<div class="form-row">
								<el-form-item label="考试时长">
									<el-input-number
										v-model="simulationForm.totalTime"
										:min="10"
										:max="180"
										:step="10"
										placeholder="分钟"
									/>
									<span class="unit">分钟</span>
								</el-form-item>
								<el-form-item label="考试总分">
									<el-input-number
										v-model="simulationForm.targetTotalScore"
										:min="60"
										:max="200"
										:step="10"
										placeholder="分数"
									/>
									<span class="unit">分</span>
								</el-form-item>
							</div>
							<el-form-item label="试卷难度">
								<el-radio-group v-model="simulationForm.difficulty">
									<el-radio :label="1" class="difficulty-radio easy">简单</el-radio>
									<el-radio :label="2" class="difficulty-radio medium">中等</el-radio>
									<el-radio :label="3" class="difficulty-radio hard">困难</el-radio>
								</el-radio-group>
							</el-form-item>
						</el-form>
					</el-card>

					<!-- 学科范围卡片 -->
					<el-card class="setting-card" shadow="hover">
						<template #header>
							<div class="card-header">
								<el-icon class="header-icon"><Reading /></el-icon>
								<span>学科范围</span>
							</div>
						</template>
						<div class="subject-selector">
							<el-select
								v-model="simulationForm.subjects"
								multiple
								placeholder="请选择学科范围"
								style="width: 100%"
							>
								<el-option label="中药学" value="中药学">
									<div class="option-item">
										<el-icon><Notebook /></el-icon>
										<span>中药学</span>
									</div>
								</el-option>
								<el-option label="方剂学" value="方剂学">
									<div class="option-item">
										<el-icon><Notebook /></el-icon>
										<span>方剂学</span>
									</div>
								</el-option>
								<el-option label="中医基础理论" value="中医基础理论">
									<div class="option-item">
										<el-icon><Notebook /></el-icon>
										<span>中医基础理论</span>
									</div>
								</el-option>
								<el-option label="诊断学" value="诊断学">
									<div class="option-item">
										<el-icon><Notebook /></el-icon>
										<span>诊断学</span>
									</div>
								</el-option>
								<el-option label="针灸学" value="针灸学">
									<div class="option-item">
										<el-icon><Notebook /></el-icon>
										<span>针灸学</span>
									</div>
								</el-option>
							</el-select>
						</div>
						<div class="selected-subjects" v-if="simulationForm.subjects.length > 0">
							<el-tag
								v-for="subject in simulationForm.subjects"
								:key="subject"
								closable
								@close="removeSubject(subject)"
								class="subject-tag"
							>
								{{ subject }}
							</el-tag>
						</div>
					</el-card>
				</div>

				<!-- 题目设置卡片 -->
				<el-card class="question-setting-card" shadow="hover">
					<template #header>
						<div class="card-header">
							<el-icon class="header-icon"><List /></el-icon>
							<span>题目数量设置</span>
						</div>
					</template>
					<div class="question-types">
						<div class="question-type-card">
							<div class="type-header">
								<div class="type-title">
									<el-icon class="type-icon single"><CircleCheck /></el-icon>
									<span class="type-name">单选题</span>
								</div>
								<span class="type-total">{{ simulationForm.singleChoiceCount * simulationForm.singleChoiceScore }}分</span>
							</div>
							<div class="type-config">
								<el-input-number
									v-model="simulationForm.singleChoiceCount"
									:min="0"
									:max="100"
									controls-position="right"
									class="question-input"
								/>
								<span class="multiply">×</span>
								<el-input-number
									v-model="simulationForm.singleChoiceScore"
									:min="1"
									:max="50"
									controls-position="right"
									class="score-input"
								/>
							</div>
						</div>

						<div class="question-type-card">
							<div class="type-header">
								<div class="type-title">
									<el-icon class="type-icon multiple"><Select /></el-icon>
									<span class="type-name">多选题</span>
								</div>
								<span class="type-total">{{ simulationForm.multipleChoiceCount * simulationForm.multipleChoiceScore }}分</span>
							</div>
							<div class="type-config">
								<el-input-number
									v-model="simulationForm.multipleChoiceCount"
									:min="0"
									:max="100"
									controls-position="right"
									class="question-input"
								/>
								<span class="multiply">×</span>
								<el-input-number
									v-model="simulationForm.multipleChoiceScore"
									:min="1"
									:max="50"
									controls-position="right"
									class="score-input"
								/>
							</div>
						</div>

						<div class="question-type-card">
							<div class="type-header">
								<div class="type-title">
									<el-icon class="type-icon judge"><CircleClose /></el-icon>
									<span class="type-name">判断题</span>
								</div>
								<span class="type-total">{{ simulationForm.judgeCount * simulationForm.judgeScore }}分</span>
							</div>
							<div class="type-config">
								<el-input-number
									v-model="simulationForm.judgeCount"
									:min="0"
									:max="100"
									controls-position="right"
									class="question-input"
								/>
								<span class="multiply">×</span>
								<el-input-number
									v-model="simulationForm.judgeScore"
									:min="1"
									:max="50"
									controls-position="right"
									class="score-input"
								/>
							</div>
						</div>
					</div>
				</el-card>

				<!-- 统计信息卡片 -->
				<div class="card-grid">
					<el-card class="stat-card" shadow="hover">
						<div class="stat-content">
							<el-icon class="stat-icon questions"><Document /></el-icon>
							<div class="stat-info">
								<span class="stat-label">总题目数</span>
								<span class="stat-value">{{ totalQuestions }}</span>
								<span class="stat-unit">题</span>
							</div>
						</div>
					</el-card>

					<el-card class="stat-card" shadow="hover">
						<div class="stat-content">
							<el-icon class="stat-icon score"><Trophy /></el-icon>
							<div class="stat-info">
								<span class="stat-label">预计总分</span>
								<span class="stat-value">{{ totalScore }}</span>
								<span class="stat-unit">分</span>
							</div>
						</div>
					</el-card>
				</div>

				<!-- 操作按钮 -->
				<div class="form-actions">
					<el-button type="primary" size="large" @click="startSimulationExam">
						<el-icon><Clock /></el-icon> 开始考试
					</el-button>
					<el-button size="large" @click="resetSimulationForm">
						<el-icon><RefreshLeft /></el-icon> 重置
					</el-button>
				</div>
			</div>

			<div v-if="selectedMode === 'chapter'" class="chapter-practice">
				<h3>章节练习设置</h3>

				<!-- 学科范围卡片 -->
				<el-card class="setting-card" shadow="hover">
					<template #header>
						<div class="card-header">
							<el-icon class="header-icon"><Reading /></el-icon>
							<span>学科范围</span>
						</div>
					</template>
					<div class="subject-selector">
						<el-select
							v-model="chapterForm.subjects"
							multiple
							placeholder="请选择学科范围"
							style="width: 100%"
						>
							<el-option label="中药学" value="中药学">
								<div class="option-item">
									<el-icon><Notebook /></el-icon>
									<span>中药学</span>
								</div>
							</el-option>
							<el-option label="方剂学" value="方剂学">
								<div class="option-item">
									<el-icon><Notebook /></el-icon>
									<span>方剂学</span>
								</div>
							</el-option>
							<el-option label="针灸学" value="针灸学">
								<div class="option-item">
									<el-icon><Notebook /></el-icon>
									<span>针灸学</span>
								</div>
							</el-option>
							<el-option label="推拿学" value="推拿学">
								<div class="option-item">
									<el-icon><Notebook /></el-icon>
									<span>推拿学</span>
								</div>
							</el-option>
							<el-option label="中医基础理论" value="中医基础理论">
								<div class="option-item">
									<el-icon><Notebook /></el-icon>
									<span>中医基础理论</span>
								</div>
							</el-option>
						</el-select>
					</div>
					<div class="selected-subjects" v-if="chapterForm.subjects.length > 0">
						<el-tag
							v-for="subject in chapterForm.subjects"
							:key="subject"
							closable
							@close="removeChapterSubject(subject)"
							class="subject-tag"
						>
							{{ subject }}
						</el-tag>
					</div>
				</el-card>

				<!-- 题目设置卡片 -->
				<el-card class="question-setting-card" shadow="hover">
					<template #header>
						<div class="card-header">
							<el-icon class="header-icon"><List /></el-icon>
							<span>题目数量设置</span>
						</div>
					</template>
					<div class="question-types">
						<div class="question-type-card">
							<div class="type-header">
								<div class="type-title">
									<el-icon class="type-icon single"><CircleCheck /></el-icon>
									<span class="type-name">单选题</span>
								</div>
								<span class="type-count">{{ chapterForm.singleChoiceCount }}题</span>
							</div>
							<div class="type-config">
								<el-input-number
									v-model="chapterForm.singleChoiceCount"
									:min="0"
									:max="100"
									controls-position="right"
									class="question-input-full"
								/>
							</div>
						</div>

						<div class="question-type-card">
							<div class="type-header">
								<div class="type-title">
									<el-icon class="type-icon multiple"><Select /></el-icon>
									<span class="type-name">多选题</span>
								</div>
								<span class="type-count">{{ chapterForm.multipleChoiceCount }}题</span>
							</div>
							<div class="type-config">
								<el-input-number
									v-model="chapterForm.multipleChoiceCount"
									:min="0"
									:max="100"
									controls-position="right"
									class="question-input-full"
								/>
							</div>
						</div>

						<div class="question-type-card">
							<div class="type-header">
								<div class="type-title">
									<el-icon class="type-icon judge"><CircleClose /></el-icon>
									<span class="type-name">判断题</span>
								</div>
								<span class="type-count">{{ chapterForm.judgeCount }}题</span>
							</div>
							<div class="type-config">
								<el-input-number
									v-model="chapterForm.judgeCount"
									:min="0"
									:max="100"
									controls-position="right"
									class="question-input-full"
								/>
							</div>
						</div>
					</div>
				</el-card>

				<!-- 操作按钮 -->
				<div class="form-actions">
					<el-button type="primary" size="large" @click="startChapterPractice">
						<el-icon><Edit /></el-icon> 开始练习
					</el-button>
					<el-button size="large" @click="resetChapterForm">
						<el-icon><RefreshLeft /></el-icon> 重置
					</el-button>
				</div>
			</div>
		</el-card>
	</div>
</template>

<script setup>
	import { ref, reactive, computed, onMounted } from 'vue'
	import { useRouter } from 'vue-router'
	import { ElMessage, ElLoading, ElMessageBox } from 'element-plus'
	import {
		Document, Collection, Edit, Reading, List, CircleCheck, Select,
		CircleClose, Trophy, Clock, RefreshLeft, Notebook
	} from '@element-plus/icons-vue'
	import request from '../api/request.js'

	const router = useRouter()
	const selectedMode = ref('')

	// 检查是否有未完成的模拟考试
	onMounted(async () => {
		const savedExamId = localStorage.getItem('currentPracticeExamId')
		if (savedExamId) {
			try {
				// 检查该考试记录是否仍然有效（未完成）
				const resumeRes = await request({
					method: 'get',
					url: 'http://127.0.0.1:8080/onlineExam/getExamResumeInfo',
					params: {
						examRecordId: savedExamId
					}
				})

				if (resumeRes.data.code === 0 && resumeRes.data.data) {
					const resumeInfo = resumeRes.data.data
					// 如果考试未完成且可以恢复，询问用户
					if (resumeInfo.canResume && resumeInfo.examRecord && resumeInfo.examRecord.status === 0) {
						try {
							await ElMessageBox.confirm(
								'检测到您有未完成的模拟考试，是否继续？',
								'继续模拟考试',
								{
									confirmButtonText: '继续考试',
									cancelButtonText: '开始新考试',
									type: 'info'
								}
							)
							// 用户选择继续，跳转到考试页面
							router.push(`/user/practiceExam/${savedExamId}`)
							return
						} catch {
							// 用户选择开始新考试，清除保存的ID
							localStorage.removeItem('currentPracticeExamId')
							ElMessage.info('您可以开始新的模拟考试')
						}
					} else {
						// 考试已完成或无法恢复，清除保存的ID
						localStorage.removeItem('currentPracticeExamId')
					}
				}
			} catch (error) {
				console.log('检查保存的考试记录失败:', error)
				localStorage.removeItem('currentPracticeExamId')
			}
		}
	})

	const simulationForm = reactive({
		paperName: '模拟考试',
		totalTime: 60,
		targetTotalScore: 100,
		difficulty: 2,
		subjects: [],
		singleChoiceCount: 10,
		singleChoiceScore: 2,
		multipleChoiceCount: 5,
		multipleChoiceScore: 4,
		judgeCount: 5,
		judgeScore: 2
	})

	const chapterForm = reactive({
		subjects: [],
		singleChoiceCount: 10,
		multipleChoiceCount: 5,
		judgeCount: 5
	})

	// 计算总题目数
	const totalQuestions = computed(() => {
		return (simulationForm.singleChoiceCount || 0) +
		       (simulationForm.multipleChoiceCount || 0) +
		       (simulationForm.judgeCount || 0)
	})

	// 计算预计总分
	const totalScore = computed(() => {
		return (simulationForm.singleChoiceCount * simulationForm.singleChoiceScore || 0) +
		       (simulationForm.multipleChoiceCount * simulationForm.multipleChoiceScore || 0) +
		       (simulationForm.judgeCount * simulationForm.judgeScore || 0)
	})

	// 选择练习模式
	function selectMode(mode) {
		selectedMode.value = mode
	}

	// 移除学科（模拟考试）
	function removeSubject(subject) {
		const index = simulationForm.subjects.indexOf(subject)
		if (index > -1) {
			simulationForm.subjects.splice(index, 1)
		}
	}

	// 移除学科（章节练习）
	function removeChapterSubject(subject) {
		const index = chapterForm.subjects.indexOf(subject)
		if (index > -1) {
			chapterForm.subjects.splice(index, 1)
		}
	}

	// 重置模拟考试表单
	function resetSimulationForm() {
		simulationForm.paperName = '模拟考试'
		simulationForm.totalTime = 60
		simulationForm.targetTotalScore = 100
		simulationForm.difficulty = 2
		simulationForm.subjects = []
		simulationForm.singleChoiceCount = 10
		simulationForm.singleChoiceScore = 2
		simulationForm.multipleChoiceCount = 5
		simulationForm.multipleChoiceScore = 4
		simulationForm.judgeCount = 5
		simulationForm.judgeScore = 2
	}

	// 重置章节练习表单
	function resetChapterForm() {
		chapterForm.subjects = []
		chapterForm.singleChoiceCount = 10
		chapterForm.multipleChoiceCount = 5
		chapterForm.judgeCount = 5
	}

	// 开始模拟考试
	async function startSimulationExam() {
		if (simulationForm.subjects.length === 0) {
			ElMessage.warning('请选择学科范围')
			return
		}

		// 验证题目数量
		if (totalQuestions.value === 0) {
			ElMessage.warning('请至少设置一种题型的数量')
			return
		}

		// 验证总分是否匹配
		if (totalScore.value !== simulationForm.targetTotalScore) {
			ElMessage.warning(`预计总分(${totalScore.value}分)与考试总分(${simulationForm.targetTotalScore}分)不相等，请调整题目数量或分值`)
			return
		}

		// 显示加载提示
		const loading = ElLoading.service({
			lock: true,
			text: '正在组卷中，请稍候...',
			background: 'rgba(0, 0, 0, 0.7)'
		})

		try {
			// 构建题目配置数据
			const questions = [
				{ type: 1, count: simulationForm.singleChoiceCount, score: simulationForm.singleChoiceScore },
				{ type: 2, count: simulationForm.multipleChoiceCount, score: simulationForm.multipleChoiceScore },
				{ type: 3, count: simulationForm.judgeCount, score: simulationForm.judgeScore }
			].filter(q => q.count > 0) // 只添加数量大于0的题型

			// 调用后端API开始模拟考试
			const response = await request({
				method: 'post',
				url: 'http://127.0.0.1:8080/onlineExam/startPracticeExam',
				data: {
					paperName: simulationForm.paperName,
					totalTime: simulationForm.totalTime,
					totalScore: simulationForm.targetTotalScore,
					difficulty: simulationForm.difficulty,
					subjects: simulationForm.subjects,
					questions: questions
				}
			})

			loading.close()

			if (response.data.code === 0) {
				const examRecordId = response.data.data.examRecordId
				const addedQuestionCount = response.data.data.addedQuestionCount

				ElMessage.success(`模拟考试创建成功！已添加${addedQuestionCount}道题目，即将开始考试...`)

				// 跳转到考试页面
				setTimeout(() => {
					router.push(`/user/practiceExam/${examRecordId}`)
				}, 1000)
			} else {
				ElMessage.error('创建模拟考试失败：' + response.data.msg)
			}
		} catch (error) {
			loading.close()
			console.error('创建模拟考试失败:', error)
			ElMessage.error('创建模拟考试失败，请重试')
		}
	}

	// 开始章节练习
	async function startChapterPractice() {
		if (chapterForm.subjects.length === 0) {
			ElMessage.warning('请选择学科范围')
			return
		}

		// 计算总题目数
		const totalQuestions = (chapterForm.singleChoiceCount || 0) +
		                      (chapterForm.multipleChoiceCount || 0) +
		                      (chapterForm.judgeCount || 0)

		if (totalQuestions === 0) {
			ElMessage.warning('请至少设置一种题型的数量')
			return
		}

		// 跳转到章节练习页面，传递配置参数
		const config = {
			subjects: chapterForm.subjects,
			singleChoiceCount: chapterForm.singleChoiceCount || 0,
			multipleChoiceCount: chapterForm.multipleChoiceCount || 0,
			judgeCount: chapterForm.judgeCount || 0
		}

		router.push({
			path: '/user/chapterPractice',
			query: {
				config: JSON.stringify(config)
			}
		})
	}
</script>

<style scoped>
.practice-exam-container {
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

.main-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.08);
  border-radius: 8px;
  overflow: hidden;
}

.exam-mode-selector {
  padding: 30px;
  border-bottom: 1px solid #f0f0f0;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.exam-mode-selector h3 {
  margin: 0 0 25px 0;
  color: #fff;
  font-size: 18px;
  text-align: center;
}

.mode-options {
  display: flex;
  gap: 30px;
  justify-content: center;
}

.mode-card {
  width: 280px;
  cursor: pointer;
  transition: all 0.3s;
  border: none;
  border-radius: 12px;
  background: rgba(255, 255, 255, 0.95);
}

.mode-card:hover {
  transform: translateY(-8px);
  box-shadow: 0 12px 24px rgba(0, 0, 0, 0.15);
}

.mode-card.active {
  border: 2px solid #fff;
  box-shadow: 0 8px 20px rgba(255, 255, 255, 0.3);
  background: #fff;
}

.mode-content {
  text-align: center;
  padding: 25px;
}

.mode-icon {
  font-size: 56px;
  color: #667eea;
  margin-bottom: 15px;
}

.mode-card h4 {
  margin: 0 0 10px 0;
  color: #333;
  font-size: 18px;
  font-weight: 600;
}

.mode-card p {
  margin: 0;
  color: #666;
  font-size: 14px;
  line-height: 1.6;
}

.simulation-exam, .chapter-practice {
  padding: 30px;
}

.simulation-exam h3, .chapter-practice h3 {
  margin: 0 0 25px 0;
  color: #333;
  font-size: 20px;
  font-weight: 600;
  display: flex;
  align-items: center;
  gap: 10px;
}

.simulation-exam h3::before {
  content: '';
  width: 4px;
  height: 24px;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border-radius: 2px;
}

/* 卡片网格布局 */
.card-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(350px, 1fr));
  gap: 20px;
  margin-bottom: 20px;
}

.setting-card {
  border-radius: 12px;
  border: none;
  transition: all 0.3s;
}

.setting-card:hover {
  box-shadow: 0 8px 20px rgba(102, 126, 234, 0.15);
}

.setting-card.full-width {
  grid-column: 1 / -1;
}

.card-header {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 16px;
  font-weight: 600;
  color: #333;
}

.header-icon {
  font-size: 18px;
  color: #667eea;
}

.compact-form {
  padding: 0;
}

.compact-form .el-form-item {
  margin-bottom: 18px;
}

.form-row {
  display: flex;
  gap: 30px;
}

.form-row .el-form-item {
  flex: 1;
  margin-bottom: 18px;
}

/* 难度单选框样式 */
.difficulty-radio {
  padding: 8px 16px;
  border-radius: 20px;
  transition: all 0.3s;
}

.difficulty-radio.easy {
  background: linear-gradient(135deg, #a8edea 0%, #fed6e3 100%);
}

.difficulty-radio.medium {
  background: linear-gradient(135deg, #ffecd2 0%, #fcb69f 100%);
}

.difficulty-radio.hard {
  background: linear-gradient(135deg, #ff9a9e 0%, #fecfef 100%);
}

/* 学科选择器 */
.subject-selector {
  margin-bottom: 15px;
}

.option-item {
  display: flex;
  align-items: center;
  gap: 8px;
}

.option-item .el-icon {
  color: #667eea;
}

.selected-subjects {
  display: flex;
  flex-wrap: wrap;
  gap: 10px;
}

.subject-tag {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border: none;
  color: #fff;
  padding: 8px 16px;
  border-radius: 20px;
  font-size: 14px;
}

/* 题目设置卡片 */
.question-setting-card {
  border-radius: 12px;
  border: none;
  margin-bottom: 20px;
}

.question-setting-card:hover {
  box-shadow: 0 8px 20px rgba(102, 126, 234, 0.15);
}

.question-types {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 20px;
}

.question-type-card {
  background: linear-gradient(135deg, #f5f7fa 0%, #e4e8f0 100%);
  border-radius: 12px;
  padding: 20px;
  border: 2px solid transparent;
  transition: all 0.3s;
}

.question-type-card:hover {
  border-color: #667eea;
  transform: translateY(-4px);
  box-shadow: 0 8px 16px rgba(102, 126, 234, 0.2);
}

.type-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 15px;
  padding-bottom: 12px;
  border-bottom: 1px solid rgba(0, 0, 0, 0.1);
}

.type-title {
  display: flex;
  align-items: center;
  gap: 10px;
}

.type-icon {
  font-size: 28px;
}

.type-icon.single {
  color: #67c23a;
}

.type-icon.multiple {
  color: #e6a23c;
}

.type-icon.judge {
  color: #f56c6c;
}

.type-name {
  font-size: 16px;
  font-weight: 600;
  color: #333;
}

.type-config {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
}

.question-input, .score-input {
  flex: 0 0 auto;
}

.question-input-full {
  width: 100%;
}

.multiply {
  font-size: 20px;
  color: #909399;
  margin: 0 5px;
}

.unit-label {
  color: #909399;
  font-size: 14px;
}

.type-total {
  padding: 6px 12px;
  background: #fff;
  border-radius: 20px;
  font-size: 14px;
  font-weight: 600;
  color: #667eea;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

.type-count {
  padding: 6px 12px;
  background: #fff;
  border-radius: 20px;
  font-size: 14px;
  font-weight: 600;
  color: #667eea;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
}

/* 统计卡片 */
.stat-card {
  border-radius: 12px;
  border: none;
  overflow: hidden;
  transition: all 0.3s;
}

.stat-card:hover {
  transform: translateY(-4px);
  box-shadow: 0 8px 20px rgba(0, 0, 0, 0.1);
}

.stat-content {
  display: flex;
  align-items: center;
  gap: 20px;
  padding: 10px;
}

.stat-icon {
  font-size: 48px;
  padding: 15px;
  border-radius: 12px;
}

.stat-icon.questions {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  color: #fff;
}

.stat-icon.score {
  background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
  color: #fff;
}

.stat-info {
  display: flex;
  flex-direction: column;
  gap: 5px;
}

.stat-label {
  font-size: 14px;
  color: #909399;
}

.stat-value {
  font-size: 32px;
  font-weight: 700;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  -webkit-background-clip: text;
  -webkit-text-fill-color: transparent;
  background-clip: text;
}

.stat-unit {
  font-size: 14px;
  color: #909399;
  margin-left: 5px;
}

/* 操作按钮 */
.form-actions {
  margin-top: 30px;
  text-align: center;
}

.form-actions .el-button {
  margin: 0 10px;
  padding: 14px 40px;
  border-radius: 24px;
  font-size: 16px;
  font-weight: 500;
}

.form-actions .el-button--primary {
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
  border: none;
}

.form-actions .el-button--primary:hover {
  background: linear-gradient(135deg, #5568d3 0%, #653a94 100%);
  transform: translateY(-2px);
  box-shadow: 0 6px 16px rgba(102, 126, 234, 0.4);
}

/* 响应式 */
@media (max-width: 768px) {
  .mode-options {
    flex-direction: column;
    align-items: center;
  }

  .mode-card {
    width: 100%;
    max-width: 300px;
  }

  .card-grid {
    grid-template-columns: 1fr;
  }

  .question-types {
    grid-template-columns: 1fr;
  }
}
</style>