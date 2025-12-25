<template>
	<div class="score-statistics-container">
		<h1 class="page-title">成绩统计</h1>
		<el-card class="main-card" v-loading="loading">
			<!-- 搜索条件区域 -->
			<div class="filter-bar">
				<div class="filter-left">
					<el-input v-model="searchUsername" placeholder="搜索用户名" clearable style="width: 180px" />
					<el-input v-model="searchExamName" placeholder="搜索考试名称" clearable style="width: 180px" />
					<el-input-number v-model="minScore" placeholder="最低分" :min="0" :max="100" controls-position="right" style="width: 120px" />
					<span>-</span>
					<el-input-number v-model="maxScore" placeholder="最高分" :min="0" :max="100" controls-position="right" style="width: 120px" />
					<el-button type="primary" @click="handleSearch">搜索</el-button>
					<el-button @click="handleReset">重置</el-button>
					<el-button type="success" @click="handleExport" :loading="exporting">批量导出</el-button>
				</div>
				<div class="filter-right">
					<span class="sort-label">按分数排序：</span>
					<el-radio-group v-model="sortOrder" @change="handleSearch">
						<el-radio-button label="desc">降序</el-radio-button>
						<el-radio-button label="asc">升序</el-radio-button>
						<el-radio-button label="">默认</el-radio-button>
					</el-radio-group>
				</div>
			</div>

			<!-- 数据表格 -->
			<el-table
				:data="tableData"
				border
				style="width: 100%"
				:header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
				empty-text="暂无数据"
			>
				<el-table-column label="序号" type="index" width="70" align="center" :index="indexMethod" />
				<el-table-column label="用户名" prop="username" align="center" width="130">
					<template #default="scope">
						{{ scope.row.username || '-' }}
					</template>
				</el-table-column>
				<el-table-column label="考试名称" prop="examName" align="center" min-width="200">
					<template #default="scope">
						{{ scope.row.examName || '-' }}
					</template>
				</el-table-column>
				<el-table-column label="得分" prop="score" align="center" width="100">
					<template #default="scope">
						<span v-if="scope.row.score !== null && scope.row.score !== undefined"
							:style="{ color: getScoreColor(scope.row.score), fontWeight: 'bold' }">
							{{ scope.row.score }}
						</span>
						<span v-else>-</span>
					</template>
				</el-table-column>
				<el-table-column label="考试时间" prop="createTime" align="center" width="170">
					<template #default="scope">
						{{ formatDate(scope.row.createTime) }}
					</template>
				</el-table-column>
			</el-table>

			<!-- 分页 -->
			<el-pagination
				background
				layout="prev, pager, next, sizes, total, jumper"
				:total="total"
				:page-size="pageSize"
				:current-page="currentPage"
				:page-sizes="[10, 20, 50, 100]"
				@size-change="handleSizeChange"
				@current-change="handleCurrentChange"
				class="pagination"
			/>
		</el-card>
	</div>
</template>

<script setup>
	import { ref, onMounted } from 'vue'
	import request from '../api/request.js'
	import { ElMessage } from 'element-plus'
	import * as XLSX from 'xlsx'

	const tableData = ref([])
	const loading = ref(false)
	const exporting = ref(false)
	const searchUsername = ref('')
	const searchExamName = ref('')
	const minScore = ref(null)
	const maxScore = ref(null)
	const sortOrder = ref('')
	const total = ref(0)
	const pageSize = ref(10)
	const currentPage = ref(1)

	// 存储原始数据
	const allData = ref([])

	// 用于缓存已获取的数据
	const userCache = ref(new Map())
	const examCache = ref(new Map())

	onMounted(() => {
		fetchAllScores()
	})

	// 获取所有成绩
	async function fetchAllScores() {
		loading.value = true
		try {
			const res = await request({
				method: 'get',
				url: 'http://127.0.0.1:8080/score/getAllScores'
			})

			if (res.data && res.data.data) {
				const scores = res.data.data
				// 丰富数据
				await enrichScoreData(scores)
				allData.value = scores
				applyFilter()
			}
		} catch (err) {
			ElMessage.error('获取数据失败: ' + (err.message || '未知错误'))
			console.error('获取成绩失败:', err)
		} finally {
			loading.value = false
		}
	}

	// 丰富成绩数据
	async function enrichScoreData(scores) {
		// 收集需要获取的用户ID和考试安排ID
		const userIds = [...new Set(scores.map(s => s.userId).filter(id => id))]
		const examIds = [...new Set(scores.map(s => s.examArrangementId).filter(id => id))]

		// 批量获取用户信息
		const uncachedUserIds = userIds.filter(id => !userCache.value.has(id))
		for (const userId of uncachedUserIds) {
			try {
				const userRes = await request({
					method: 'get',
					url: 'http://127.0.0.1:8080/findUserById',
					params: { id: userId }
				})
				if (userRes.data && userRes.data.data) {
					userCache.value.set(userId, userRes.data.data)
				}
			} catch (err) {
				console.error(`获取用户${userId}信息失败:`, err)
			}
		}

		// 批量获取考试安排信息
		const uncachedExamIds = examIds.filter(id => !examCache.value.has(id))
		for (const examId of uncachedExamIds) {
			try {
				const examRes = await request({
					method: 'get',
					url: 'http://127.0.0.1:8080/examArrangement/getExamArrangementById',
					params: { id: examId }
				})
				if (examRes.data && examRes.data.examArrangement) {
					examCache.value.set(examId, examRes.data.examArrangement)
				}
			} catch (err) {
				console.error(`获取考试安排${examId}信息失败:`, err)
			}
		}

		// 为每条记录附加信息
		scores.forEach(score => {
			// 添加用户名
			if (score.userId && userCache.value.has(score.userId)) {
				const user = userCache.value.get(score.userId)
				score.username = user.username || ''
			} else {
				score.username = ''
			}

			// 添加考试名称 - 优先使用后端返回的examArrangement数据
			if (score.examArrangement && score.examArrangement.name) {
				score.examName = score.examArrangement.name
			} else if (score.examArrangementId && examCache.value.has(score.examArrangementId)) {
				const exam = examCache.value.get(score.examArrangementId)
				score.examName = exam.name || ''
			} else {
				score.examName = ''
			}
		})
	}

	// 获取筛选后的数据（用于导出）
	function getFilteredData() {
		let filtered = [...allData.value]

		// 按用户名筛选
		if (searchUsername.value) {
			const keyword = searchUsername.value.toLowerCase().trim()
			filtered = filtered.filter(item =>
				item.username && item.username.toLowerCase().includes(keyword)
			)
		}

		// 按考试名称筛选
		if (searchExamName.value) {
			const keyword = searchExamName.value.toLowerCase().trim()
			filtered = filtered.filter(item =>
				item.examName && item.examName.toLowerCase().includes(keyword)
			)
		}

		// 按分数区间筛选
		if (minScore.value !== null && minScore.value !== '') {
			filtered = filtered.filter(item =>
				item.score !== null && item.score !== undefined && item.score >= minScore.value
			)
		}
		if (maxScore.value !== null && maxScore.value !== '') {
			filtered = filtered.filter(item =>
				item.score !== null && item.score !== undefined && item.score <= maxScore.value
			)
		}

		// 按分数排序
		if (sortOrder.value === 'asc') {
			filtered.sort((a, b) => {
				const scoreA = a.score ?? -1
				const scoreB = b.score ?? -1
				return scoreA - scoreB
			})
		} else if (sortOrder.value === 'desc') {
			filtered.sort((a, b) => {
				const scoreA = a.score ?? -1
				const scoreB = b.score ?? -1
				return scoreB - scoreA
			})
		}

		return filtered
	}

	// 应用筛选和排序
	function applyFilter() {
		const filtered = getFilteredData()
		total.value = filtered.length

		// 分页
		const start = (currentPage.value - 1) * pageSize.value
		const end = start + pageSize.value
		tableData.value = filtered.slice(start, end)
	}

	// 导出Excel
	async function handleExport() {
		exporting.value = true
		try {
			// 获取筛选后的所有数据（不分页）
			const exportData = getFilteredData()

			if (exportData.length === 0) {
				ElMessage.warning('暂无数据可导出')
				return
			}

			// 准备Excel数据
			const excelData = exportData.map((item, index) => ({
				'序号': index + 1,
				'用户名': item.username || '-',
				'考试名称': item.examName || '-',
				'得分': item.score ?? '-',
				'考试时间': formatDateForExport(item.createTime)
			}))

			// 创建工作表
			const ws = XLSX.utils.json_to_sheet(excelData)

			// 设置列宽
			ws['!cols'] = [
				{ wch: 8 },  // 序号
				{ wch: 15 }, // 用户名
				{ wch: 30 }, // 考试名称
				{ wch: 10 }, // 得分
				{ wch: 20 }  // 考试时间
			]

			// 创建工作簿
			const wb = XLSX.utils.book_new()
			XLSX.utils.book_append_sheet(wb, ws, '成绩统计')

			// 生成文件名
			const fileName = `成绩统计_${new Date().getTime()}.xlsx`

			// 导出文件
			XLSX.writeFile(wb, fileName)

			ElMessage.success(`成功导出 ${exportData.length} 条数据`)
		} catch (err) {
			ElMessage.error('导出失败: ' + (err.message || '未知错误'))
			console.error('导出失败:', err)
		} finally {
			exporting.value = false
		}
	}

	// 搜索
	function handleSearch() {
		currentPage.value = 1
		applyFilter()
	}

	// 重置
	function handleReset() {
		searchUsername.value = ''
		searchExamName.value = ''
		minScore.value = null
		maxScore.value = null
		sortOrder.value = ''
		currentPage.value = 1
		applyFilter()
	}

	// 分页变化
	function handleCurrentChange(page) {
		currentPage.value = page
		applyFilter()
	}

	function handleSizeChange(size) {
		pageSize.value = size
		currentPage.value = 1
		applyFilter()
	}

	// 序号计算
	function indexMethod(index) {
		return (currentPage.value - 1) * pageSize.value + index + 1
	}

	// 获取分数颜色
	function getScoreColor(score) {
		if (score >= 90) return '#67c23a' // 绿色
		if (score >= 80) return '#e6a23c' // 橙色
		if (score >= 60) return '#f56c6c' // 红色
		return '#909399' // 灰色
	}

	// 格式化日期
	function formatDate(dateStr) {
		if (!dateStr) return '-'
		try {
			const date = new Date(dateStr)
			if (isNaN(date.getTime())) return '-'
			return date.toLocaleString('zh-CN', {
				year: 'numeric',
				month: '2-digit',
				day: '2-digit',
				hour: '2-digit',
				minute: '2-digit'
			})
		} catch (e) {
			return '-'
		}
	}

	// 格式化日期用于导出
	function formatDateForExport(dateStr) {
		if (!dateStr) return '-'
		try {
			const date = new Date(dateStr)
			if (isNaN(date.getTime())) return '-'
			return date.toLocaleString('zh-CN').replace(/\//g, '-')
		} catch (e) {
			return '-'
		}
	}
</script>

<style scoped>
.score-statistics-container {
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
	justify-content: space-between;
	padding: 15px 20px;
	background-color: #fff;
	border-bottom: 1px solid #f0f0f0;
	gap: 15px;
	flex-wrap: wrap;
}

.filter-left {
	display: flex;
	align-items: center;
	gap: 10px;
	flex-wrap: wrap;
}

.filter-right {
	display: flex;
	align-items: center;
	gap: 10px;
}

.sort-label {
	font-size: 14px;
	color: #606266;
	font-weight: 500;
}

.pagination {
	margin-top: 20px;
	text-align: center;
	padding: 10px 0;
}
</style>
