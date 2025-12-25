<template>
	<div class="question-management-container">
		<h1 class="page-title">题库管理</h1>
		<el-card class="main-card">
			<!-- 筛选搜索区域 -->
			<div class="filter-section">
				<!-- 第一行：关键词、题目类型、学科 -->
				<div class="filter-row">
					<div class="filter-item">
						<label class="filter-label">关键词：</label>
						<el-input
							v-model="searchKeyword"
							placeholder="请输入题目内容"
							style="width: 200px;"
							clearable
							@keyup.enter="searchQuestion"
						>
						</el-input>
					</div>
					<div class="filter-item">
						<label class="filter-label">题目类型：</label>
						<el-select v-model="searchType" placeholder="请选择" clearable style="width: 100px;">
							<el-option label="单选题" :value="1"></el-option>
							<el-option label="多选题" :value="2"></el-option>
							<el-option label="判断题" :value="3"></el-option>
						</el-select>
					</div>
					<div class="filter-item">
						<label class="filter-label">学科：</label>
						<el-select v-model="searchSubject" placeholder="请选择学科" clearable style="width: 120px;">
							<el-option
								v-for="category in categoryList"
								:key="category.name"
								:label="category.name"
								:value="category.name"
							>
							</el-option>
						</el-select>
					</div>
				</div>
				<!-- 第二行：难度、状态、搜索按钮等 -->
				<div class="filter-row">
					<div class="filter-item">
						<label class="filter-label">难度：</label>
						<el-select v-model="searchDifficulty" placeholder="请选择" clearable style="width: 100px;">
							<el-option label="1级" :value="1"></el-option>
							<el-option label="2级" :value="2"></el-option>
							<el-option label="3级" :value="3"></el-option>
							<el-option label="4级" :value="4"></el-option>
							<el-option label="5级" :value="5"></el-option>
						</el-select>
					</div>
					<div class="filter-item">
						<label class="filter-label">状态：</label>
						<el-select v-model="searchStatus" placeholder="请选择" clearable style="width: 100px;">
							<el-option label="启用" :value="1"></el-option>
							<el-option label="禁用" :value="0"></el-option>
						</el-select>
					</div>
					<div class="filter-actions">
						<el-button type="primary" @click="searchQuestion" class="search-btn">
							<el-icon><Search /></el-icon> 搜索
						</el-button>
						<el-button @click="resetSearch" class="reset-btn">
							<el-icon><RefreshLeft /></el-icon> 重置
						</el-button>
						<el-button type="success" @click="addQuestion" class="add-btn">
							<el-icon><Plus /></el-icon> 增加题目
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
						<el-dropdown @command="handleImport" style="margin-left: 10px">
							<el-button type="warning">
								<el-icon><Upload /></el-icon> 导入 <el-icon><ArrowDown /></el-icon>
							</el-button>
							<template #dropdown>
								<el-dropdown-menu>
									<el-dropdown-item command="excel">导入Excel</el-dropdown-item>
									<el-dropdown-item command="json">导入JSON</el-dropdown-item>
								</el-dropdown-menu>
							</template>
						</el-dropdown>
					</div>
				</div>
			</div>

			<!-- 批量操作按钮组 -->
			<div class="batch-operations" v-if="selectedQuestions.length > 0">
				<div class="batch-info">
					<el-icon><Select /></el-icon>
					<span class="selected-count">已选择 {{ selectedQuestions.length }} 道题目</span>
				</div>
				<div class="batch-buttons">
					<el-button type="danger" @click="batchDelete" size="small" class="batch-btn">
						<el-icon><Delete /></el-icon> 批量删除
					</el-button>
					<el-button type="warning" @click="batchChangeStatus" size="small" class="batch-btn">
						<el-icon><Setting /></el-icon> 批量修改状态
					</el-button>
					<el-button @click="clearSelection" size="small" class="batch-btn">
						<el-icon><CloseBold /></el-icon> 清空选择
					</el-button>
				</div>
			</div>

			<!-- 导入对话框 -->
			<el-dialog
				v-model="importDialogVisible"
				title="导入题目数据"
				width="600px"
			>
				<el-tabs v-model="importType">
					<el-tab-pane label="Excel导入" name="excel">
						<div class="import-content">
							<el-alert
								title="Excel文件格式说明"
								type="info"
								:closable="false"
								style="margin-bottom: 20px"
							>
								<p>Excel文件需包含以下列：题目内容、题目描述、题目类型(1单选/2多选/3判断)、学科、难度(1-5)、选项A、选项B、选项C、选项D、答案、状态(1启用/0禁用)</p>
							</el-alert>
							<el-upload
								class="upload-area"
								drag
								:auto-upload="false"
								:on-change="handleExcelChange"
								accept=".xlsx,.xls"
								:limit="1"
							>
								<el-icon class="el-icon--upload"><UploadFilled /></el-icon>
								<div class="el-upload__text">
									将Excel文件拖到此处，或<em>点击选择</em>
								</div>
								<template #tip>
									<div class="el-upload__tip">
										只能上传 xlsx/xls 文件
									</div>
								</template>
							</el-upload>
							<div v-if="excelFileName" class="file-info">
								<el-icon><Document /></el-icon>
								<span>{{ excelFileName }}</span>
							</div>
						</div>
					</el-tab-pane>
					<el-tab-pane label="JSON导入" name="json">
						<div class="import-content">
							<el-alert
								title="JSON文件格式说明"
								type="info"
								:closable="false"
								style="margin-bottom: 20px"
							>
								<p>JSON文件格式：题目对象数组，包含字段：content, description, type, subject, difficulty, optionA, optionB, optionC, optionD, answer, status</p>
							</el-alert>
							<el-upload
								class="upload-area"
								drag
								:auto-upload="false"
								:on-change="handleJsonChange"
								accept=".json"
								:limit="1"
							>
								<el-icon class="el-icon--upload"><UploadFilled /></el-icon>
								<div class="el-upload__text">
									将JSON文件拖到此处，或<em>点击选择</em>
								</div>
								<template #tip>
									<div class="el-upload__tip">
										只能上传 json 文件
									</div>
								</template>
							</el-upload>
							<div v-if="jsonFileName" class="file-info">
								<el-icon><Document /></el-icon>
								<span>{{ jsonFileName }}</span>
							</div>
						</div>
					</el-tab-pane>
				</el-tabs>
				<template #footer>
					<div class="dialog-footer">
						<el-button @click="importDialogVisible = false">取消</el-button>
						<el-button type="primary" @click="confirmImport" :loading="importing">确认导入</el-button>
					</div>
				</template>
			</el-dialog>

			<el-dialog 
				v-model="dialogVisible" 
				title="编辑或增加题目" 
				width="600px" 
				:before-close="handleClose"
				:destroy-on-close="true"
			>
				<el-form :model="form" label-width="100px" style="max-width: 600px" class="question-form">
					<el-form-item label="ID" v-if="!isAdd">
						<el-input v-model="form.id" readonly />
					</el-form-item>
					<el-form-item 
						label="题目内容" 
						:rules="[{ required: true, message: '请输入题目内容', trigger: 'blur' }]"
					>
						<el-input v-model="form.content" type="textarea" :rows="3" />
					</el-form-item>
					<el-form-item label="题目描述">
						<el-input v-model="form.description" type="textarea" :rows="2" />
					</el-form-item>
					<el-form-item 
						label="题目类型" 
						:rules="[{ required: true, message: '请选择题目类型', trigger: 'change' }]"
					>
						<el-select v-model="form.type" placeholder="请选择题目类型">
							<el-option label="单选题" :value="1"></el-option>
							<el-option label="多选题" :value="2"></el-option>
							<el-option label="判断题" :value="3"></el-option>
						</el-select>
					</el-form-item>
					<el-form-item
						label="学科"
						:rules="[{ required: true, message: '请选择学科', trigger: 'change' }]"
					>
						<el-select v-model="form.subject" placeholder="请选择学科" style="width: 100%;">
							<el-option
								v-for="category in categoryList"
								:key="category.name"
								:label="category.name"
								:value="category.name"
							>
							</el-option>
						</el-select>
					</el-form-item>
					<el-form-item label="难度">
						<el-rate v-model="form.difficulty" :max="5" />
					</el-form-item>
					
					<!-- 选项区域，根据题目类型动态调整显示 -->
					<template v-if="form.type === 1 || form.type === 2">
						<el-form-item label="选项A">
							<el-input v-model="form.optionA" />
						</el-form-item>
						<el-form-item label="选项B">
							<el-input v-model="form.optionB" />
						</el-form-item>
						<el-form-item label="选项C">
							<el-input v-model="form.optionC" />
						</el-form-item>
						<el-form-item label="选项D">
							<el-input v-model="form.optionD" />
						</el-form-item>
						<el-form-item label="选项E" v-if="form.type === 2">
							<el-input v-model="form.optionE" />
						</el-form-item>
						<el-form-item label="选项F" v-if="form.type === 2">
							<el-input v-model="form.optionF" />
						</el-form-item>
					</template>
					
					<el-form-item 
						label="正确答案" 
						:rules="[{ required: true, message: '请输入正确答案', trigger: 'blur' }]"
					>
						<el-input 
							v-model="form.answer" 
							placeholder="单选题填A/B/C/D，多选题填A,B,C（逗号分隔），判断题填A/B"
						/>
					</el-form-item>
					<el-form-item label="答案解析">
						<el-input v-model="form.analysis" type="textarea" :rows="2" />
					</el-form-item>
				</el-form>
				
				<template #footer>
					<div class="dialog-footer">
						<el-button @click="dialogVisible = false">取消</el-button>
						<el-button type="primary" @click="updateQuestion">
							确认
						</el-button>
					</div>
				</template>
			</el-dialog>

		<!-- 题目详情弹窗 -->
		<el-dialog
			v-model="detailDialogVisible"
			title="题目详情"
			width="800px"
			:before-close="handleDetailClose"
			:destroy-on-close="true"
		>
			<div class="question-detail-container" v-if="selectedQuestion">
				<!-- 基本信息 -->
				<div class="detail-section">
					<h3 class="section-title">
						<el-icon><Document /></el-icon> 基本信息
					</h3>
					<div class="info-grid">
						<div class="info-item">
							<span class="label">题目ID：</span>
							<span class="value">{{ selectedQuestion.id }}</span>
						</div>
						<div class="info-item">
							<span class="label">题目类型：</span>
							<span class="value">
								<el-tag :type="getQuestionTypeTagType(selectedQuestion.type)" class="question-type-tag">
									{{ getQuestionTypeText(selectedQuestion.type) }}
								</el-tag>
							</span>
						</div>
						<div class="info-item">
							<span class="label">学科：</span>
							<span class="value">{{ selectedQuestion.subject || '未设置' }}</span>
						</div>
						<div class="info-item">
							<span class="label">难度：</span>
							<span class="value">
								<el-rate v-model="selectedQuestion.difficulty" disabled :max="5" />
							</span>
						</div>
						<div class="info-item">
							<span class="label">状态：</span>
							<span class="value">
								<el-tag :type="selectedQuestion.status === 1 ? 'success' : 'danger'">
									{{ selectedQuestion.status === 1 ? '启用' : '禁用' }}
								</el-tag>
							</span>
						</div>
						<div class="info-item">
							<span class="label">创建者：</span>
							<span class="value">{{ getCreatorName(selectedQuestion.creatorId) }}</span>
						</div>
					</div>
				</div>

				<!-- 题目内容 -->
				<div class="detail-section">
					<h3 class="section-title">
						<el-icon><Reading /></el-icon> 题目内容
					</h3>
					<div class="question-content">
						{{ selectedQuestion.content }}
					</div>
				</div>

				<!-- 题目选项 -->
				<div class="detail-section" v-if="hasOptions(selectedQuestion)">
					<h3 class="section-title">
						<el-icon><List /></el-icon> 题目选项
					</h3>
					<div class="options-container">
						<div v-for="(option, index) in getQuestionOptions(selectedQuestion)"
								 :key="index"
								 class="option-item"
								 :class="{ 'correct-option': isCorrectOption(option.label, selectedQuestion) }">
							<span class="option-label">{{ option.label }}.</span>
							<span class="option-text">{{ option.text }}</span>
							<span v-if="isCorrectOption(option.label, selectedQuestion)" class="correct-badge">
								<el-icon><Check /></el-icon> 正确答案
							</span>
						</div>
					</div>

					<!-- 正确答案显示区域 -->
					<div class="correct-answer-section" v-if="selectedQuestion && (selectedQuestion.answer || selectedQuestion.questionInfo?.answer)">
						<h4 class="section-subtitle">
							<el-icon><CircleCheckFilled /></el-icon> 正确答案
						</h4>
						<div class="correct-answer-content">
							<span class="answer-highlight">
								{{ formatAnswer(selectedQuestion.answer || selectedQuestion.questionInfo?.answer, selectedQuestion.type) }}
							</span>
						</div>
					</div>
				</div>

				<!-- 答案解析 -->
				<div class="detail-section" v-if="selectedQuestion.questionInfo?.analysis">
					<h3 class="section-title">
						<el-icon><ChatLineSquare /></el-icon> 答案解析
					</h3>
					<div class="analysis-content">
						{{ selectedQuestion.questionInfo.analysis }}
					</div>
				</div>

				<!-- 时间信息 -->
				<div class="detail-section">
					<h3 class="section-title">
						<el-icon><Clock /></el-icon> 时间信息
					</h3>
					<div class="info-grid">
						<div class="info-item">
							<span class="label">创建时间：</span>
							<span class="value">{{ new Date(selectedQuestion.createTime).toLocaleString('zh-CN') }}</span>
						</div>
						<div class="info-item">
							<span class="label">最后更新：</span>
							<span class="value">{{ new Date(selectedQuestion.updateTime).toLocaleString('zh-CN') }}</span>
						</div>
					</div>
				</div>
			</div>

			<template #footer>
				<div class="dialog-footer">
					<el-button @click="handleDetailClose">关闭</el-button>
				</div>
			</template>
		</el-dialog>

		<!-- 批量修改状态对话框 -->
		<el-dialog
			v-model="batchStatusDialogVisible"
			title="批量修改状态"
			width="500px"
			:before-close="handleBatchStatusClose"
			:destroy-on-close="true"
		>
			<div class="batch-status-content">
				<p class="batch-status-info">
					<el-icon><Warning /></el-icon>
					已选择 <span class="highlight">{{ selectedQuestions.length }}</span> 道题目，请选择要设置的状态：
				</p>

				<div class="status-selector">
					<el-form label-width="80px">
						<el-form-item label="状态选择">
							<el-select
								v-model="selectedStatus"
								placeholder="请选择状态"
								style="width: 100%"
								size="large"
							>
								<el-option
									v-for="item in statusOptions"
									:key="item.value"
									:label="item.label"
									:value="item.value"
								>
									<div class="status-option">
										<el-tag
											:type="item.value === '启用' ? 'success' : 'danger'"
											size="small"
										>
											{{ item.label }}
										</el-tag>
									</div>
								</el-option>
							</el-select>
						</el-form-item>
					</el-form>
				</div>
			</div>

			<template #footer>
				<div class="dialog-footer">
					<el-button @click="handleBatchStatusClose">取消</el-button>
					<el-button
						type="primary"
						@click="confirmBatchStatusChange"
						:loading="batchStatusLoading"
					>
						确定修改
					</el-button>
				</div>
			</template>
		</el-dialog>

		<el-table
				:data="questionList"
				border
				:cell-style="{ padding: '12px' }"
				style="width: 100%"
				:header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
				empty-text="暂无题目数据"
				:row-class-name="tableRowClassName"
				v-loading="loading"
				:scrollbar-always-on="true"
				@selection-change="handleSelectionChange"
				ref="questionTable"
			>
				<el-table-column type="selection" width="55" align="center" />
				<el-table-column label="ID" prop="id" align="center" width="80" />
				<el-table-column label="题目内容" prop="content" align="center" show-overflow-tooltip width="200" />
				<el-table-column label="答案" align="center" width="80" show-overflow-tooltip>
					<template #default="scope">
						{{ scope.row.answer || scope.row.questionInfo?.answer || '-' }}
					</template>
				</el-table-column>
				<el-table-column label="解析" align="center" show-overflow-tooltip width="180">
					<template #default="scope">
						{{ scope.row.questionInfo?.analysis || '无' }}
					</template>
				</el-table-column>
								
				<el-table-column label="类型" align="center" width="120">
					<template #default="scope">
						<span v-if="scope.row.type === 1" class="type-tag single-choice">单选题</span>
						<span v-else-if="scope.row.type === 2" class="type-tag multiple-choice">多选题</span>
						<span v-else-if="scope.row.type === 3" class="type-tag judge-choice">判断题</span>
					</template>
				</el-table-column>
				<el-table-column label="学科" prop="subject" align="center" width="100" />
				<el-table-column label="难度" align="center" width="150">
					<template #default="scope">
						<el-rate v-model="scope.row.difficulty" disabled :max="5" />
					</template>
				</el-table-column>
				<el-table-column label="状态" align="center" width="100">
					<template #default="scope">
						<el-tag :type="scope.row.status === 1 ? 'success' : 'danger'">
							{{ scope.row.status === 1 ? '启用' : '禁用' }}
						</el-tag>
					</template>
				</el-table-column>
				<el-table-column label="更新时间" align="center" width="180">
					<template #default="scope">
						{{new Date(scope.row.updateTime).toLocaleString('zh-CN')}}
					</template>
				</el-table-column>
				<el-table-column label="创建时间" align="center" width="180">
					<template #default="scope">
						{{new Date(scope.row.createTime).toLocaleString('zh-CN')}}
					</template>
				</el-table-column>
				<el-table-column label="创建者" align="center" width="100">
					<template #default="scope">
						{{ getCreatorName(scope.row.creatorId) }}
					</template>
				</el-table-column>
				<el-table-column label="操作" align="center" width="320" fixed="right">
					<template #default="scope">
						<div class="operation-btn-group">
							<el-button
								size="small"
								@click="handleDetail(scope.row)"
								class="detail-btn"
							>
								<el-icon><View /></el-icon> 详情
							</el-button>
							<el-button
								size="small"
								@click="handleEdit(scope.row)"
								class="edit-btn"
							>
								<el-icon><Edit /></el-icon> 编辑
							</el-button>
							<el-button
								size="small"
								type="danger"
								@click="handleDelete(scope.row.id)"
								class="delete-btn"
							>
								<el-icon><Delete /></el-icon> 删除
							</el-button>
						</div>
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
		</el-card>
	</div>
</template>

<script setup>
	import { ref, onMounted, reactive } from 'vue'
	import request from '../api/request.js'
	import * as XLSX from 'xlsx'
	import {
		Edit,
		Delete,
		Search,
		Plus,
		View,
		Document,
		Reading,
		List,
		ChatLineSquare,
		Clock,
		Check,
		CircleCheckFilled,
		Select,
		Setting,
		CloseBold,
		Warning,
		RefreshLeft,
		Download,
		Upload,
		ArrowDown,
		UploadFilled
	} from '@element-plus/icons-vue'
	import { ElMessage, ElMessageBox } from 'element-plus'
	
	onMounted(() => {
		getData()
		getCategoryList()
	})
	
	const questionList = ref([])
	const total = ref(0)
	const pageSize = ref(10)
	const currentPage = ref(1)
	const loading = ref(false)

	// 用户ID到用户名的映射
	const userMap = ref(new Map())

	// 详情弹窗相关
	const detailDialogVisible = ref(false)
	const selectedQuestion = ref(null)

	// 批量操作相关
	const selectedQuestions = ref([])
	const questionTable = ref(null)

	// 导入/导出相关
	const importDialogVisible = ref(false)
	const importType = ref('excel')
	const importing = ref(false)
	const excelFileName = ref('')
	const jsonFileName = ref('')
	const excelFile = ref(null)
	const jsonFile = ref(null)

	// 获取所有题目数据（用于导出）
	async function getAllQuestions() {
		try {
			const res = await request({
				method: 'get',
				url: 'http://127.0.0.1:8080/findAllQuestions'
			})
			return res.data.data || []
		} catch (err) {
			ElMessage.error('获取题目数据失败')
			console.error(err)
			return []
		}
	}

	// 导出功能
	async function handleExport(format) {
		try {
			const questions = await getAllQuestions()
			if (questions.length === 0) {
				ElMessage.warning('暂无数据可导出')
				return
			}

			if (format === 'excel') {
				exportToExcel(questions)
			} else if (format === 'json') {
				exportToJson(questions)
			}
		} catch (err) {
			ElMessage.error('导出失败')
			console.error(err)
		}
	}

	// 导出为Excel
	function exportToExcel(questions) {
		const excelData = questions.map((q, index) => ({
			'序号': index + 1,
			'题目内容': q.content || '',
			'题目描述': q.description || '',
			'题目类型': q.type === 1 ? '单选题' : q.type === 2 ? '多选题' : '判断题',
			'学科': q.subject || '',
			'难度': q.difficulty || 1,
			'选项A': q.optionA || '',
			'选项B': q.optionB || '',
			'选项C': q.optionC || '',
			'选项D': q.optionD || '',
			'答案': q.answer || '',
			'状态': q.status === 1 ? '启用' : '禁用'
		}))

		const ws = XLSX.utils.json_to_sheet(excelData)
		ws['!cols'] = [
			{ wch: 8 },   // 序号
			{ wch: 40 },  // 题目内容
			{ wch: 30 },  // 题目描述
			{ wch: 10 },  // 题目类型
			{ wch: 15 },  // 学科
			{ wch: 8 },   // 难度
			{ wch: 30 },  // 选项A
			{ wch: 30 },  // 选项B
			{ wch: 30 },  // 选项C
			{ wch: 30 },  // 选项D
			{ wch: 10 },  // 答案
			{ wch: 8 }    // 状态
		]

		const wb = XLSX.utils.book_new()
		XLSX.utils.book_append_sheet(wb, ws, '题目列表')

		const fileName = `题目列表_${new Date().getTime()}.xlsx`
		XLSX.writeFile(wb, fileName)
		ElMessage.success(`成功导出 ${questions.length} 条题目数据`)
	}

	// 导出为JSON
	function exportToJson(questions) {
		const jsonData = questions.map(q => ({
			content: q.content,
			description: q.description,
			type: q.type,
			subject: q.subject,
			difficulty: q.difficulty,
			optionA: q.optionA,
			optionB: q.optionB,
			optionC: q.optionC,
			optionD: q.optionD,
			answer: q.answer,
			status: q.status
		}))

		const jsonStr = JSON.stringify(jsonData, null, 2)
		const blob = new Blob([jsonStr], { type: 'application/json' })
		const url = URL.createObjectURL(blob)
		const a = document.createElement('a')
		a.href = url
		a.download = `题目列表_${new Date().getTime()}.json`
		a.click()
		URL.revokeObjectURL(url)
		ElMessage.success(`成功导出 ${questions.length} 条题目数据`)
	}

	// 导入功能
	function handleImport(format) {
		importType.value = format
		importDialogVisible.value = true
		excelFileName.value = ''
		jsonFileName.value = ''
		excelFile.value = null
		jsonFile.value = null
	}

	// Excel文件选择
	function handleExcelChange(file) {
		excelFile.value = file.raw
		excelFileName.value = file.name
	}

	// JSON文件选择
	function handleJsonChange(file) {
		jsonFile.value = file.raw
		jsonFileName.value = file.name
	}

	// 确认导入
	async function confirmImport() {
		if (importType.value === 'excel') {
			if (!excelFile.value) {
				ElMessage.warning('请选择Excel文件')
				return
			}
			await importFromExcel()
		} else {
			if (!jsonFile.value) {
				ElMessage.warning('请选择JSON文件')
				return
			}
			await importFromJson()
		}
	}

	// 从Excel导入
	async function importFromExcel() {
		importing.value = true
		try {
			const data = await readExcelFile(excelFile.value)
			let successCount = 0
			let failCount = 0

			for (const row of data) {
				try {
					const questionData = {
						content: row['题目内容'],
						description: row['题目描述'],
						type: row['题目类型'] === '单选题' ? 1 : row['题目类型'] === '多选题' ? 2 : 3,
						subject: row['学科'],
						difficulty: row['难度'] || 1,
						optionA: row['选项A'],
						optionB: row['选项B'],
						optionC: row['选项C'],
						optionD: row['选项D'],
						answer: row['答案'],
						status: row['状态'] === '启用' ? 1 : 0
					}

					if (!questionData.content) {
						failCount++
						continue
					}

					await request({
						method: 'get',
						url: 'http://127.0.0.1:8080/addQuestionCommit',
						params: questionData
					})
					successCount++
				} catch (err) {
					failCount++
					console.error('导入题目失败:', err)
				}
			}

			importDialogVisible.value = false
			getData()
			ElMessage.success(`导入完成：成功 ${successCount} 条，失败 ${failCount} 条`)
		} catch (err) {
			ElMessage.error('导入失败')
			console.error(err)
		} finally {
			importing.value = false
		}
	}

	// 从JSON导入
	async function importFromJson() {
		importing.value = true
		try {
			const text = await readFileAsText(jsonFile.value)
			const data = JSON.parse(text)
			let successCount = 0
			let failCount = 0

			for (const q of data) {
				try {
					const questionData = {
						content: q.content,
						description: q.description,
						type: q.type || 1,
						subject: q.subject,
						difficulty: q.difficulty || 1,
						optionA: q.optionA,
						optionB: q.optionB,
						optionC: q.optionC,
						optionD: q.optionD,
						answer: q.answer,
						status: q.status || 1
					}

					if (!questionData.content) {
						failCount++
						continue
					}

					await request({
						method: 'get',
						url: 'http://127.0.0.1:8080/addQuestionCommit',
						params: questionData
					})
					successCount++
				} catch (err) {
					failCount++
					console.error('导入题目失败:', err)
				}
			}

			importDialogVisible.value = false
			getData()
			ElMessage.success(`导入完成：成功 ${successCount} 条，失败 ${failCount} 条`)
		} catch (err) {
			ElMessage.error('导入失败，请检查JSON文件格式')
			console.error(err)
		} finally {
			importing.value = false
		}
	}

	// 读取Excel文件
	function readExcelFile(file) {
		return new Promise((resolve, reject) => {
			const reader = new FileReader()
			reader.onload = (e) => {
				try {
					const data = new Uint8Array(e.target.result)
					const workbook = XLSX.read(data, { type: 'array' })
					const firstSheetName = workbook.SheetNames[0]
					const worksheet = workbook.Sheets[firstSheetName]
					const jsonData = XLSX.utils.sheet_to_json(worksheet)
					resolve(jsonData)
				} catch (err) {
					reject(err)
				}
			}
			reader.onerror = reject
			reader.readAsArrayBuffer(file)
		})
	}

	// 读取文件为文本
	function readFileAsText(file) {
		return new Promise((resolve, reject) => {
			const reader = new FileReader()
			reader.onload = (e) => resolve(e.target.result)
			reader.onerror = reject
			reader.readAsText(file)
		})
	}

	// 批量修改状态对话框相关
	const batchStatusDialogVisible = ref(false)
	const selectedStatus = ref('')
	const statusOptions = ref([
		{ label: '启用', value: '启用' },
		{ label: '禁用', value: '禁用' }
	])
	const batchStatusLoading = ref(false)
	
	// 获取题目列表数据
	function getData() {
		loading.value = true
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/questionListByPage',
			params:{
				pageSize: pageSize.value,
				pageNum: currentPage.value
			}
		}).then(res => {
			questionList.value = res.data.data.list || []
			total.value = res.data.data.total || 0
			// 获取创建者名称
			loadUserNames()
		}).catch(err => {
			ElMessage.error('获取题目列表失败')
			console.error("获取题目列表失败:", err)
		}).finally(() => {
			loading.value = false
		})
	}

	// 批量获取用户名称
	function loadUserNames() {
		// 收集所有唯一的创建者ID
		const creatorIds = [...new Set(questionList.value.map(q => q.creatorId).filter(id => id))]

		if (creatorIds.length === 0) return

		// 批量获取用户信息
		const promises = creatorIds.map(id =>
			request({
				method: 'get',
				url: 'http://127.0.0.1:8080/findUserById',
				params: { id }
			}).catch(() => null)
		)

		Promise.all(promises).then(results => {
			results.forEach(res => {
				if (res && res.data && res.data.data) {
					const user = res.data.data
					userMap.value.set(user.id, user.username)
				}
			})
		})
	}

	// 获取创建者名称
	function getCreatorName(creatorId) {
		if (!creatorId) return '-'
		return userMap.value.get(creatorId) || creatorId
	}
	
	// 分页相关方法
	function handleCurrentChange(page){
		currentPage.value = page
		getData()
	}
	
	function handleSizeChange(size) {
		pageSize.value = size
		currentPage.value = 1
		getData()
	}
	
	// 删除题目（添加确认对话框）
	function handleDelete(id) {
	  ElMessageBox.confirm('确定要删除该题目吗？', '提示', {
	    confirmButtonText: '确定',
	    cancelButtonText: '取消',
	    type: 'warning',
	  }).then(() => {
	    request({
	      method: 'get',
	      url: 'http://127.0.0.1:8080/deleteQuestionById',
	      params: { id }
	    }).then(res => {
	      ElMessage.success('删除成功')
	      getData()
	    }).catch(err => {
	      ElMessage.error('删除失败')
	      console.error(err)
	    })
	  }).catch(() => {})
	}
	
	// 对话框相关：修改form结构，去掉questionInfo嵌套，与后端接口平级
	const dialogVisible = ref(false)
	const form = reactive({
		id: '',
		content: '',
		description: '',
		type: 1,
		subject: '',
		difficulty: 1,
		// 平级存储选项和答案，匹配后端接口参数
		optionA: '',
		optionB: '',
		optionC: '',
		optionD: '',
		optionE: '',
		optionF: '',
		answer: '',
		analysis: ''
	})
	
	const isAdd = ref(false)
	
	// 新增题目
	function addQuestion() {
		isAdd.value = true
		dialogVisible.value = true
		resetForm()
	}
	
	// 关闭对话框
	function handleClose(){
		dialogVisible.value = false
	}
	
	// 重置表单：平级重置所有参数
	function resetForm() {
		form.id = ''
		form.content = ''
		form.description = ''
		form.type = 1
		form.subject = ''
		form.difficulty = 1
		form.optionA = ''
		form.optionB = ''
		form.optionC = ''
		form.optionD = ''
		form.optionE = ''
		form.optionF = ''
		form.answer = ''
		form.analysis = ''
	}
	
	// 编辑题目：从row.questionInfo中提取数据，赋值给平级属性
	function handleEdit(row) {
		isAdd.value = false
		dialogVisible.value = true
		
		// 赋值基础信息
		form.id = row.id
		form.content = row.content
		form.description = row.description
		form.type = row.type
		form.subject = row.subject
		form.difficulty = row.difficulty
		
		// 提取questionInfo中的数据，平级赋值（匹配后端接口）
		const questionInfo = row.questionInfo || {}
		form.optionA = questionInfo.optionA || ''
		form.optionB = questionInfo.optionB || ''
		form.optionC = questionInfo.optionC || ''
		form.optionD = questionInfo.optionD || ''
		form.optionE = questionInfo.optionE || ''
		form.optionF = questionInfo.optionF || ''
		form.answer = questionInfo.answer || ''
		form.analysis = questionInfo.analysis || ''
	}
	
	// 保存题目信息：传递平级参数，完全匹配后端接口
	function updateQuestion() {
		// 表单基础验证
		if (!form.content) {
			ElMessage.warning('请输入题目内容')
			return
		}
		
		if (!form.subject) {
			ElMessage.warning('请输入学科名称')
			return
		}
		
		if (!form.answer) {
			ElMessage.warning('请输入正确答案')
			return
		}
		
		const url = isAdd.value ? 'addQuestion' : 'updateQuestion'
		const currentUser = JSON.parse(localStorage.getItem('user') || '{}');
		const currentUserId = currentUser.id || 1; // 默认为管理员ID
		
		// 传递平级参数，去掉questionInfo嵌套
		request({
			method: 'get',
			url: `http://127.0.0.1:8080/${url}`,
			params: {
				// 基础参数
				id: form.id, // 修改时需要传递id
				content: form.content,
				type: form.type,
				subject: form.subject,
				difficulty: form.difficulty,
				description: form.description,
				// 选项和答案
				optionA: form.optionA,
				optionB: form.optionB,
				optionC: form.optionC,
				optionD: form.optionD,
				optionE: form.optionE,
				optionF: form.optionF,
				answer: form.answer,
				analysis: form.analysis,
				creatorId: isAdd.value ? currentUserId : undefined, // 只在添加时设置创建者ID
			}
		}).then(res => {
			ElMessage.success(isAdd.value ? '添加题目成功' : '更新题目成功')
			dialogVisible.value = false
			getData()
		}).catch(err => {
			ElMessage.error(isAdd.value ? '添加题目失败' : '更新题目失败')
			console.error(`${isAdd.value ? '添加' : '更新'}题目失败:`, err)
		})
	}
	
	// 搜索功能
	const searchKeyword = ref('')
	const searchType = ref(null)
	const searchSubject = ref('')
	const searchDifficulty = ref(null)
	const searchStatus = ref(null)

	// 学科列表（用于下拉选择）
	const categoryList = ref([])

	function searchQuestion() {
		// 检查是否有筛选条件
		const hasFilter = searchKeyword.value.trim() ||
		                  searchType.value !== null ||
		                  searchSubject.value !== '' ||
		                  searchDifficulty.value !== null ||
		                  searchStatus.value !== null

		if (!hasFilter) {
			getData()
			return
		}

		loading.value = true
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/searchQuestion',
			params: {
				keyword: searchKeyword.value || undefined,
				type: searchType.value,
				subject: searchSubject.value || undefined,
				difficulty: searchDifficulty.value,
				status: searchStatus.value
			}
		}).then(res => {
			questionList.value = res.data.data || []
			total.value = questionList.value.length
			// 获取创建者名称
			loadUserNames()
		}).catch(err => {
			ElMessage.error('搜索题目失败')
			console.error("搜索题目失败:", err)
		}).finally(() => {
			loading.value = false
		})
	}

	function resetSearch() {
		searchKeyword.value = ''
		searchType.value = null
		searchSubject.value = ''
		searchDifficulty.value = null
		searchStatus.value = null
		getData()
	}

	// 获取学科列表（用于筛选下拉框）
	function getCategoryList() {
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/category/getAllCategories'
		}).then(res => {
			if (res.data && res.data.code === 0) {
				categoryList.value = res.data.data || []
			}
		}).catch(err => {
			console.error('获取学科列表失败:', err)
		})
	}

	// 表格行样式
	function tableRowClassName({ row, rowIndex }) {
		return rowIndex % 2 === 0 ? 'even-row' : 'odd-row'
	}

	// 查看题目详情
	function handleDetail(row) {
		selectedQuestion.value = null
		detailDialogVisible.value = true

		// 获取完整的题目信息
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/findQuestionById',
			params: { id: row.id }
		}).then(res => {
			if (res.data && res.data.data) {
				selectedQuestion.value = res.data.data
				// 获取创建者名称
				if (selectedQuestion.value.creatorId && !userMap.value.has(selectedQuestion.value.creatorId)) {
					request({
						method: 'get',
						url: 'http://127.0.0.1:8080/findUserById',
						params: { id: selectedQuestion.value.creatorId }
					}).then(userRes => {
						if (userRes.data && userRes.data.data) {
							userMap.value.set(userRes.data.data.id, userRes.data.data.username)
						}
					}).catch(() => {})
				}
			} else {
				// 如果没有单独的详情接口，直接使用列表中的数据
				selectedQuestion.value = row
			}
		}).catch(err => {
			console.error('获取题目详情失败:', err)
			ElMessage.warning('获取详细信息失败，显示基本信息')
			// 如果获取详情失败，仍然显示基本信息
			selectedQuestion.value = row
		})
	}

	// 关闭详情弹窗
	function handleDetailClose() {
		detailDialogVisible.value = false
		selectedQuestion.value = null
	}

	// 获取题目类型文本
	function getQuestionTypeText(type) {
		const typeMap = {
			1: '单选题',
			2: '多选题',
			3: '判断题'
		}
		return typeMap[type] || '未知'
	}

	// 获取题目类型标签类型
	function getQuestionTypeTagType(type) {
		const typeMap = {
			1: 'success',
			2: 'warning',
			3: 'info'
		}
		return typeMap[type] || 'default'
	}

	// 判断题目是否有选项
	function hasOptions(question) {
		if (!question) return false
		return question.type === 1 || question.type === 2 // 单选题或多选题才有选项
	}

	// 获取题目选项
	function getQuestionOptions(question) {
		if (!question || !hasOptions(question)) {
			return []
		}

		// 尝试多种方式获取选项数据
		let options = null
		if (question.options) {
			options = question.options
		} else if (question.questionInfo) {
			// 从questionInfo中获取选项
			const qi = question.questionInfo
			const optionFields = ['optionA', 'optionB', 'optionC', 'optionD', 'optionE', 'optionF']
			const optionArray = optionFields.map(field => qi[field]).filter(opt => opt && opt.trim())
			if (optionArray.length > 0) {
				options = optionArray.join(',')
			}
		}

		if (!options) {
			return []
		}

		// 解析选项字符串，支持多种格式
		let optionList = []

		// 尝试按逗号分割
		if (options.includes(',')) {
			optionList = options.split(',').filter(opt => opt.trim())
		} else {
			// 如果没有逗号，尝试其他分隔符或直接处理
			optionList = [options]
		}

		return optionList.map((opt, index) => {
			const optionText = opt.trim()
			const label = String.fromCharCode(65 + index) // A, B, C, D...
			return {
				label: label,
				text: optionText
			}
		})
	}

	// 判断选项是否为正确答案
	function isCorrectOption(optionLabel, question) {
		if (!question) return false

		const answer = question.answer || question.questionInfo?.answer || ''
		if (!answer) return false

		// 支持多种答案格式
		const correctOptions = answer.split(',').map(opt => opt.trim())
		return correctOptions.includes(optionLabel)
	}

	// 格式化答案显示
	function formatAnswer(answer, questionType) {
		if (!answer) return '无答案'

		switch (questionType) {
			case 1: // 单选题
				return `${answer}`
			case 2: // 多选题
				const options = answer.split(',').filter(opt => opt.trim())
				return options.join('、')
			case 3: // 判断题
				return answer === '1' || answer === 'true' || answer === 'T' ? '正确' : '错误'
			default:
				return answer
		}
	}

	// 批量操作相关函数

	// 处理表格选择变化
	function handleSelectionChange(selection) {
		selectedQuestions.value = selection
	}

	// 清空选择
	function clearSelection() {
		questionTable.value.clearSelection()
		selectedQuestions.value = []
	}

	// 批量删除
	function batchDelete() {
		if (selectedQuestions.value.length === 0) {
			ElMessage.warning('请选择要删除的题目')
			return
		}

		const questionIds = selectedQuestions.value.map(q => q.id)
		const questionContents = selectedQuestions.value.map(q => `题目ID: ${q.id}`)

		ElMessageBox.confirm(
			`确定要删除选中的 ${selectedQuestions.value.length} 道题目吗`,
			'批量删除确认',
			{
				confirmButtonText: '确定删除',
				cancelButtonText: '取消',
				type: 'warning',
				dangerouslyUseHTMLString: true
			}
		).then(() => {
			// 逐个删除题目
			const deletePromises = questionIds.map(id =>
				request({
					method: 'get',
					url: 'http://127.0.0.1:8080/deleteQuestionById',
					params: { id }
				})
			)

			Promise.all(deletePromises)
				.then(() => {
					ElMessage.success(`成功删除 ${selectedQuestions.value.length} 道题目`)
					clearSelection()
					getData()
				})
				.catch((error) => {
					ElMessage.error('批量删除失败，请重试')
					console.error('批量删除失败:', error)
				})
		}).catch(() => {
			// 用户取消操作
		})
	}

	// 批量修改状态
	function batchChangeStatus() {
		if (selectedQuestions.value.length === 0) {
			ElMessage.warning('请选择要修改状态的题目')
			return
		}

		// 重置选择状态并打开对话框
		selectedStatus.value = '启用' // 默认选择启用
		batchStatusDialogVisible.value = true
	}

	// 关闭批量修改状态对话框
	function handleBatchStatusClose() {
		batchStatusDialogVisible.value = false
		selectedStatus.value = ''
	}

	// 确认批量修改状态
	function confirmBatchStatusChange() {
		if (!selectedStatus.value) {
			ElMessage.warning('请选择状态')
			return
		}

		batchStatusLoading.value = true

		// 将文本状态转换为数字值
		const status = selectedStatus.value === '启用' ? 1 : 0
		const questionIds = selectedQuestions.value.map(q => q.id)

		// 逐个更新状态
		const updatePromises = selectedQuestions.value.map(question =>
			request({
				method: 'post',
				url: 'http://127.0.0.1:8080/updateQuestionStatus',
				params: {
					id: question.id,
					status: status
				}
			})
		)

		Promise.all(updatePromises)
			.then(() => {
				ElMessage.success(`成功将 ${selectedQuestions.value.length} 道题目状态设置为${selectedStatus.value}`)
				handleBatchStatusClose()
				clearSelection()
				getData()
			})
			.catch((error) => {
				ElMessage.error('批量修改状态失败，请重试')
				console.error('批量修改状态失败:', error)
			})
			.finally(() => {
				batchStatusLoading.value = false
			})
	}
</script>

<style scoped>
.question-management-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  align-items: center;
}

.page-title {
  color: #333;
  margin: 0 0 20px 0;
  padding-bottom: 10px;
  border-bottom: 1px solid #e5e7eb;
  width: 100%;
  max-width: 1400px;
}

.main-card {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.08);
  border-radius: 6px;
  overflow: hidden;
  max-width: 1400px;
  width: 100%;
}

/* 搜索栏样式 */
.search-bar {
  display: flex;
  align-items: center;
  padding: 15px 20px;
  background-color: #fff;
  border-bottom: 1px solid #f0f0f0;
  gap: 15px;
  flex-wrap: wrap;
}

/* 筛选区域样式 */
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
  font-size: 14px;
  color: #606266;
  white-space: nowrap;
  font-weight: 500;
}

.filter-actions {
  display: flex;
  gap: 10px;
  margin-left: auto;
}

.search-icon {
  color: #909399;
}

.search-btn, .reset-btn, .add-btn {
  padding: 8px 16px;
}

.add-btn {
  margin-left: auto;
}

/* 表格样式 */
.el-table .even-row {
  background-color: #fafafa;
}

.el-table .odd-row {
  background-color: #fff;
}

.el-table-row:hover {
  background-color: #f8f9fa !important;
  transition: background-color 0.2s ease;
}

/* 题目类型标签样式 - 增加white-space: nowrap确保不换行 */
.type-tag {
  padding: 2px 8px;
  border-radius: 12px;
  font-size: 12px;
  color: #fff;
  white-space: nowrap;
}

.single-choice {
  background-color: #409eff;
}

.multiple-choice {
  background-color: #67c23a;
}

.judge-choice {
  background-color: #f9a825;
}


/* 操作栏样式 */
.operation-btn-group {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
}

.edit-btn, .delete-btn, .detail-btn {
  padding: 6px 14px;
  font-size: 13px;
  height: 32px;
  min-width: 70px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 4px;
}

.edit-btn {
  color: #409eff;
  background-color: #ecf5ff;
  border-color: #d9ecff;
  transition: all 0.2s ease;
}

.edit-btn:hover {
  background-color: #409eff;
  color: #fff;
  border-color: #409eff;
}

.delete-btn {
  background-color: #fe8b82;
  border-color: #fecaca;
  transition: all 0.2s ease;
}

.delete-btn:hover {
  background-color: #ef4444;
  border-color: #ef4444;
}

.detail-btn {
  color: #606266;
  background-color: #f4f4f5;
  border-color: #e9e9eb;
  transition: all 0.2s ease;
}

.detail-btn:hover {
  background-color: #909399;
  color: #fff;
  border-color: #909399;
  transform: translateY(-1px);
  box-shadow: 0 4px 8px rgba(144, 147, 153, 0.2);
}

/* 对话框表单样式 */
.question-form {
  margin-top: 15px;
}

.el-form-item {
  margin-bottom: 16px;
}

.el-textarea {
  resize: vertical;
}

/* 分页样式 */
.pagination {
  margin-top: 20px;
  text-align: center;
  padding: 10px 0;
}

/* 表格固定列样式 */
.el-table {
  --el-table-border-color: #ebeef5;
}

/* 确保固定列的阴影效果 */
.el-table__fixed-right {
  height: 100% !important;
  box-shadow: -5px 0 10px rgba(0, 0, 0, 0.1);
}

/* 操作按钮样式 */
.operation-btn-group {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
  flex-wrap: nowrap;
}

.edit-btn, .delete-btn {
  padding: 5px 12px;
  font-size: 12px;
  height: 28px;
  min-width: 60px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 4px;
  white-space: nowrap;
  box-sizing: border-box;
}

/* 响应式调整 */
@media (max-width: 768px) {
  .search-bar {
    flex-direction: column;
    align-items: stretch;
  }

  .add-btn {
    margin-left: 0;
    width: 100%;
  }

  .el-input {
    width: 100% !important;
  }

  .el-table-column {
    width: auto !important;
  }

  /* 移动端确保操作栏可见 */
  .el-table__fixed-right {
    position: sticky !important;
    right: 0;
    z-index: 10;
  }

  .edit-btn, .delete-btn, .detail-btn {
    flex: 1;
    min-width: 60px;
  }
}

/* 题目详情弹窗样式 */
.question-detail-container {
	padding: 0;
}

.detail-section {
	margin-bottom: 24px;
	padding-bottom: 20px;
	border-bottom: 1px solid #f0f0f0;
}

.detail-section:last-child {
	border-bottom: none;
	margin-bottom: 0;
}

.section-title {
	display: flex;
	align-items: center;
	gap: 8px;
	margin: 0 0 16px 0;
	font-size: 16px;
	font-weight: 600;
	color: #303133;
}

.section-title .el-icon {
	color: #409eff;
	font-size: 18px;
}

.info-grid {
	display: grid;
	grid-template-columns: repeat(2, 1fr);
	gap: 16px;
}

.info-item {
	display: flex;
	align-items: flex-start;
	padding: 8px 0;
	min-height: 20px;
}

.info-item .label {
	flex-shrink: 0;
	width: 90px;
	font-weight: 500;
	color: #606266;
	font-size: 14px;
}

.info-item .value {
	flex: 1;
	color: #303133;
	font-size: 14px;
	word-break: break-all;
}

.question-content {
	background-color: #f8f9fa;
	padding: 16px;
	border-radius: 6px;
	border-left: 4px solid #409eff;
	font-size: 15px;
	line-height: 1.6;
	color: #303133;
}

.options-container {
	background-color: #fafafa;
	padding: 16px;
	border-radius: 6px;
}

.option-item {
	display: flex;
	align-items: center;
	padding: 8px 0;
	border-bottom: 1px solid #eee;
	transition: all 0.2s ease;
}

.option-item:last-child {
	border-bottom: none;
}

.option-item.correct-option {
	background-color: #f0f9ff;
	padding: 12px 16px;
	margin: 0 -16px;
	border-radius: 6px;
	border: 1px solid #b3d8ff;
}

.option-label {
	flex-shrink: 0;
	width: 30px;
	font-weight: 600;
	color: #606266;
	font-size: 14px;
}

.option-text {
	flex: 1;
	color: #303133;
	font-size: 14px;
	line-height: 1.5;
}

.correct-badge {
	flex-shrink: 0;
	display: flex;
	align-items: center;
	gap: 4px;
	color: #67c23a;
	font-weight: 500;
	font-size: 12px;
	background-color: #f0f9ff;
	padding: 4px 8px;
	border-radius: 4px;
	margin-left: 12px;
}

.analysis-content {
	background-color: #fffbe6;
	padding: 16px;
	border-radius: 6px;
	border-left: 4px solid #e6a23c;
	font-size: 14px;
	line-height: 1.6;
	color: #606266;
}

.question-type-tag {
	font-weight: 500;
}

/* 正确答案显示区域样式 */
.correct-answer-section {
	margin-top: 20px;
	padding-top: 16px;
	border-top: 1px dashed #dcdfe6;
}

.section-subtitle {
	display: flex;
	align-items: center;
	gap: 8px;
	margin: 0 0 12px 0;
	font-size: 15px;
	font-weight: 600;
	color: #303133;
}

.section-subtitle .el-icon {
	color: #67c23a;
	font-size: 16px;
}

.correct-answer-content {
	display: flex;
	align-items: center;
	justify-content: flex-start;
}

.answer-highlight {
	background-color: #f0f9ff;
	color: #67c23a;
	font-weight: 600;
	font-size: 16px;
	padding: 12px 20px;
	border-radius: 6px;
	border: 2px solid #b3d8ff;
	display: inline-block;
	box-shadow: 0 2px 4px rgba(103, 194, 58, 0.1);
}

/* 响应式详情弹窗 */
@media (max-width: 768px) {
	.question-detail-container .info-grid {
		grid-template-columns: 1fr;
		gap: 12px;
	}

	.question-detail-container .info-item {
		flex-direction: column;
		align-items: flex-start;
	}

	.question-detail-container .info-item .label {
		width: auto;
		margin-bottom: 4px;
	}
}

/* 批量操作区域样式 */
.batch-operations {
	display: flex;
	align-items: center;
	justify-content: space-between;
	padding: 12px 20px;
	margin: 16px 0;
	background: linear-gradient(135deg, #f8f9ff 0%, #f0f2ff 100%);
	border: 1px solid #e1e8ff;
	border-radius: 8px;
	box-shadow: 0 2px 8px rgba(96, 165, 250, 0.1);
	animation: slideDown 0.3s ease-out;
}

@keyframes slideDown {
	from {
		opacity: 0;
		transform: translateY(-10px);
	}
	to {
		opacity: 1;
		transform: translateY(0);
	}
}

.batch-info {
	display: flex;
	align-items: center;
	gap: 8px;
	color: #409eff;
	font-weight: 500;
}

.batch-info .el-icon {
	font-size: 18px;
}

.selected-count {
	color: #1d4ed8;
	font-size: 14px;
	background: rgba(59, 130, 246, 0.1);
	padding: 4px 12px;
	border-radius: 16px;
	border: 1px solid rgba(59, 130, 246, 0.2);
}

.batch-buttons {
	display: flex;
	align-items: center;
	gap: 12px;
}

.batch-btn {
	display: flex;
	align-items: center;
	gap: 4px;
	padding: 8px 16px;
	border-radius: 6px;
	font-size: 13px;
	font-weight: 500;
	transition: all 0.2s ease;
	box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
}

.batch-btn:hover {
	transform: translateY(-1px);
	box-shadow: 0 4px 12px rgba(0, 0, 0, 0.1);
}

.batch-btn .el-icon {
	font-size: 14px;
}

/* 响应式设计 */
@media (max-width: 768px) {
	.batch-operations {
		flex-direction: column;
		align-items: stretch;
		gap: 12px;
		padding: 16px;
	}

	.batch-info,
	.batch-buttons {
		justify-content: center;
	}

	.batch-buttons {
		flex-wrap: wrap;
		gap: 8px;
	}

	.batch-btn {
		flex: 1;
		min-width: 100px;
		justify-content: center;
	}
}

/* 批量修改状态对话框样式 */
.batch-status-content {
	padding: 0;
}

.batch-status-info {
	display: flex;
	align-items: center;
	gap: 8px;
	margin: 0 0 20px 0;
	padding: 16px;
	background-color: #f8f9fa;
	border-radius: 8px;
	border-left: 4px solid #409eff;
	font-size: 15px;
	color: #606266;
	line-height: 1.5;
}

.batch-status-info .el-icon {
	color: #409eff;
	font-size: 18px;
	flex-shrink: 0;
}

.batch-status-info .highlight {
	color: #409eff;
	font-weight: 600;
	background: rgba(64, 158, 255, 0.1);
	padding: 2px 8px;
	border-radius: 4px;
	margin: 0 4px;
}

.status-selector {
	margin: 20px 0;
}

.status-selector .el-form-item {
	margin-bottom: 0;
}

.status-selector .el-select {
	width: 100%;
}

.status-option {
	display: flex;
	align-items: center;
	justify-content: flex-start;
	width: 100%;
}

/* 状态标签样式优化 */
.el-tag {
  font-weight: 500;
  border-radius: 4px;
  padding: 4px 12px;
}

.status-option .el-tag {
	font-weight: 500;
}

/* 下拉框选项样式优化 */
.el-select-dropdown__item {
	padding: 12px 20px;
	height: auto;
	line-height: 1.4;
}

/* 确定按钮样式 */
.dialog-footer {
	display: flex;
	justify-content: flex-end;
	gap: 12px;
	padding-top: 20px;
	border-top: 1px solid #f0f0f0;
}

/* 加载状态样式 */
.dialog-footer .el-button.is-loading {
	opacity: 0.8;
}

/* 响应式设计 */
@media (max-width: 768px) {
	.batch-status-content {
		padding: 0;
	}

	.batch-status-info {
		flex-direction: column;
		align-items: flex-start;
		text-align: left;
		padding: 12px;
		font-size: 14px;
	}

	.batch-status-info .el-icon {
		margin-bottom: 8px;
	}

	.dialog-footer {
		flex-direction: column-reverse;
	}

	.dialog-footer .el-button {
		width: 100%;
		margin: 0;
	}
}
</style>