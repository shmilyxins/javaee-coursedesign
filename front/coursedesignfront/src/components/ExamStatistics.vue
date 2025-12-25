<template>
	<div class="exam-statistics-container">
		<h1 class="page-title">考试统计</h1>
		<el-card class="main-card" v-loading="loading">
			<!-- 搜索条件区域 -->
			<div class="filter-section">
				<!-- 第一行：用户名、考试名称、考试类型 -->
				<div class="filter-row">
					<div class="filter-item">
						<label class="filter-label">用户名：</label>
						<el-input v-model="searchUsername" placeholder="请输入用户名" clearable style="width: 150px" />
					</div>
					<div class="filter-item">
						<label class="filter-label">考试名称：</label>
						<el-input v-model="searchExamName" placeholder="请输入考试名称" clearable style="width: 150px" />
					</div>
					<div class="filter-item">
						<label class="filter-label">考试类型：</label>
						<el-select v-model="searchExamType" placeholder="请选择" clearable style="width: 120px">
							<el-option label="正式考试" :value="1"></el-option>
							<el-option label="模拟考试" :value="2"></el-option>
							<el-option label="章节练习" :value="3"></el-option>
						</el-select>
					</div>
				</div>
				<!-- 第二行：试卷名称、得分区间、用时区间、搜索按钮等 -->
				<div class="filter-row">
					<div class="filter-item">
						<label class="filter-label">试卷名称：</label>
						<el-input v-model="searchPaperName" placeholder="请输入试卷名称" clearable style="width: 150px" />
					</div>
					<div class="filter-item">
						<label class="filter-label">得分区间：</label>
						<el-input-number v-model="minScore" placeholder="最低分" :min="0" controls-position="right" style="width: 100px" />
						<span>-</span>
						<el-input-number v-model="maxScore" placeholder="最高分" :min="0" controls-position="right" style="width: 100px" />
					</div>
					<div class="filter-item">
						<label class="filter-label">用时区间(秒)：</label>
						<el-input-number v-model="minTime" placeholder="最少" :min="0" controls-position="right" style="width: 100px" />
						<span>-</span>
						<el-input-number v-model="maxTime" placeholder="最多" :min="0" controls-position="right" style="width: 100px" />
					</div>
					<div class="filter-actions">
						<el-button type="primary" @click="handleSearch">
							<el-icon><Search /></el-icon> 搜索
						</el-button>
						<el-button @click="handleReset">
							<el-icon><RefreshLeft /></el-icon> 重置
						</el-button>
						<el-dropdown @command="handleExport" style="margin-left: 10px">
							<el-button type="primary">
								<el-icon><Download /></el-icon> 导出 <el-icon><ArrowDown /></el-icon>
							</el-button>
							<template #dropdown>
								<el-dropdown-menu>
									<el-dropdown-item command="excel">导出Excel</el-dropdown-item>
									<el-dropdown-item command="json">导出JSON</el-dropdown-item>
								</el-dropdown-menu>
							</template>
						</el-dropdown>
					</div>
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
				<el-table-column label="用户名" prop="username" align="center" width="120">
					<template #default="scope">
						{{ scope.row.username || '-' }}
					</template>
				</el-table-column>
				<el-table-column label="考试名称" prop="examName" align="center" width="150">
					<template #default="scope">
						{{ scope.row.examName || '-' }}
					</template>
				</el-table-column>
				<el-table-column label="考试类型" align="center" width="100">
					<template #default="scope">
						<el-tag v-if="scope.row.examType === 1" type="primary">正式考试</el-tag>
						<el-tag v-else-if="scope.row.examType === 2" type="success">模拟考试</el-tag>
						<el-tag v-else-if="scope.row.examType === 3" type="info">章节练习</el-tag>
						<span v-else>-</span>
					</template>
				</el-table-column>
				<el-table-column label="试卷名称" prop="paperName" align="center" min-width="150">
					<template #default="scope">
						{{ scope.row.paperName || '-' }}
					</template>
				</el-table-column>
				<el-table-column label="总分" prop="totalScore" align="center" width="80">
					<template #default="scope">
						{{ scope.row.totalScore ?? '-' }}
					</template>
				</el-table-column>
				<el-table-column label="得分" prop="userScore" align="center" width="80">
					<template #default="scope">
						<span v-if="scope.row.userScore !== null && scope.row.userScore !== undefined"
							:style="{ color: getScoreColor(scope.row.userScore, scope.row.totalScore), fontWeight: 'bold' }">
							{{ scope.row.userScore }}
						</span>
						<span v-else>-</span>
					</template>
				</el-table-column>
				<el-table-column label="正确数" prop="correctCount" align="center" width="80" />
				<el-table-column label="错误数" align="center" width="80">
					<template #default="scope">
						{{ getWrongCount(scope.row) }}
					</template>
				</el-table-column>
				<el-table-column label="用时(秒)" prop="timeUsed" align="center" width="100" />
				<el-table-column label="开始时间" prop="startTime" align="center" width="160">
					<template #default="scope">
						{{ formatDate(scope.row.startTime) }}
					</template>
				</el-table-column>
				<el-table-column label="结束时间" prop="endTime" align="center" width="160">
					<template #default="scope">
						{{ formatDate(scope.row.endTime) }}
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
	import { Search, RefreshLeft, Download, ArrowDown } from '@element-plus/icons-vue'
	import * as XLSX from 'xlsx'

	const tableData = ref([])
	const loading = ref(false)
	const exporting = ref(false)
	const searchUsername = ref('')
	const searchExamName = ref('')
	const searchExamType = ref('')
	const searchPaperName = ref('')
	const minScore = ref(null)
	const maxScore = ref(null)
	const minTime = ref(null)
	const maxTime = ref(null)
	const total = ref(0)
	const pageSize = ref(10)
	const currentPage = ref(1)

	// 存储原始数据
	const allData = ref([])

	// 用于缓存已获取的数据
	const userCache = ref(new Map())
	const examCache = ref(new Map())

	onMounted(() => {
		fetchAllExamRecords()
	})

	// 获取所有考试记录
	async function fetchAllExamRecords() {
		loading.value = true
		try {
			const res = await request({
				method: 'get',
				url: 'http://127.0.0.1:8080/examRecord/findAllExamRecords'
			})

			if (res.data && res.data.data) {
				const records = res.data.data
				// 丰富数据
				await enrichRecordData(records)
				allData.value = records
				applyFilter()
			}
		} catch (err) {
			ElMessage.error('获取数据失败: ' + (err.message || '未知错误'))
			console.error('获取考试记录失败:', err)
		} finally {
			loading.value = false
		}
	}

	// 丰富考试记录数据
	async function enrichRecordData(records) {
		// 收集需要获取的用户ID和考试安排ID
		const userIds = [...new Set(records.map(r => r.userId).filter(id => id))]
		const examIds = [...new Set(records.map(r => r.examArrangementId).filter(id => id))]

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
		records.forEach(record => {
			// 添加用户名
			if (record.userId && userCache.value.has(record.userId)) {
				const user = userCache.value.get(record.userId)
				record.username = user.username || ''
			} else {
				record.username = ''
			}

			// 添加考试名称 - 优先使用考试安排名称
			if (record.examArrangementId && examCache.value.has(record.examArrangementId)) {
				const exam = examCache.value.get(record.examArrangementId)
				record.examName = exam.name || ''
			} else {
				record.examName = record.paperName || '模拟考试'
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

		// 按考试类型筛选
		if (searchExamType.value !== '') {
			filtered = filtered.filter(item => item.examType === searchExamType.value)
		}

		// 按试卷名称筛选
		if (searchPaperName.value) {
			const keyword = searchPaperName.value.toLowerCase().trim()
			filtered = filtered.filter(item =>
				item.paperName && item.paperName.toLowerCase().includes(keyword)
			)
		}

		// 按得分区间筛选
		if (minScore.value !== null && minScore.value !== '') {
			filtered = filtered.filter(item =>
				item.userScore !== null && item.userScore !== undefined && item.userScore >= minScore.value
			)
		}
		if (maxScore.value !== null && maxScore.value !== '') {
			filtered = filtered.filter(item =>
				item.userScore !== null && item.userScore !== undefined && item.userScore <= maxScore.value
			)
		}

		// 按用时区间筛选
		if (minTime.value !== null && minTime.value !== '') {
			filtered = filtered.filter(item =>
				item.timeUsed !== null && item.timeUsed !== undefined && item.timeUsed >= minTime.value
			)
		}
		if (maxTime.value !== null && maxTime.value !== '') {
			filtered = filtered.filter(item =>
				item.timeUsed !== null && item.timeUsed !== undefined && item.timeUsed <= maxTime.value
			)
		}

		return filtered
	}

	// 应用筛选
	function applyFilter() {
		const filtered = getFilteredData()
		total.value = filtered.length

		// 分页
		const start = (currentPage.value - 1) * pageSize.value
		const end = start + pageSize.value
		tableData.value = filtered.slice(start, end)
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
		searchExamType.value = ''
		searchPaperName.value = ''
		minScore.value = null
		maxScore.value = null
		minTime.value = null
		maxTime.value = null
		currentPage.value = 1
		applyFilter()
	}

	// 导出功能
	async function handleExport(format) {
		exporting.value = true
		try {
			const exportData = getFilteredData()

			if (exportData.length === 0) {
				ElMessage.warning('暂无数据可导出')
				return
			}

			if (format === 'excel') {
				exportToExcel(exportData)
			} else if (format === 'json') {
				exportToJson(exportData)
			}
		} catch (err) {
			ElMessage.error('导出失败: ' + (err.message || '未知错误'))
			console.error('导出失败:', err)
		} finally {
			exporting.value = false
		}
	}

	// 导出为Excel
	function exportToExcel(data) {
		const excelData = data.map((item, index) => ({
			'序号': index + 1,
			'用户名': item.username || '-',
			'考试名称': item.examName || '-',
			'考试类型': item.examType === 1 ? '正式考试' : item.examType === 2 ? '模拟考试' : '章节练习',
			'试卷名称': item.paperName || '-',
			'总分': item.totalScore ?? '-',
			'得分': item.userScore ?? '-',
			'正确数': item.correctCount ?? '-',
			'错误数': getWrongCount(item),
			'用时(秒)': item.timeUsed ?? '-',
			'开始时间': formatDateForExport(item.startTime),
			'结束时间': formatDateForExport(item.endTime)
		}))

		const ws = XLSX.utils.json_to_sheet(excelData)
		ws['!cols'] = [
			{ wch: 8 },   // 序号
			{ wch: 12 },  // 用户名
			{ wch: 15 },  // 考试名称
			{ wch: 12 },  // 考试类型
			{ wch: 20 },  // 试卷名称
			{ wch: 8 },   // 总分
			{ wch: 8 },   // 得分
			{ wch: 10 },  // 正确数
			{ wch: 10 },  // 错误数
			{ wch: 10 },  // 用时
			{ wch: 18 },  // 开始时间
			{ wch: 18 }   // 结束时间
		]

		const wb = XLSX.utils.book_new()
		XLSX.utils.book_append_sheet(wb, ws, '考试统计')

		const fileName = `考试统计_${new Date().getTime()}.xlsx`
		XLSX.writeFile(wb, fileName)
		ElMessage.success(`成功导出 ${data.length} 条数据`)
	}

	// 导出为JSON
	function exportToJson(data) {
		const jsonData = data.map(item => ({
			username: item.username,
			examName: item.examName,
			examType: item.examType,
			paperName: item.paperName,
			totalScore: item.totalScore,
			userScore: item.userScore,
			correctCount: item.correctCount,
			wrongCount: getWrongCount(item),
			timeUsed: item.timeUsed,
			startTime: item.startTime,
			endTime: item.endTime
		}))

		const jsonStr = JSON.stringify(jsonData, null, 2)
		const blob = new Blob([jsonStr], { type: 'application/json' })
		const url = URL.createObjectURL(blob)
		const a = document.createElement('a')
		a.href = url
		a.download = `考试统计_${new Date().getTime()}.json`
		a.click()
		URL.revokeObjectURL(url)
		ElMessage.success(`成功导出 ${data.length} 条数据`)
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
	function getScoreColor(score, total) {
		if (!total || total === 0) return '#909399'
		const ratio = score / total
		if (ratio >= 0.9) return '#67c23a'
		if (ratio >= 0.8) return '#e6a23c'
		if (ratio >= 0.6) return '#f56c6c'
		return '#909399'
	}

	// 计算错误数
	function getWrongCount(row) {
		if (!row.questionCount || !row.correctCount) return '-'
		return row.questionCount - row.correctCount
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
.exam-statistics-container {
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

.filter-section {
	padding: 15px 20px;
	background-color: #fff;
	border-bottom: 1px solid #f0f0f0;
}

.filter-section .filter-row + .filter-row {
	margin-top: 12px;
}

.filter-row {
	display: flex;
	align-items: center;
	gap: 15px;
	flex-wrap: wrap;
}

.filter-item {
	display: flex;
	align-items: center;
	gap: 8px;
}

.filter-label {
	white-space: nowrap;
	color: #606266;
	font-size: 14px;
}

.filter-actions {
	margin-left: auto;
}

.pagination {
	margin-top: 20px;
	text-align: center;
	padding: 10px 0;
}
</style>
