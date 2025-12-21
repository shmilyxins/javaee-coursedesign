<template>
	<div class="score-analysis-container">
		<h1 class="page-title">成绩分析</h1>
		<el-card class="main-card">
			<div class="analysis-tabs">
				<el-tabs v-model="activeTab" @tab-change="handleTabChange">
					<el-tab-pane label="考试记录" name="examRecord">
						<div class="filter-bar">
							<el-select v-model="selectedExamType" placeholder="考试类型" clearable @change="filterExamRecords">
								<el-option label="正式考试" :value="1"></el-option>
								<el-option label="模拟考试" :value="2"></el-option>
								<el-option label="章节练习" :value="3"></el-option>
							</el-select>
							<el-button @click="resetFilter" class="reset-btn">重置筛选</el-button>
						</div>
						
						<el-table 
							:data="filteredExamRecords" 
							border 
							style="width: 100%"
							:header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
							empty-text="暂无考试记录"
						>
							<el-table-column label="试卷名称" prop="paperName" align="center" />
							<el-table-column label="考试类型" align="center" width="120">
								<template #default="scope">
									<span v-if="scope.row.examType === 1">正式考试</span>
									<span v-else-if="scope.row.examType === 2">模拟考试</span>
									<span v-else-if="scope.row.examType === 3">章节练习</span>
								</template>
							</el-table-column>
							<el-table-column label="总分" prop="totalScore" align="center" width="80" />
							<el-table-column label="得分" prop="userScore" align="center" width="80" />
							<el-table-column label="正确题数" prop="correctCount" align="center" width="100" />
							<el-table-column label="总题数" prop="questionCount" align="center" width="100" />
							<el-table-column label="用时(秒)" prop="timeUsed" align="center" width="100" />
							<el-table-column label="考试时间" align="center" width="180">
								<template #default="scope">
									{{new Date(scope.row.createTime).toLocaleString('zh-CN')}}
								</template>
							</el-table-column>
							<el-table-column label="状态" align="center" width="100">
								<template #default="scope">
									<span v-if="scope.row.status === 0">进行中</span>
									<span v-else-if="scope.row.status === 1">已完成</span>
								</template>
							</el-table-column>
						</el-table>
						
						<el-pagination
							background
							layout="prev, pager, next, sizes, total"
							:total="total"
							:page-size="pageSize"
							:current-page="currentPage"
							@size-change="handleSizeChange"
							@current-change="handleCurrentChange"
							class="pagination"
						/>
					</el-tab-pane>
					
					<el-tab-pane label="成绩趋势" name="scoreTrend">
						<div ref="scoreChart" class="chart-container"></div>
					</el-tab-pane>
					
					<el-tab-pane label="学科分析" name="subjectAnalysis">
						<div ref="subjectChart" class="chart-container"></div>
					</el-tab-pane>
				</el-tabs>
			</div>
		</el-card>
	</div>
</template>

<script setup>
	import { ref, onMounted, nextTick } from 'vue'
	import request from '../api/request.js'
	import { ElMessage } from 'element-plus'
	import * as echarts from 'echarts'
	
	onMounted(() => {
		getExamRecords()
	})
	
	const activeTab = ref('examRecord')
	const examRecords = ref([])
	const filteredExamRecords = ref([])
	const selectedExamType = ref('')
	const total = ref(0)
	const pageSize = ref(10)
	const currentPage = ref(1)
	
	// 获取考试记录
	function getExamRecords() {
		const userId = localStorage.getItem('userId') || 1 // 默认用户ID为1
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/examRecord/findExamRecordsByUserId',
			params: {
				userId: userId
			}
		}).then(res => {
			examRecords.value = res.data.data || []
			filteredExamRecords.value = [...examRecords.value]
			total.value = filteredExamRecords.value.length
			
			// 初始化图表
			nextTick(() => {
				initCharts()
			})
		}).catch(err => {
			ElMessage.error('获取考试记录失败')
			console.error(err)
		})
	}
	
	// 筛选考试记录
	function filterExamRecords() {
		filteredExamRecords.value = examRecords.value.filter(item => {
			return selectedExamType.value ? item.examType === selectedExamType.value : true
		})
		total.value = filteredExamRecords.value.length
	}
	
	// 重置筛选
	function resetFilter() {
		selectedExamType.value = ''
		filteredExamRecords.value = [...examRecords.value]
		total.value = filteredExamRecords.value.length
	}
	
	// 分页相关方法
	function handleCurrentChange(page){
		currentPage.value = page
	}
	
	function handleSizeChange(size) {
		pageSize.value = size
		currentPage.value = 1
	}
	
	// Tab切换处理
	function handleTabChange(tab) {
		activeTab.value = tab
		if (tab === 'scoreTrend' || tab === 'subjectAnalysis') {
			nextTick(() => {
				initCharts()
			})
		}
	}
	
	// 图表容器引用
	const scoreChart = ref(null)
	const subjectChart = ref(null)
	
	// 初始化图表
	function initCharts() {
		if (activeTab.value === 'scoreTrend') {
			initScoreTrendChart()
		} else if (activeTab.value === 'subjectAnalysis') {
			initSubjectAnalysisChart()
		}
	}
	
	// 初始化成绩趋势图
	function initScoreTrendChart() {
		if (!scoreChart.value) return
		
		const chart = echarts.init(scoreChart.value)
		
		// 准备数据
		const recentRecords = [...examRecords.value].slice(0, 10).reverse() // 最近10次考试
		const dates = recentRecords.map(record => {
			return new Date(record.createTime).toLocaleDateString('zh-CN')
		})
		const scores = recentRecords.map(record => record.userScore)
		
		const option = {
			title: {
				text: '成绩趋势图'
			},
			tooltip: {
				trigger: 'axis'
			},
			xAxis: {
				type: 'category',
				data: dates
			},
			yAxis: {
				type: 'value',
				min: 0,
				max: 100
			},
			series: [{
				data: scores,
				type: 'line',
				smooth: true,
				markLine: {
					data: [
						{type: 'average', name: '平均值'}
					]
				}
			}]
		}
		
		chart.setOption(option)
		
		// 监听窗口大小变化
		window.addEventListener('resize', () => {
			chart.resize()
		})
	}
	
	// 初始化学科分析图
	function initSubjectAnalysisChart() {
		if (!subjectChart.value) return
		
		const chart = echarts.init(subjectChart.value)
		
		// 统计各学科的平均分
		const subjectScores = {}
		const subjectCounts = {}
		
		examRecords.value.forEach(record => {
			const subject = record.paperName || '未知学科'
			if (!subjectScores[subject]) {
				subjectScores[subject] = 0
				subjectCounts[subject] = 0
			}
			subjectScores[subject] += record.userScore
			subjectCounts[subject] += 1
		})
		
		const subjects = Object.keys(subjectScores)
		const averages = subjects.map(subject => {
			return Math.round(subjectScores[subject] / subjectCounts[subject])
		})
		
		const option = {
			title: {
				text: '学科成绩分析'
			},
			tooltip: {},
			xAxis: {
				type: 'category',
				data: subjects
			},
			yAxis: {
				type: 'value',
				min: 0,
				max: 100
			},
			series: [{
				type: 'bar',
				data: averages,
				label: {
					show: true,
					position: 'top'
				}
			}]
		}
		
		chart.setOption(option)
		
		// 监听窗口大小变化
		window.addEventListener('resize', () => {
			chart.resize()
		})
	}
</script>

<style scoped>
.score-analysis-container {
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
  border-radius: 6px;
  overflow: hidden;
}

.filter-bar {
  display: flex;
  align-items: center;
  padding: 15px 20px;
  background-color: #fff;
  border-bottom: 1px solid #f0f0f0;
  gap: 15px;
  flex-wrap: wrap;
}

.reset-btn {
  padding: 8px 16px;
}

.pagination {
  margin-top: 20px;
  text-align: center;
  padding: 10px 0;
}

.chart-container {
  width: 100%;
  height: 500px;
  padding: 20px;
}
</style>