<template>
	<div class="admin-dashboard-container" v-loading="loading">
		<h1 class="page-title">系统数据监控看板</h1>
		<div class="dashboard-grid">
			<!-- 数据概览卡片 -->
			<el-card class="data-card">
				<div class="card-header">
					<el-icon class="card-icon"><User /></el-icon>
					<h3>用户统计</h3>
				</div>
				<div class="card-content">
					<div class="data-value">{{ userCount }}</div>
					<div class="data-label">总用户数</div>
				</div>
			</el-card>

			<el-card class="data-card">
				<div class="card-header">
					<el-icon class="card-icon"><Document /></el-icon>
					<h3>题库统计</h3>
				</div>
				<div class="card-content">
					<div class="data-value">{{ questionCount }}</div>
					<div class="data-label">题目总数</div>
				</div>
			</el-card>

			<el-card class="data-card">
				<div class="card-header">
					<el-icon class="card-icon"><Tickets /></el-icon>
					<h3>考试统计</h3>
				</div>
				<div class="card-content">
					<div class="data-value">{{ examCount }}</div>
					<div class="data-label">考试总场次</div>
				</div>
			</el-card>

			<el-card class="data-card">
				<div class="card-header">
					<el-icon class="card-icon"><TrendCharts /></el-icon>
					<h3>活跃度</h3>
				</div>
				<div class="card-content">
					<div class="data-value">{{ activeUsers }}</div>
					<div class="data-label">今日活跃用户</div>
				</div>
			</el-card>
		</div>
		
		<!-- 图表区域 -->
		<div class="charts-container">
			<el-row :gutter="20">
				<el-col :span="12">
					<el-card class="chart-card">
						<div ref="userGrowthChart" class="chart-wrapper"></div>
					</el-card>
				</el-col>
				<el-col :span="12">
					<el-card class="chart-card">
						<div ref="subjectDistributionChart" class="chart-wrapper"></div>
					</el-card>
				</el-col>
			</el-row>

			<el-row :gutter="20" style="margin-top: 20px;">
				<el-col :span="24">
					<el-card class="chart-card">
						<div ref="examTrendChart" class="chart-wrapper"></div>
					</el-card>
				</el-col>
			</el-row>

			<el-row :gutter="20" style="margin-top: 20px;">
				<el-col :span="24">
					<el-card class="chart-card">
						<div ref="scoreDistributionChart" class="chart-wrapper"></div>
					</el-card>
				</el-col>
			</el-row>
		</div>
		
		<!-- 最新动态 -->
		<el-card class="recent-activity-card">
			<h3>最新动态</h3>
			<el-table :data="recentActivities" style="width: 100%">
				<el-table-column prop="time" label="时间" width="160">
					<template #default="scope">
						{{ new Date(scope.row.time).toLocaleString('zh-CN') }}
					</template>
				</el-table-column>
				<el-table-column prop="user" label="用户" width="100" />
				<el-table-column prop="module" label="模块" width="120" />
				<el-table-column prop="action" label="操作" width="140" />
				<el-table-column prop="target" label="对象" width="120" />
				<el-table-column prop="description" label="描述" width="240" show-overflow-tooltip />
				<el-table-column prop="ip" label="IP地址" width="140" />
			</el-table>
		</el-card>
	</div>
</template>

<script setup>
	import { ref, onMounted, nextTick } from 'vue'
	import { ElMessage } from 'element-plus'
	import { User, Document, Tickets, TrendCharts } from '@element-plus/icons-vue'
	import * as echarts from 'echarts'
	import request from '../api/request.js'

	// 加载状态
	const loading = ref(false)

	// 数据统计
	const userCount = ref(0)
	const questionCount = ref(0)
	const examCount = ref(0)
	const activeUsers = ref(0)

	// 最新动态
	const recentActivities = ref([])

	onMounted(() => {
		loadDashboardData()
	})

	// 加载仪表板数据
	async function loadDashboardData() {
		loading.value = true
		try {
			// 获取所有仪表板数据
			const res = await request({
				method: 'get',
				url: 'http://127.0.0.1:8080/dashboard/getAllData'
			})

			if (res.data && res.data.data) {
				const data = res.data.data

				// 更新统计数据
				if (data.statistics) {
					userCount.value = data.statistics.userCount || 0
					questionCount.value = data.statistics.questionCount || 0
					examCount.value = data.statistics.examCount || 0
					activeUsers.value = data.statistics.activeUsers || 0
				}

				// 更新最新动态
				if (data.recentActivities && data.recentActivities.activities) {
					recentActivities.value = data.recentActivities.activities
				}

				// 等待DOM更新后初始化图表
				nextTick(() => {
					initCharts(data)
				})
			}
		} catch (err) {
			ElMessage.error('获取数据失败: ' + (err.message || '未知错误'))
			console.error('获取仪表板数据失败:', err)
			// 失败时使用模拟数据初始化图表
			nextTick(() => {
				initCharts(null)
			})
		} finally {
			loading.value = false
		}
	}
	
	// 图表容器引用
	const userGrowthChart = ref(null)
	const subjectDistributionChart = ref(null)
	const examTrendChart = ref(null)
	const scoreDistributionChart = ref(null)

	// 初始化图表
	function initCharts(data) {
		initUserGrowthChart(data?.userGrowth)
		initSubjectDistributionChart(data?.subjectDistribution)
		initExamTrendChart(data?.examTrend)
		initScoreDistributionChart(data?.scoreDistribution)
	}

	// 初始化用户增长图表
	function initUserGrowthChart(userGrowthData) {
		if (!userGrowthChart.value) return

		const chart = echarts.init(userGrowthChart.value)

		// 使用后端数据或默认数据
		let months = ['1月', '2月', '3月', '4月', '5月', '6月']
		let userCounts = [10, 25, 40, 60, 85, 128]

		if (userGrowthData) {
			months = userGrowthData.months || months
			userCounts = userGrowthData.userCounts || userCounts
		}

		const option = {
			title: {
				text: '用户增长趋势'
			},
			tooltip: {
				trigger: 'axis'
			},
			xAxis: {
				type: 'category',
				data: months
			},
			yAxis: {
				type: 'value'
			},
			series: [{
				data: userCounts,
				type: 'line',
				smooth: true
			}]
		}

		chart.setOption(option)
	}

	// 初始化学科分布图表
	function initSubjectDistributionChart(distributionData) {
		if (!subjectDistributionChart.value) return

		const chart = echarts.init(subjectDistributionChart.value)

		// 使用后端数据或默认数据
		let pieData = [
			{ value: 200, name: '中药学' },
			{ value: 150, name: '方剂学' },
			{ value: 100, name: '中医基础理论' },
			{ value: 80, name: '诊断学' },
			{ value: 30, name: '其他' }
		]

		if (distributionData && distributionData.subjects && distributionData.counts) {
			pieData = distributionData.subjects.map((subject, index) => ({
				value: distributionData.counts[index] || 0,
				name: subject
			}))
		}

		const option = {
			title: {
				text: '题目学科分布'
			},
			tooltip: {
				trigger: 'item'
			},
			legend: {
				top: 'bottom'
			},
			series: [
				{
					type: 'pie',
					radius: ['40%', '70%'],
					avoidLabelOverlap: false,
					itemStyle: {
						borderRadius: 10,
						borderColor: '#fff',
						borderWidth: 2
					},
					label: {
						show: false,
						position: 'center'
					},
					emphasis: {
						label: {
							show: true,
							fontSize: '18',
							fontWeight: 'bold'
						}
					},
					labelLine: {
						show: false
					},
					data: pieData
				}
			]
		}

		chart.setOption(option)
	}

	// 初始化考试趋势图表
	function initExamTrendChart(trendData) {
		if (!examTrendChart.value) return

		const chart = echarts.init(examTrendChart.value)

		// 使用后端数据或默认数据
		let dates = ['周一', '周二', '周三', '周四', '周五', '周六', '周日']
		let examCounts = [12, 15, 8, 10, 18, 22, 15]

		if (trendData) {
			dates = trendData.dates || dates
			examCounts = trendData.examCounts || examCounts
		}

		const option = {
			title: {
				text: '考试场次趋势'
			},
			tooltip: {
				trigger: 'axis'
			},
			xAxis: {
				type: 'category',
				data: dates
			},
			yAxis: {
				type: 'value'
			},
			series: [{
				data: examCounts,
				type: 'bar'
			}]
		}

		chart.setOption(option)
	}

	// 初始化成绩分布图表
	function initScoreDistributionChart(scoreData) {
		if (!scoreDistributionChart.value) return

		const chart = echarts.init(scoreDistributionChart.value)

		// 使用后端数据或默认数据
		let examNames = ['期中考试', '期末考试', '模拟测试']
		let failCount = [2, 3, 1]
		let passCount = [5, 4, 3]
		let mediumCount = [8, 6, 5]
		let goodCount = [4, 5, 4]
		let excellentCount = [3, 4, 2]

		if (scoreData) {
			examNames = scoreData.examNames || examNames
			failCount = scoreData.failCount || failCount
			passCount = scoreData.passCount || passCount
			mediumCount = scoreData.mediumCount || mediumCount
			goodCount = scoreData.goodCount || goodCount
			excellentCount = scoreData.excellentCount || excellentCount
		}

		const option = {
			title: {
				text: '成绩分布'
			},
			tooltip: {
				trigger: 'axis',
				axisPointer: {
					type: 'shadow'
				}
			},
			legend: {
				data: ['不及格', '及格', '中等', '良好', '优秀'],
				top: 'bottom'
			},
			grid: {
				left: '3%',
				right: '4%',
				bottom: '15%',
				containLabel: true
			},
			xAxis: {
				type: 'category',
				data: examNames
			},
			yAxis: {
				type: 'value',
				name: '人数'
			},
			series: [
				{
					name: '不及格',
					type: 'bar',
					stack: 'total',
					data: failCount,
					itemStyle: { color: '#f56c6c' }
				},
				{
					name: '及格',
					type: 'bar',
					stack: 'total',
					data: passCount,
					itemStyle: { color: '#e6a23c' }
				},
				{
					name: '中等',
					type: 'bar',
					stack: 'total',
					data: mediumCount,
					itemStyle: { color: '#409eff' }
				},
				{
					name: '良好',
					type: 'bar',
					stack: 'total',
					data: goodCount,
					itemStyle: { color: '#67c23a' }
				},
				{
					name: '优秀',
					type: 'bar',
					stack: 'total',
					data: excellentCount,
					itemStyle: { color: '#909399' }
				}
			]
		}

		chart.setOption(option)
	}
</script>

<style scoped>
.admin-dashboard-container {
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

.dashboard-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 20px;
  margin-bottom: 30px;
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
  color: #409eff;
  margin-right: 10px;
}

.card-header h3 {
  margin: 0;
  color: #333;
}

.card-content {
  text-align: center;
}

.data-value {
  font-size: 32px;
  font-weight: bold;
  color: #409eff;
  margin-bottom: 5px;
}

.data-label {
  color: #666;
  font-size: 14px;
}

.charts-container {
  margin-bottom: 30px;
}

.chart-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
}

.chart-wrapper {
  width: 100%;
  height: 300px;
}

.recent-activity-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
}

.recent-activity-card h3 {
  margin: 0 0 20px 0;
  color: #333;
}
</style>