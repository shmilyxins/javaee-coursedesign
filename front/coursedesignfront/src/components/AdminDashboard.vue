<template>
	<div class="admin-dashboard-container">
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
		</div>
		
		<!-- 最新动态 -->
		<el-card class="recent-activity-card">
			<h3>最新动态</h3>
			<el-table :data="recentActivities" style="width: 100%">
				<el-table-column prop="time" label="时间" width="180">
					<template #default="scope">
						{{ new Date(scope.row.time).toLocaleString('zh-CN') }}
					</template>
				</el-table-column>
				<el-table-column prop="user" label="用户" width="120" />
				<el-table-column prop="action" label="操作" />
				<el-table-column prop="target" label="对象" />
			</el-table>
		</el-card>
	</div>
</template>

<script setup>
	import { ref, onMounted, nextTick } from 'vue'
	import axios from 'axios'
	import { ElMessage } from 'element-plus'
	import { User, Document, Tickets, TrendCharts } from '@element-plus/icons-vue'
	import * as echarts from 'echarts'
	
	onMounted(() => {
		loadDashboardData()
	})
	
	// 数据统计
	const userCount = ref(128)
	const questionCount = ref(560)
	const examCount = ref(89)
	const activeUsers = ref(24)
	
	// 最新动态
	const recentActivities = ref([
		{
			time: new Date(),
			user: 'admin',
			action: '添加题目',
			target: '中药学-解表药章节'
		},
		{
			time: new Date(Date.now() - 3600000),
			user: 'teacher1',
			action: '创建试卷',
			target: '方剂学期末考试'
		},
		{
			time: new Date(Date.now() - 7200000),
			user: 'student5',
			action: '完成考试',
			target: '中药学基础测试'
		},
		{
			time: new Date(Date.now() - 10800000),
			user: 'admin',
			action: '添加用户',
			target: 'student6'
		}
	])
	
	// 加载仪表板数据
	function loadDashboardData() {
		// 这里可以调用后端接口获取真实数据
		// 暂时使用模拟数据
		
		nextTick(() => {
			initCharts()
		})
	}
	
	// 图表容器引用
	const userGrowthChart = ref(null)
	const subjectDistributionChart = ref(null)
	const examTrendChart = ref(null)
	
	// 初始化图表
	function initCharts() {
		initUserGrowthChart()
		initSubjectDistributionChart()
		initExamTrendChart()
	}
	
	// 初始化用户增长图表
	function initUserGrowthChart() {
		if (!userGrowthChart.value) return
		
		const chart = echarts.init(userGrowthChart.value)
		
		const option = {
			title: {
				text: '用户增长趋势'
			},
			tooltip: {
				trigger: 'axis'
			},
			xAxis: {
				type: 'category',
				data: ['1月', '2月', '3月', '4月', '5月', '6月']
			},
			yAxis: {
				type: 'value'
			},
			series: [{
				data: [10, 25, 40, 60, 85, 128],
				type: 'line',
				smooth: true
			}]
		}
		
		chart.setOption(option)
	}
	
	// 初始化学科分布图表
	function initSubjectDistributionChart() {
		if (!subjectDistributionChart.value) return
		
		const chart = echarts.init(subjectDistributionChart.value)
		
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
					data: [
						{ value: 200, name: '中药学' },
						{ value: 150, name: '方剂学' },
						{ value: 100, name: '中医基础理论' },
						{ value: 80, name: '诊断学' },
						{ value: 30, name: '其他' }
					]
				}
			]
		}
		
		chart.setOption(option)
	}
	
	// 初始化考试趋势图表
	function initExamTrendChart() {
		if (!examTrendChart.value) return
		
		const chart = echarts.init(examTrendChart.value)
		
		const option = {
			title: {
				text: '考试场次趋势'
			},
			tooltip: {
				trigger: 'axis'
			},
			xAxis: {
				type: 'category',
				data: ['周一', '周二', '周三', '周四', '周五', '周六', '周日']
			},
			yAxis: {
				type: 'value'
			},
			series: [{
				data: [12, 15, 8, 10, 18, 22, 15],
				type: 'bar'
			}]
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