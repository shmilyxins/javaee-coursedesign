<template>
	<div class="paper-management-container">
		<h1 class="page-title">试卷管理</h1>
		<el-card class="main-card">
			<!-- 筛选搜索区域 -->
			<div class="filter-section">
				<div class="filter-row">
					<div class="filter-item">
						<label class="filter-label">试卷名称：</label>
						<el-input v-model="searchKeyword" placeholder="请输入试卷名称" style="width: 180px;" clearable @keyup.enter="searchPaper">
						</el-input>
					</div>
					<div class="filter-item">
						<label class="filter-label">组卷类型：</label>
						<el-select v-model="searchType" placeholder="请选择" clearable style="width: 120px;">
							<el-option label="自动组卷" :value="1"></el-option>
							<el-option label="手动组卷" :value="2"></el-option>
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
						<el-button type="success" @click="searchPaper" class="search-btn">
							<el-icon><Search /></el-icon> 搜索
						</el-button>
						<el-button @click="resetSearch" class="reset-btn">
							<el-icon><RefreshLeft /></el-icon> 重置
						</el-button>
						<el-button type="primary" @click="showAddDialog" class="add-btn">
							<el-icon><Plus /></el-icon> 新增试卷
						</el-button>
					</div>
				</div>
			</div>

			<!-- 批量操作按钮组 -->
			<div class="batch-operations" v-if="selectedPapers.length > 0">
				<div class="batch-info">
					<el-icon><Select /></el-icon>
					<span class="selected-count">已选择 {{ selectedPapers.length }} 个试卷</span>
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

			<!-- 试卷表格 -->
			<el-table :data="paperList" border :cell-style="{ padding: '12px' }" style="width: 100%"
				:header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }" empty-text="暂无数据"
				v-loading="loading" @selection-change="handleSelectionChange" ref="paperTable">
				<el-table-column type="selection" width="55" align="center" />
				<el-table-column prop="id" label="ID" width="80" align="center"></el-table-column>
				<el-table-column prop="name" label="试卷名称" width="150" align="center"
					show-overflow-tooltip></el-table-column>
				<el-table-column prop="description" label="试卷描述" width="200" align="center"
					show-overflow-tooltip></el-table-column>
				<el-table-column label="组卷类型" width="130" align="center">
					<template #default="scope">
						<el-tag :type="scope.row.type === 1 ? 'primary' : 'success'">
							{{ scope.row.type === 1 ? '自动组卷' : '手动组卷' }}
						</el-tag>
					</template>
				</el-table-column>
				<el-table-column prop="totalTime" label="建议时长(分钟)" width="130" align="center"></el-table-column>
				<el-table-column prop="totalScore" label="总分" width="80" align="center"></el-table-column>
				<el-table-column label="状态" width="100" align="center">
					<template #default="scope">
						<el-tag :type="scope.row.status === 1 ? 'success' : 'danger'">
							{{ scope.row.status === 1 ? '启用' : '禁用' }}
						</el-tag>
					</template>
				</el-table-column>
				<el-table-column label="创建时间" width="180" align="center">
					<template #default="scope">
						{{ new Date(scope.row.createTime).toLocaleString('zh-CN') }}
					</template>
				</el-table-column>
				<el-table-column label="创建者" width="100" align="center">
					<template #default="scope">
						{{ getCreatorName(scope.row.creatorId) }}
					</template>
				</el-table-column>
				<el-table-column label="试卷题目" align="center" width="140">
					<template #default="scope">
						<el-button size="small" @click="manageQuestions(scope.row)" class="question-btn">
							<el-icon>
								<Collection />
							</el-icon> 管理题目
						</el-button>
					</template>
				</el-table-column>
				<el-table-column label="操作" align="center" width="320" fixed="right">
					<template #default="scope">
						<div class="operation-btn-group">
							<el-button size="small" @click="showDetailDialog(scope.row)" class="detail-btn">
								<el-icon>
									<View />
								</el-icon> 详情
							</el-button>
							<el-button size="small" @click="showEditDialog(scope.row)" class="edit-btn">
								<el-icon>
									<Edit />
								</el-icon> 编辑
							</el-button>
							<el-button size="small" type="danger" @click="deletePaper(scope.row.id)" class="delete-btn">
								<el-icon>
									<Delete />
								</el-icon> 删除
							</el-button>
						</div>
					</template>
				</el-table-column>
			</el-table>

			<!-- 分页 -->
			<el-pagination background layout="prev, pager, next, sizes, total" :total="total" :page-size="pageSize"
				:current-page="currentPage" @size-change="handleSizeChange" @current-change="handleCurrentChange"
				class="pagination" />
		</el-card>

		<!-- 自动组卷设置对话框 -->
		<el-dialog title="自动组卷设置" v-model="autoAssemblyDialogVisible" width="600px"
			:before-close="handleAutoAssemblyClose" :destroy-on-close="true">
			<el-form :model="autoAssemblyForm" :rules="autoAssemblyRules" ref="autoAssemblyFormRef" label-width="120px">
				<el-form-item label="试卷难度">
					<el-radio-group v-model="autoAssemblyForm.difficulty">
						<el-radio :label="1">简单</el-radio>
						<el-radio :label="2">中等</el-radio>
						<el-radio :label="3">困难</el-radio>
					</el-radio-group>
				</el-form-item>
				<el-form-item label="学科范围">
					<el-select v-model="autoAssemblyForm.subjects" placeholder="请选择学科范围" multiple clearable style="width: 100%">
						<el-option label="中药学" value="中药学"></el-option>
						<el-option label="方剂学" value="方剂学"></el-option>
						<el-option label="中医基础理论" value="中医基础理论"></el-option>
						<el-option label="诊断学" value="诊断学"></el-option>
						<el-option label="针灸学" value="针灸学"></el-option>
					</el-select>
				</el-form-item>
				<el-divider content-position="left">题目数量设置</el-divider>
				<el-form-item label="单选题数量">
					<el-input-number v-model="autoAssemblyForm.singleChoiceCount" :min="0" :max="100"
						controls-position="right" />
					<span class="unit">题 × </span>
					<el-input-number v-model="autoAssemblyForm.singleChoiceScore" :min="1" :max="50"
						controls-position="right" />
					<span class="unit">分/题</span>
				</el-form-item>
				<el-form-item label="多选题数量">
					<el-input-number v-model="autoAssemblyForm.multipleChoiceCount" :min="0" :max="100"
						controls-position="right" />
					<span class="unit">题 × </span>
					<el-input-number v-model="autoAssemblyForm.multipleChoiceScore" :min="1" :max="50"
						controls-position="right" />
					<span class="unit">分/题</span>
				</el-form-item>
				<el-form-item label="判断题数量">
					<el-input-number v-model="autoAssemblyForm.judgeCount" :min="0" :max="100" controls-position="right" />
					<span class="unit">题 × </span>
					<el-input-number v-model="autoAssemblyForm.judgeScore" :min="1" :max="50"
						controls-position="right" />
					<span class="unit">分/题</span>
				</el-form-item>
				<el-divider content-position="left">预计统计</el-divider>
				<el-form-item label="总题目数">
					<span class="stat-text">{{ totalAutoQuestions }}</span>
				</el-form-item>
				<el-form-item label="预计总分">
					<span class="stat-text" :class="{ 'score-mismatch': totalAutoScore !== form.totalScore }">
						{{ totalAutoScore }}
					</span>
					<span class="unit">（试卷总分：{{ form.totalScore }}）</span>
				</el-form-item>
			</el-form>
			<template #footer>
				<div class="dialog-footer">
					<el-button @click="autoAssemblyDialogVisible = false">取消</el-button>
					<el-button type="primary" @click="startAutoAssembly" :loading="autoAssemblyLoading">开始组卷</el-button>
				</div>
			</template>
		</el-dialog>

		<!-- 添加/编辑试卷对话框 -->
		<el-dialog :title="dialogTitle" v-model="dialogVisible" width="500px" :before-close="handleClose"
			:destroy-on-close="true">
			<el-form :model="form" :rules="paperRules" ref="paperFormRef" label-width="100px" style="max-width: 600px"
				class="paper-form">
				<el-form-item label="ID" v-if="!isAdd">
					<el-input v-model="form.id" readonly />
				</el-form-item>
				<el-form-item label="试卷名称" prop="name">
					<el-input v-model="form.name" placeholder="请输入试卷名称"></el-input>
				</el-form-item>
				<el-form-item label="试卷描述" prop="description">
					<el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入试卷描述"></el-input>
				</el-form-item>
				<el-form-item label="组卷类型" prop="type">
					<el-select v-model="form.type" placeholder="请选择组卷类型" :disabled="!isAdd">
						<el-option label="自动组卷" :value="1"></el-option>
						<el-option label="手动组卷" :value="2"></el-option>
					</el-select>
					<span v-if="!isAdd" class="type-readonly-tip">
						<el-icon><InfoFilled /></el-icon>
						组卷类型创建后不可修改
					</span>
				</el-form-item>
				<el-form-item label="建议时长" prop="totalTime">
					<el-input-number v-model="form.totalTime" :min="1" :max="300" controls-position="right" />
					<span class="unit">分钟</span>
				</el-form-item>
				<el-form-item label="总分" prop="totalScore">
					<el-input-number v-model="form.totalScore" :min="1" :max="1000" controls-position="right" />
					<span class="unit">分</span>
				</el-form-item>
				<el-form-item label="状态" prop="status">
					<el-radio-group v-model="form.status" class="gender-group">
						<el-radio :label="1">启用</el-radio>
						<el-radio :label="0">禁用</el-radio>
					</el-radio-group>
				</el-form-item>
			</el-form>
			<template #footer>
				<div class="dialog-footer">
					<el-button @click="dialogVisible = false">取消</el-button>
					<el-button type="primary" @click="savePaper">确认</el-button>
				</div>
			</template>
		</el-dialog>

		<!-- 管理题目对话框 -->
		<el-dialog title="管理试卷题目" v-model="questionDialogVisible" width="80%" :before-close="handleQuestionDialogClose"
			:destroy-on-close="true">
			<div class="question-management">
				<div class="question-search">
					<el-input v-model="questionSearchKeyword" placeholder="搜索题目内容" style="width: 300px;" clearable @keyup.enter="searchQuestions">
						<template #prefix>
							<el-icon class="search-icon">
								<Search />
							</el-icon>
						</template>
					</el-input>
					<el-button type="success" @click="searchQuestions" class="search-btn">
						<el-icon>
							<Search />
						</el-icon> 搜索
					</el-button>
					<el-button @click="resetQuestionSearch" class="reset-btn">重置</el-button>
				</div>

				<!-- 题目统计信息 -->
				<div class="question-stats">
					<div class="stat-item">
						<el-icon class="stat-icon"><Collection /></el-icon>
						<span class="stat-label">试卷题目数量：</span>
						<span class="stat-value">{{ paperQuestions.length }}</span>
						<span class="stat-unit">题</span>
					</div>
					<div class="stat-item">
						<el-icon class="stat-icon"><Select /></el-icon>
						<span class="stat-label">已勾选：</span>
						<span class="stat-value">{{ selectedAvailableQuestions.length }}</span>
						<span class="stat-unit">题</span>
					</div>
					<div class="stat-item">
						<el-icon class="stat-icon"><Document /></el-icon>
						<span class="stat-label">已选题目总分：</span>
						<span class="stat-value" :class="{ 'score-mismatch': totalQuestionsScore !== currentPaperTotalScore }">{{ totalQuestionsScore }}</span>
						<span class="stat-unit">分</span>
					</div>
					<div class="stat-item">
						<el-icon class="stat-icon"><Trophy /></el-icon>
						<span class="stat-label">试卷总分：</span>
						<span class="stat-value">{{ currentPaperTotalScore }}</span>
						<span class="stat-unit">分</span>
					</div>
				</div>

				<div class="question-content">
					<div class="available-questions">
						<h3>可选题目</h3>
						<el-table :data="availableQuestions" border height="300" :cell-style="{ padding: '8px' }"
							style="width: 100%" :header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
							empty-text="暂无数据" @selection-change="handleAvailableSelectionChange">
							<el-table-column type="selection" width="50" align="center"></el-table-column>
							<el-table-column prop="id" label="ID" width="80" align="center"></el-table-column>
							<el-table-column prop="content" label="题目内容" width="200" align="center"
								show-overflow-tooltip></el-table-column>
							<el-table-column label="类型" width="120" align="center">
								<template #default="scope">
									<el-tag
										:type="scope.row.type === 1 ? 'primary' : (scope.row.type === 2 ? 'success' : 'warning')">
										{{ scope.row.type === 1 ? '单选题' : (scope.row.type === 2 ? '多选题' : '判断题') }}
									</el-tag>
								</template>
							</el-table-column>
							<el-table-column prop="subject" label="学科" width="100" align="center"></el-table-column>
							<el-table-column label="难度" width="150" align="center">
								<template #default="scope">
									<el-rate v-model="scope.row.difficulty" disabled :max="5" />
								</template>
							</el-table-column>
						</el-table>

						<div class="question-actions">
							<span class="score-label">设置题目分数：</span>
							<el-input-number v-model="selectedScore" :min="1" :max="100" size="small"
								controls-position="right" style="width: 70px;" />
							<el-button type="primary" @click="addQuestionsToPaper"
								:disabled="selectedAvailableQuestions.length === 0">添加选中题目</el-button>
						</div>
					</div>

					<div class="paper-questions">
						<h3>试卷题目</h3>
						<el-table :data="paperQuestions" border height="300" :cell-style="{ padding: '8px' }"
							style="width: 100%" :header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
							empty-text="暂无数据" @selection-change="handlePaperSelectionChange">
							<el-table-column type="selection" width="50" align="center"></el-table-column>
							<el-table-column prop="id" label="ID" width="80" align="center"></el-table-column>
							<el-table-column prop="content" label="题目内容" width="200" align="center"
								show-overflow-tooltip></el-table-column>
							<el-table-column label="类型" width="120" align="center">
								<template #default="scope">
									<el-tag
										:type="scope.row.type === 1 ? 'primary' : (scope.row.type === 2 ? 'success' : 'warning')">
										{{ scope.row.type === 1 ? '单选题' : (scope.row.type === 2 ? '多选题' : '判断题') }}
									</el-tag>
								</template>
							</el-table-column>
							<el-table-column prop="subject" label="学科" width="100" align="center"></el-table-column>
							<el-table-column label="分数" width="120" align="center">
								<template #default="scope">
									<el-input-number v-model="scope.row.score" :min="1" :max="100" size="small"
										@change="(value) => handleScoreChange(scope.row, value)"
										controls-position="right" style="width: 70px;" />
								</template>
							</el-table-column>
							<el-table-column label="难度" width="150" align="center">
								<template #default="scope">
									<el-rate v-model="scope.row.difficulty" disabled :max="5" />
								</template>
							</el-table-column>
							<el-table-column label="排序" width="120" align="center">
								<template #default="scope">
									<el-input-number v-model="scope.row.sort" :min="1" :max="1000" size="small"
										@change="(value) => handleSortChange(scope.row, value)"
										controls-position="right" style="width: 70px;" />
								</template>
							</el-table-column>
						</el-table>

						<div class="question-actions">
							<el-button type="danger" @click="removeQuestionsFromPaper"
								:disabled="selectedPaperQuestions.length === 0">移除选中题目</el-button>
						</div>
					</div>
				</div>
			</div>

			<template #footer>
				<div class="dialog-footer">
					<el-button @click="questionDialogVisible = false">取消</el-button>
					<el-button type="primary" @click="savePaperQuestions">保存题目</el-button>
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
					已选择 <span class="highlight">{{ selectedPapers.length }}</span> 个试卷，请选择要设置的状态：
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

		<!-- 试卷详情对话框 -->
		<el-dialog title="试卷详情" v-model="detailDialogVisible" width="700px" :before-close="handleDetailDialogClose"
			:destroy-on-close="true">
			<div class="paper-detail-container" v-if="selectedPaper">
				<!-- 基本信息 -->
				<div class="detail-section">
					<h3 class="section-title">
						<el-icon><Document /></el-icon> 基本信息
					</h3>
					<div class="info-grid">
						<div class="info-item">
							<span class="label">试卷ID：</span>
							<span class="value">{{ selectedPaper.id }}</span>
						</div>
						<div class="info-item">
							<span class="label">试卷名称：</span>
							<span class="value">{{ selectedPaper.name }}</span>
						</div>
						<div class="info-item">
							<span class="label">试卷描述：</span>
							<span class="value">{{ selectedPaper.description || '暂无描述' }}</span>
						</div>
						<div class="info-item">
							<span class="label">组卷类型：</span>
							<span class="value">
								<el-tag :type="selectedPaper.type === 1 ? 'primary' : 'success'">
									{{ selectedPaper.type === 1 ? '自动组卷' : '手动组卷' }}
								</el-tag>
							</span>
						</div>
						<div class="info-item">
							<span class="label">建议时长：</span>
							<span class="value">{{ selectedPaper.totalTime }} 分钟</span>
						</div>
						<div class="info-item">
							<span class="label">总分：</span>
							<span class="value">{{ selectedPaper.totalScore }} 分</span>
						</div>
						<div class="info-item">
							<span class="label">状态：</span>
							<span class="value">
								<el-tag :type="selectedPaper.status === 1 ? 'success' : 'danger'">
									{{ selectedPaper.status === 1 ? '启用' : '禁用' }}
								</el-tag>
							</span>
						</div>
						<div class="info-item">
							<span class="label">创建者：</span>
							<span class="value">{{ getCreatorName(selectedPaper.creatorId) }}</span>
						</div>
					</div>
				</div>

				<!-- 题目统计 -->
				<div class="detail-section" v-if="selectedPaper.questionStats">
					<h3 class="section-title">
						<el-icon><DataAnalysis /></el-icon> 题目统计
					</h3>
					<div class="info-grid">
						<div class="info-item">
							<span class="label">题目数量：</span>
							<span class="value">{{ selectedPaper.questionCount || 0 }} 题</span>
						</div>
						<div class="info-item">
							<span class="label">单选题：</span>
							<span class="value">{{ selectedPaper.questionStats.singleChoice || 0 }} 题</span>
						</div>
						<div class="info-item">
							<span class="label">多选题：</span>
							<span class="value">{{ selectedPaper.questionStats.multipleChoice || 0 }} 题</span>
						</div>
						<div class="info-item">
							<span class="label">判断题：</span>
							<span class="value">{{ selectedPaper.questionStats.judge || 0 }} 题</span>
						</div>
					</div>
				</div>
			</div>

			<template #footer>
				<div class="dialog-footer">
					<el-button @click="handleDetailDialogClose">关闭</el-button>
				</div>
			</template>
		</el-dialog>
	</div>
</template>

<script setup>
	import {
		ref,
		onMounted,
		reactive,
		watch,
		computed
	} from 'vue'
	import request from '../api/request.js'
	import {
		ElMessage,
		ElMessageBox
	} from 'element-plus'
	import {
		Edit,
		Delete,
		Search,
		Plus,
		Collection,
		View,
		Document,
		DataAnalysis,
		RefreshLeft,
		Select,
		Setting,
		CloseBold,
		Warning,
		Trophy,
		InfoFilled
	} from '@element-plus/icons-vue'

	// 数据相关
	const paperList = ref([])
	const loading = ref(false)
	const total = ref(0)
	const pageSize = ref(10)
	const currentPage = ref(1)

	// 批量操作相关
	const selectedPapers = ref([])
	const paperTable = ref(null)

	// 批量修改状态对话框相关
	const batchStatusDialogVisible = ref(false)
	const selectedStatus = ref('')
	const statusOptions = ref([
		{ label: '启用', value: '启用' },
		{ label: '禁用', value: '禁用' }
	])
	const batchStatusLoading = ref(false)

	// 用户ID到用户名的映射
	const userMap = ref(new Map())

	// 搜索相关
	const searchKeyword = ref('')
	const searchType = ref(null)
	const searchStatus = ref(null)

	// 对话框相关
	const dialogVisible = ref(false)
	const questionDialogVisible = ref(false)
	const autoAssemblyDialogVisible = ref(false)
	const dialogTitle = ref('')
	const isAdd = ref(false)
	const autoAssemblyLoading = ref(false)

	// 新创建的试卷ID（用于组卷后打开题目管理）
	const newlyCreatedPaperId = ref(null)
	const newlyCreatedPaper = ref(null)

	// 详情弹窗相关
	const detailDialogVisible = ref(false)
	const selectedPaper = ref(null)

	// 试卷表单
	const form = reactive({
		id: '',
		name: '',
		description: '',
		type: 1,
		totalTime: 120,
		totalScore: 100,
		status: 1,
		creatorId: null // 添加创建者ID字段
	})

	// 表单验证规则
	const paperRules = {
		name: [{
				required: true,
				message: '请输入试卷名称',
				trigger: 'blur'
			},
			{
				min: 1,
				max: 100,
				message: '长度在 1 到 100 个字符',
				trigger: 'blur'
			}
		],
		description: [{
			required: false,
			message: '请输入试卷描述',
			trigger: 'blur'
		}],
		type: [{
			required: true,
			message: '请选择组卷类型',
			trigger: 'blur'
		}],
		totalTime: [{
			required: true,
			message: '请输入建议时长',
			trigger: 'blur'
		}],
		totalScore: [{
			required: true,
			message: '请输入总分',
			trigger: 'blur'
		}],
		status: [{
			required: true,
			message: '请选择状态',
			trigger: 'blur'
		}]
	}

	// 表单引用
	const paperFormRef = ref()
	const autoAssemblyFormRef = ref()

	// 自动组卷表单
	const autoAssemblyForm = reactive({
		difficulty: 2,
		subjects: [],
		singleChoiceCount: 10,
		singleChoiceScore: 2,
		multipleChoiceCount: 5,
		multipleChoiceScore: 4,
		judgeCount: 5,
		judgeScore: 2
	})

	// 自动组卷验证规则
	const autoAssemblyRules = {
		difficulty: [{
			required: true,
			message: '请选择试卷难度',
			trigger: 'change'
		}]
	}

	// 计算自动组卷总题目数
	const totalAutoQuestions = computed(() => {
		return (autoAssemblyForm.singleChoiceCount || 0) +
		       (autoAssemblyForm.multipleChoiceCount || 0) +
		       (autoAssemblyForm.judgeCount || 0)
	})

	// 计算自动组卷预计总分
	const totalAutoScore = computed(() => {
		return (autoAssemblyForm.singleChoiceCount * autoAssemblyForm.singleChoiceScore || 0) +
		       (autoAssemblyForm.multipleChoiceCount * autoAssemblyForm.multipleChoiceScore || 0) +
		       (autoAssemblyForm.judgeCount * autoAssemblyForm.judgeScore || 0)
	})

	// 获取试卷列表数据（分页）
	function getData() {
		loading.value = true
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/paper/getPapersByPage',
			params: {
				pageNum: currentPage.value,
				pageSize: pageSize.value
			}
		}).then(res => {
			if (res.data.code === 0) {
				paperList.value = res.data.data.list || []
				total.value = res.data.data.total || 0
				// 获取创建者名称
				loadUserNames()
			} else {
				ElMessage.error('获取试卷列表失败: ' + res.data.msg)
			}
		}).catch(err => {
			ElMessage.error('获取试卷列表失败')
			console.error("获取试卷列表失败:", err)
		}).finally(() => {
			loading.value = false
		})
	}

	// 批量获取用户名称
	function loadUserNames() {
		// 收集所有唯一的创建者ID
		const creatorIds = [...new Set(paperList.value.map(p => p.creatorId).filter(id => id))]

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

	// 搜索试卷
	function searchPaper() {
		// 检查是否有筛选条件
		const hasFilter = searchKeyword.value.trim() ||
		                  searchType.value !== null ||
		                  searchStatus.value !== null

		if (!hasFilter) {
			getData()
			return
		}

		loading.value = true
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/paper/searchPapersByPage',
			params: {
				name: searchKeyword.value || '',
				pageNum: currentPage.value,
				pageSize: pageSize.value
			}
		}).then(res => {
			if (res.data.code === 0) {
				let filteredList = res.data.data.list || []

				// 前端筛选：按组卷类型筛选
				if (searchType.value !== null) {
					filteredList = filteredList.filter(item => item.type === searchType.value)
				}

				// 前端筛选：按状态筛选
				if (searchStatus.value !== null) {
					filteredList = filteredList.filter(item => item.status === searchStatus.value)
				}

				paperList.value = filteredList
				total.value = filteredList.length
				// 获取创建者名称
				loadUserNames()
			} else {
				ElMessage.error('搜索试卷失败: ' + res.data.msg)
			}
		}).catch(err => {
			ElMessage.error('搜索试卷失败')
			console.error("搜索试卷失败:", err)
		}).finally(() => {
			loading.value = false
		})
	}

	// 重置搜索
	function resetSearch() {
		searchKeyword.value = ''
		searchType.value = null
		searchStatus.value = null
		currentPage.value = 1
		getData()
	}

	// 分页相关方法
	function handleCurrentChange(page) {
		currentPage.value = page
		if (searchKeyword.value.trim()) {
			searchPaper()
		} else {
			getData()
		}
	}

	function handleSizeChange(size) {
		pageSize.value = size
		currentPage.value = 1
		if (searchKeyword.value.trim()) {
			searchPaper()
		} else {
			getData()
		}
	}

	// 显示添加对话框
	function showAddDialog() {
		isAdd.value = true
		dialogTitle.value = '新增试卷'
		dialogVisible.value = true
		resetForm()
	}

	// 显示编辑对话框
	function showEditDialog(row) {
		isAdd.value = false
		dialogTitle.value = '编辑试卷'
		dialogVisible.value = true

		// 赋值
		form.id = row.id
		form.name = row.name
		form.description = row.description
		form.type = row.type
		form.totalTime = row.totalTime
		form.totalScore = row.totalScore
		form.status = row.status
		form.creatorId = row.creatorId // 保存创建者ID
	}

	// 关闭对话框
	function handleClose() {
		dialogVisible.value = false
	}

	// 重置表单
	function resetForm() {
		form.id = ''
		form.name = ''
		form.description = ''
		form.type = 1
		form.totalTime = 120
		form.totalScore = 100
		form.status = 1
		form.creatorId = null // 重置创建者ID
	}

	// 显示详情对话框
	function showDetailDialog(row) {
		detailDialogVisible.value = true
		selectedPaper.value = { ...row }

		// 获取试卷题目统计信息
		getPaperQuestionStats(row.id)

		// 获取创建者名称（如果还没有缓存）
		if (row.creatorId && !userMap.value.has(row.creatorId)) {
			request({
				method: 'get',
				url: 'http://127.0.0.1:8080/findUserById',
				params: { id: row.creatorId }
			}).then(res => {
				if (res.data && res.data.data) {
					userMap.value.set(res.data.data.id, res.data.data.username)
				}
			}).catch(err => {
				console.error('获取创建者信息失败:', err)
			})
		}
	}

	// 获取试卷题目统计
	function getPaperQuestionStats(paperId) {
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/paper/getPaperWithQuestionsById',
			params: {
				id: paperId
			}
		}).then(res => {
			if (res.data.code === 0) {
				const questionList = res.data.paperWithQuestions.questionList || []

				// 统计题目数量
				selectedPaper.value.questionCount = questionList.length

				// 统计各类型题目数量
				selectedPaper.value.questionStats = {
					singleChoice: questionList.filter(q => q.type === 1).length,
					multipleChoice: questionList.filter(q => q.type === 2).length,
					judge: questionList.filter(q => q.type === 3).length,
					fillBlank: questionList.filter(q => q.type === 4).length
				}
			}
		}).catch(err => {
			console.error('获取试卷题目统计失败:', err)
			// 设置默认值
			selectedPaper.value.questionCount = 0
			selectedPaper.value.questionStats = {
				singleChoice: 0,
				multipleChoice: 0,
				judge: 0,
				fillBlank: 0
			}
		})
	}

	// 关闭详情对话框
	function handleDetailDialogClose() {
		detailDialogVisible.value = false
		selectedPaper.value = null
	}

	// 保存试卷
	function savePaper() {
		if (!paperFormRef.value) return

		paperFormRef.value.validate((valid) => {
			if (valid) {
				// 如果是新增且选择了自动组卷，先打开自动组卷设置弹窗
				if (isAdd.value && form.type === 1) {
					// 保存表单数据用于后续创建试卷
					newlyCreatedPaper.value = { ...form }
					newlyCreatedPaperId.value = null
					dialogVisible.value = false
					autoAssemblyDialogVisible.value = true
					return
				}

				// 如果是编辑操作，检查题目总分是否匹配
				if (!isAdd.value) {
					// 获取试卷题目进行总分验证
					return checkPaperQuestionsTotalScore().then(() => {
						proceedSavePaper()
					}).catch(() => {
						// 用户取消保存
					})
				}

				// 手动组卷的新增操作，直接保存试卷
				proceedSavePaper()
			}
		})
	}

	// 检查试卷题目总分是否与修改后的总分匹配
	function checkPaperQuestionsTotalScore() {
		return new Promise((resolve, reject) => {
			request({
				method: 'get',
				url: 'http://127.0.0.1:8080/paper/getPaperWithQuestionsById',
				params: { id: form.id }
			}).then(res => {
				if (res.data.code === 0) {
					const questionList = res.data.paperWithQuestions.questionList || []

					// 如果试卷没有题目，直接允许保存
					if (questionList.length === 0) {
						resolve()
						return
					}

					// 计算所有题目的总分
					const questionsTotalScore = questionList.reduce((sum, q) => sum + (q.score || 0), 0)

					// 比较题目总分与试卷总分
					if (questionsTotalScore !== form.totalScore) {
						// 显示警告对话框
						ElMessageBox.confirm(
							`该试卷已包含题目，当前所有题目总分为 ${questionsTotalScore} 分，与您设置的总分 ${form.totalScore} 分不匹配。是否继续保存？`,
							'总分不匹配警告',
							{
								confirmButtonText: '继续保存',
								cancelButtonText: '取消保存',
								type: 'warning',
								dangerouslyUseHTMLString: true
							}
						).then(() => {
							// 用户选择继续保存
							resolve()
						}).catch(() => {
							// 用户取消保存
							reject()
						})
					} else {
						// 总分匹配，直接允许保存
						resolve()
					}
				} else {
					// 获取题目失败，允许保存（避免阻塞用户操作）
					resolve()
				}
			}).catch(() => {
				// 接口调用失败，允许保存（避免阻塞用户操作）
				resolve()
			})
		})
	}

	// 执行保存试卷操作
	function proceedSavePaper() {
		// 手动组卷或编辑操作，直接保存试卷
		const url = isAdd.value ? 'addPaper' : 'updatePaper'

		// 获取当前登录用户的ID
		const currentUser = JSON.parse(localStorage.getItem('user') || '{}');
		const currentUserId = currentUser.id || 1; // 默认为管理员ID

		const params = {
			id: form.id,
			name: form.name,
			description: form.description,
			type: form.type,
			totalTime: form.totalTime,
			totalScore: form.totalScore,
			creatorId: isAdd.value ? currentUserId : form.creatorId, // 添加时用当前用户，更新时保留原创建者
			status: form.status
		}

		request({
			method: 'get',
			url: `http://127.0.0.1:8080/paper/${url}`,
			params: params
		}).then(res => {
			if (res.data.code === 0) {
				const paperId = res.data.data || res.data.paperId || form.id

				// 如果是新增操作，根据组卷类型执行不同操作
				if (isAdd.value) {
					if (form.type === 2) {
						// 手动组卷 - 打开题目管理弹窗
						ElMessage.success('试卷创建成功，请开始组卷')
						dialogVisible.value = false
						getData()

						// 获取新创建的试卷并打开题目管理
						request({
							method: 'get',
							url: 'http://127.0.0.1:8080/paper/getPapersByPage',
							params: { pageNum: 1, pageSize: 100 }
						}).then(listRes => {
							if (listRes.data.code === 0) {
								const newPaper = listRes.data.data.list.find(p => p.name === form.name)
								if (newPaper) {
									manageQuestions(newPaper)
								}
							}
						})
					}
				} else {
					// 编辑操作
					ElMessage.success('更新试卷成功')
					dialogVisible.value = false
					getData()
				}
			} else {
				ElMessage.error(isAdd.value ? '添加试卷失败: ' + res.data.msg : '更新试卷失败: ' + res.data
					.msg)
			}
		}).catch(err => {
			ElMessage.error(isAdd.value ? '添加试卷失败' : '更新试卷失败')
			console.error(err)
		})
	}

	// 开始自动组卷
	function startAutoAssembly() {
		if (!autoAssemblyFormRef.value) return

		autoAssemblyFormRef.value.validate((valid) => {
			if (valid) {
				// 验证学科范围
				if (!autoAssemblyForm.subjects || autoAssemblyForm.subjects.length === 0) {
					ElMessage.warning('请选择学科范围')
					return
				}

				// 验证题目数量
				if (totalAutoQuestions.value === 0) {
					ElMessage.warning('请至少设置一种题型的数量')
					return
				}

				// 验证总分是否匹配
				if (totalAutoScore.value !== newlyCreatedPaper.value.totalScore) {
					ElMessage.warning(`预计总分（${totalAutoScore.value}分）与试卷总分（${newlyCreatedPaper.value.totalScore}分）不匹配，请调整后再开始组卷`)
					return
				}

				autoAssemblyLoading.value = true

				// 获取当前登录用户的ID
				const currentUser = JSON.parse(localStorage.getItem('user') || '{}');
				const currentUserId = currentUser.id || 1;

				// 第一步：创建试卷
				const paperParams = {
					name: newlyCreatedPaper.value.name,
					description: newlyCreatedPaper.value.description,
					type: 1, // 自动组卷
					totalTime: newlyCreatedPaper.value.totalTime,
					totalScore: newlyCreatedPaper.value.totalScore,
					creatorId: currentUserId,
					status: newlyCreatedPaper.value.status
				}

				request({
					method: 'get',
					url: 'http://127.0.0.1:8080/paper/addPaper',
					params: paperParams
				}).then(res => {
					if (res.data.code === 0) {
						const paperId = res.data.data || res.data.paperId
						newlyCreatedPaperId.value = paperId

						// 第二步：自动组卷
						const assemblyParams = {
							paperId: paperId,
							difficulty: autoAssemblyForm.difficulty,
							subjects: autoAssemblyForm.subjects,
							questions: [
								{
									type: 1,
									count: autoAssemblyForm.singleChoiceCount,
									score: autoAssemblyForm.singleChoiceScore
								},
								{
									type: 2,
									count: autoAssemblyForm.multipleChoiceCount,
									score: autoAssemblyForm.multipleChoiceScore
								},
								{
									type: 3,
									count: autoAssemblyForm.judgeCount,
									score: autoAssemblyForm.judgeScore
								}
							].filter(q => q.count > 0)
						}

						return request({
							method: 'post',
							url: 'http://127.0.0.1:8080/paper/autoAssembly',
							data: assemblyParams
						})
					} else {
						throw new Error('创建试卷失败: ' + res.data.msg)
					}
				}).then(res => {
					if (res.data.code === 0) {
						ElMessage.success(`试卷创建并自动组卷成功！共添加 ${res.data.addedCount || totalAutoQuestions.value} 道题目`)
						autoAssemblyDialogVisible.value = false
						resetAutoAssemblyForm()
						newlyCreatedPaperId.value = null
						newlyCreatedPaper.value = null
						getData()
					} else {
						// 组卷失败，删除已创建的试卷
						return deletePaperAfterFailure(newlyCreatedPaperId.value, '自动组卷失败: ' + res.data.msg)
					}
				}).catch(err => {
					// 如果是创建试卷失败，不需要删除
					// 如果是组卷失败，试卷已经在上面被删除了
					ElMessage.error(err.message || '操作失败')
					console.error('自动组卷失败:', err)
				}).finally(() => {
					autoAssemblyLoading.value = false
				})
			}
		})
	}

	// 组卷失败后删除试卷
	function deletePaperAfterFailure(paperId, errorMessage) {
		return request({
			method: 'get',
			url: 'http://127.0.0.1:8080/paper/deletePaper',
			params: { id: paperId }
		}).then(() => {
			newlyCreatedPaperId.value = null
			newlyCreatedPaper.value = null
			ElMessage.error(errorMessage)
			throw new Error(errorMessage)
		}).catch(() => {
			newlyCreatedPaperId.value = null
			newlyCreatedPaper.value = null
			throw new Error(errorMessage)
		})
	}

	// 关闭自动组卷对话框
	function handleAutoAssemblyClose() {
		autoAssemblyDialogVisible.value = false
		resetAutoAssemblyForm()

		// 如果试卷已经创建（组卷已完成或失败），清理数据
		if (newlyCreatedPaperId.value) {
			ElMessageBox.confirm(
				'自动组卷未完成，是否删除该试卷？',
				'提示',
				{
					confirmButtonText: '删除试卷',
					cancelButtonText: '保留试卷',
					type: 'warning'
				}
			).then(() => {
				// 删除试卷
				request({
					method: 'get',
					url: 'http://127.0.0.1:8080/paper/deletePaper',
					params: { id: newlyCreatedPaperId.value }
				}).then(() => {
					ElMessage.success('试卷已删除')
					getData()
				})
				newlyCreatedPaperId.value = null
				newlyCreatedPaper.value = null
			}).catch(() => {
				// 保留试卷，刷新列表
				getData()
				newlyCreatedPaperId.value = null
				newlyCreatedPaper.value = null
			})
		} else {
			// 试卷还未创建，直接清理数据
			newlyCreatedPaper.value = null
		}
	}

	// 重置自动组卷表单
	function resetAutoAssemblyForm() {
		autoAssemblyForm.difficulty = 2
		autoAssemblyForm.subjects = []
		autoAssemblyForm.singleChoiceCount = 10
		autoAssemblyForm.singleChoiceScore = 2
		autoAssemblyForm.multipleChoiceCount = 5
		autoAssemblyForm.multipleChoiceScore = 4
		autoAssemblyForm.judgeCount = 5
		autoAssemblyForm.judgeScore = 2
		if (autoAssemblyFormRef.value) {
			autoAssemblyFormRef.value.resetFields()
		}
	}

	// 删除试卷
	function deletePaper(id) {
		ElMessageBox.confirm('确定要删除这个试卷吗？删除试卷将同时删除试卷中的所有题目关联关系。', '提示', {
			confirmButtonText: '确定',
			cancelButtonText: '取消',
			type: 'warning'
		}).then(() => {
			request({
				method: 'get',
				url: 'http://127.0.0.1:8080/paper/deletePaper',
				params: {
					id
				}
			}).then(res => {
				if (res.data.code === 0) {
					ElMessage.success('删除成功')
					getData() // 刷新列表
				} else {
					ElMessage.error('删除失败: ' + res.data.msg)
				}
			}).catch(err => {
				ElMessage.error('删除失败')
				console.error(err)
			})
		}).catch(() => {
			// 用户取消删除
		})
	}

	// 批量操作相关函数

	// 处理表格选择变化
	function handleSelectionChange(selection) {
		selectedPapers.value = selection
	}

	// 清空选择
	function clearSelection() {
		paperTable.value.clearSelection()
		selectedPapers.value = []
	}

	// 批量删除
	function batchDelete() {
		if (selectedPapers.value.length === 0) {
			ElMessage.warning('请选择要删除的试卷')
			return
		}

		const paperIds = selectedPapers.value.map(p => p.id)

		ElMessageBox.confirm(
			`确定要删除选中的 ${selectedPapers.value.length} 个试卷吗？删除试卷将同时删除试卷中的所有题目关联关系。`,
			'批量删除确认',
			{
				confirmButtonText: '确定删除',
				cancelButtonText: '取消',
				type: 'warning',
				dangerouslyUseHTMLString: true
			}
		).then(() => {
			// 逐个删除试卷
			const deletePromises = paperIds.map(id =>
				request({
					method: 'get',
					url: 'http://127.0.0.1:8080/paper/deletePaper',
					params: { id }
				})
			)

			Promise.all(deletePromises)
				.then(() => {
					ElMessage.success(`成功删除 ${selectedPapers.value.length} 个试卷`)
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
		if (selectedPapers.value.length === 0) {
			ElMessage.warning('请选择要修改状态的试卷')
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

		// 逐个更新状态
		const updatePromises = selectedPapers.value.map(paper =>
			request({
				method: 'get',
				url: 'http://127.0.0.1:8080/paper/updatePaper',
				params: {
					id: paper.id,
					name: paper.name,
					description: paper.description,
					type: paper.type,
					totalTime: paper.totalTime,
					totalScore: paper.totalScore,
					status: status
				}
			})
		)

		Promise.all(updatePromises)
			.then(() => {
				ElMessage.success(`成功将 ${selectedPapers.value.length} 个试卷状态设置为${selectedStatus.value}`)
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

	// 管理题目相关
	const currentPaperId = ref(null)
	const currentPaperTotalScore = ref(0) // 当前试卷总分
	const availableQuestions = ref([])
	const paperQuestions = ref([])
	const questionSearchKeyword = ref('')
	const selectedAvailableQuestions = ref([])
	const selectedPaperQuestions = ref([])
	const selectedScore = ref(1)

	// 计算已选题目总分
	const totalQuestionsScore = computed(() => {
		return paperQuestions.value.reduce((sum, question) => {
			return sum + (question.score || 0)
		}, 0)
	})

	// 管理试卷题目
	function manageQuestions(paper) {
		currentPaperId.value = paper.id
		currentPaperTotalScore.value = paper.totalScore // 保存试卷总分
		questionDialogVisible.value = true
		getAvailableQuestions()
		getPaperQuestions()
	}

	// 获取可选题目
	function getAvailableQuestions() {
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/questionListByPage',
			params: {
				pageSize: 1000, // 获取所有题目
				pageNum: 1
			}
		}).then(res => {
			if (res.data.code === 0) {
				availableQuestions.value = res.data.data.list || []
			} else {
				ElMessage.error('获取题目列表失败: ' + res.data.msg)
			}
		}).catch(err => {
			ElMessage.error('获取题目列表失败')
			console.error("获取题目列表失败:", err)
		})
	}

	// 获取试卷中的题目
	function getPaperQuestions() {
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/paper/getPaperWithQuestionsById',
			params: {
				id: currentPaperId.value
			}
		}).then(res => {
			if (res.data.code === 0) {
				paperQuestions.value = res.data.paperWithQuestions.questionList || []
			} else {
				ElMessage.error('获取试卷题目失败: ' + res.data.msg)
			}
		}).catch(err => {
			ElMessage.error('获取试卷题目失败')
			console.error("获取试卷题目失败:", err)
		})
	}

	// 搜索题目
	function searchQuestions() {
		if (!questionSearchKeyword.value.trim()) {
			getAvailableQuestions()
			return
		}

		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/searchQuestion',
			params: {
				keyword: questionSearchKeyword.value
			}
		}).then(res => {
			if (res.data.code === 0) {
				availableQuestions.value = res.data.data || []
			} else {
				ElMessage.error('搜索题目失败: ' + res.data.msg)
			}
		}).catch(err => {
			ElMessage.error('搜索题目失败')
			console.error("搜索题目失败:", err)
		})
	}

	// 重置题目搜索
	function resetQuestionSearch() {
		questionSearchKeyword.value = ''
		getAvailableQuestions()
	}

	// 处理可选题目选择变化
	function handleAvailableSelectionChange(selection) {
		selectedAvailableQuestions.value = selection
	}

	// 处理试卷题目选择变化
	function handlePaperSelectionChange(selection) {
		selectedPaperQuestions.value = selection
	}

	// 处理分数变化
	function handleScoreChange(question, value) {
		// 更新题目分数
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/paper/updateQuestionScoreInPaper',
			params: {
				paperId: currentPaperId.value,
				questionId: question.id,
				score: value
			}
		}).then(res => {
			if (res.data.code === 0) {
				ElMessage.success('题目分数更新成功')
			} else {
				ElMessage.error('题目分数更新失败: ' + res.data.msg)
			}
		}).catch(err => {
			ElMessage.error('题目分数更新失败')
			console.error("题目分数更新失败:", err)
		})
	}

	// 处理排序变化
	function handleSortChange(question, value) {
		// 更新题目排序
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/paper/updateQuestionSortInPaper',
			params: {
				paperId: currentPaperId.value,
				questionId: question.id,
				sort: value
			}
		}).then(res => {
			if (res.data.code === 0) {
				ElMessage.success('题目排序更新成功')
			} else {
				ElMessage.error('题目排序更新失败: ' + res.data.msg)
			}
		}).catch(err => {
			ElMessage.error('题目排序更新失败')
			console.error("题目排序更新失败:", err)
		})
	}

	// 计算下一个序号
	function getNextSortNumber() {
		if (paperQuestions.value.length === 0) {
			return 1;
		}

		// 找到当前最大的序号并加1
		const maxSort = Math.max(...paperQuestions.value.map(q => q.sort || 0));
		return maxSort + 1;
	}

	// 添加题目到试卷
	function addQuestionsToPaper() {
		if (selectedAvailableQuestions.value.length === 0) {
			ElMessage.warning('请先选择要添加的题目')
			return
		}

		let successCount = 0
		let failCount = 0

		// 获取下一个序号
		const nextSort = getNextSortNumber();

		selectedAvailableQuestions.value.forEach((question, index) => {
			request({
				method: 'get',
				url: 'http://127.0.0.1:8080/paper/addQuestionToPaper',
				params: {
					paperId: currentPaperId.value,
					questionId: question.id,
					score: selectedScore.value,
					sort: nextSort + index // 自动递增序号
				}
			}).then(res => {
				if (res.data.code === 0) {
					successCount++
				} else {
					failCount++
				}

				// 检查是否所有请求都已完成
				if (successCount + failCount === selectedAvailableQuestions.value.length) {
					if (successCount > 0) {
						ElMessage.success(`成功添加 ${successCount} 道题目`)
					}
					if (failCount > 0) {
						ElMessage.error(`${failCount} 道题目添加失败`)
					}

					// 刷新题目列表
					getPaperQuestions()
				}
			}).catch(err => {
				failCount++
				console.error("添加题目失败:", err)

				// 检查是否所有请求都已完成
				if (successCount + failCount === selectedAvailableQuestions.value.length) {
					if (successCount > 0) {
						ElMessage.success(`成功添加 ${successCount} 道题目`)
					}
					ElMessage.error(`${failCount} 道题目添加失败`)

					// 刷新题目列表
					getPaperQuestions()
				}
			})
		})
	}

	// 从试卷中移除题目
	function removeQuestionsFromPaper() {
		if (selectedPaperQuestions.value.length === 0) {
			ElMessage.warning('请先选择要移除的题目')
			return
		}

		let successCount = 0
		let failCount = 0

		selectedPaperQuestions.value.forEach(question => {
			request({
				method: 'get',
				url: 'http://127.0.0.1:8080/paper/removeQuestionFromPaper',
				params: {
					paperId: currentPaperId.value,
					questionId: question.id
				}
			}).then(res => {
				if (res.data.code === 0) {
					successCount++
				} else {
					failCount++
				}

				// 检查是否所有请求都已完成
				if (successCount + failCount === selectedPaperQuestions.value.length) {
					if (successCount > 0) {
						ElMessage.success(`成功移除 ${successCount} 道题目`)
					}
					if (failCount > 0) {
						ElMessage.error(`${failCount} 道题目移除失败`)
					}

					// 移除完成后自动重新排序题目
					autoReorderQuestions()
				}
			}).catch(err => {
				failCount++
				console.error("移除题目失败:", err)

				// 检查是否所有请求都已完成
				if (successCount + failCount === selectedPaperQuestions.value.length) {
					if (successCount > 0) {
						ElMessage.success(`成功移除 ${successCount} 道题目`)
					}
					ElMessage.error(`${failCount} 道题目移除失败`)

					// 移除完成后自动重新排序题目
					autoReorderQuestions()
				}
			})
		})
	}

	// 自动重新排序试卷题目（移除题目后调用）
	function autoReorderQuestions() {
		// 先刷新题目列表获取最新的题目
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/paper/getPaperWithQuestionsById',
			params: {
				id: currentPaperId.value
			}
		}).then(res => {
			if (res.data.code === 0) {
				const questionList = res.data.paperWithQuestions.questionList || []

				// 按原sort值排序后重新分配序号
				const sortedQuestions = questionList.sort((a, b) => (a.sort || 0) - (b.sort || 0))

				// 收集所有需要更新的请求
				const updatePromises = []

				sortedQuestions.forEach((question, index) => {
					const newSort = index + 1

					// 只有当序号发生变化时才更新
					if (question.sort !== newSort) {
						const promise = request({
							method: 'get',
							url: 'http://127.0.0.1:8080/paper/updateQuestionSortInPaper',
							params: {
								paperId: currentPaperId.value,
								questionId: question.id,
								sort: newSort
							}
						}).catch(err => {
							console.error("更新题目排序失败:", err)
							// 即使失败也继续，不影响其他题目的更新
						})
						updatePromises.push(promise)
					}
				})

				// 等待所有更新请求完成后再刷新列表
				Promise.all(updatePromises).then(() => {
					// 刷新题目列表
					getPaperQuestions()
				}).catch(() => {
					// 即使有失败也刷新列表
					getPaperQuestions()
				})
			} else {
				// 获取题目失败，也刷新列表
				getPaperQuestions()
			}
		}).catch(err => {
			console.error("获取试卷题目失败:", err)
			// 即使失败也刷新列表
			getPaperQuestions()
		})
	}

	// 保存试卷题目
	function savePaperQuestions() {
		// 验证总分是否相等
		if (totalQuestionsScore.value !== currentPaperTotalScore.value) {
			ElMessage.error(`保存失败！已选题目总分（${totalQuestionsScore.value}分）与试卷总分（${currentPaperTotalScore.value}分）不相等，请调整题目分数后再保存。`)
			return
		}

		// 获取当前试卷的所有题目ID和分数
		const paperQuestionsData = paperQuestions.value.map(question => ({
			questionId: question.id,
			score: question.score,
			sort: question.sort
		}));

		// 调用后端API保存试卷题目
		request({
			method: 'post',
			url: 'http://127.0.0.1:8080/paper/savePaperQuestions',
			data: {
				paperId: currentPaperId.value,
				paperQuestions: paperQuestionsData
			}
		}).then(res => {
			if (res.data.code === 0) {
				ElMessage.success('题目保存成功');
				questionDialogVisible.value = false;
			} else {
				ElMessage.error('保存题目失败: ' + res.data.msg);
			}
		}).catch(err => {
			ElMessage.error('保存题目失败');
			console.error("保存题目失败:", err);
		});
	}

	// 关闭题目管理对话框
	function handleQuestionDialogClose() {
		questionDialogVisible.value = false
		currentPaperId.value = null
		currentPaperTotalScore.value = 0 // 重置试卷总分
		availableQuestions.value = []
		paperQuestions.value = []
		selectedAvailableQuestions.value = []
		selectedPaperQuestions.value = []
	}

	// 组件挂载时获取数据
	onMounted(() => {
		getData()
	})
</script>

<style scoped>
	.paper-management-container {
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

	.search-btn,
	.reset-btn {
		padding: 8px 16px;
	}

	.add-btn {
		padding: 8px 16px;
		margin-left: auto;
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

	.pagination {
		margin-top: 20px;
		text-align: center;
		padding: 10px 0;
	}

	.paper-form {
		margin-top: 15px;
	}

	.gender-group {
		display: flex;
		gap: 20px;
		margin-top: 5px;
	}

	.unit {
		margin-left: 10px;
		color: #666;
	}

	/* 组卷类型只读提示样式 */
	.type-readonly-tip {
		display: flex;
		align-items: center;
		gap: 4px;
		margin-left: 10px;
		color: #909399;
		font-size: 12px;
	}

	.type-readonly-tip .el-icon {
		color: #409eff;
		font-size: 14px;
	}

	/* 操作栏样式 */
	.operation-btn-group {
		display: flex;
		align-items: center;
		justify-content: center;
		gap: 8px;
	}

	.edit-btn,
	.question-btn,
	.delete-btn,
	.detail-btn {
		padding: 6px 14px;
		font-size: 13px;
		height: 32px;
		min-width: 70px;
		display: flex;
		align-items: center;
		justify-content: center;
		gap: 4px;
		font-weight: 500;
		border-radius: 4px;
		cursor: pointer;
		transition: all 0.2s ease;
		white-space: nowrap;
		box-sizing: border-box;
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

	.question-btn {
		color: #67c23a;
		background-color: #f0f9eb;
		border-color: #c2e7b0;
		transition: all 0.2s ease;
	}

	.question-btn:hover {
		background-color: #67c23a;
		color: #fff;
		border-color: #67c23a;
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
	}

	.detail-btn:hover {
		background-color: #909399;
		color: #fff;
		border-color: #909399;
		transform: translateY(-1px);
		box-shadow: 0 4px 8px rgba(144, 147, 153, 0.2);
	}

	/* 固定列样式 */
	.el-table__fixed-right {
		height: 100% !important;
		box-shadow: -5px 0 10px rgba(0, 0, 0, 0.1);
	}

	/* 试卷详情弹窗样式 */
	.paper-detail-container {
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
		width: 100px;
		font-weight: 500;
		color: #606266;
		font-size: 14px;
	}

	.info-item .value {
		flex: 1;
		color: #303133;
		font-size: 14px;
		word-break: break-all;
		display: flex;
		align-items: center;
		gap: 4px;
	}

	.info-item .value .el-tag {
		font-weight: 500;
		border-radius: 4px;
		padding: 2px 8px;
		font-size: 12px;
	}

	/* 题目管理样式 */
	.question-management {
		padding: 20px;
	}

	.question-search {
		display: flex;
		align-items: center;
		gap: 15px;
		margin-bottom: 20px;
	}

	/* 题目统计信息样式 */
	.question-stats {
		display: flex;
		align-items: center;
		gap: 30px;
		padding: 12px 16px;
		margin-bottom: 20px;
		background: linear-gradient(135deg, #f8f9ff 0%, #f0f2ff 100%);
		border: 1px solid #e1e8ff;
		border-radius: 8px;
	}

	.stat-item {
		display: flex;
		align-items: center;
		gap: 6px;
	}

	.stat-icon {
		color: #409eff;
		font-size: 18px;
	}

	.stat-label {
		font-size: 14px;
		color: #606266;
		font-weight: 500;
	}

	.stat-value {
		font-size: 16px;
		color: #409eff;
		font-weight: 600;
		min-width: 24px;
		text-align: center;
	}

	.stat-value.score-mismatch {
		color: #f56c6c;
	}

	.stat-text {
		font-size: 16px;
		color: #409eff;
		font-weight: 600;
	}

	.stat-text.score-mismatch {
		color: #f56c6c;
	}

	.stat-unit {
		font-size: 13px;
		color: #909399;
	}

	.question-content {
		display: flex;
		flex-direction: column;
		gap: 30px;
	}

	.available-questions,
	.paper-questions {
		border: 1px solid #ebeef5;
		border-radius: 4px;
		padding: 15px;
	}

	.available-questions h3,
	.paper-questions h3 {
		margin-top: 0;
		margin-bottom: 15px;
		color: #333;
	}

	.question-actions {
		display: flex;
		align-items: center;
		gap: 15px;
		margin-top: 15px;
	}

	/* 响应式调整 */
	@media (max-width: 768px) {
		.search-bar {
			flex-direction: column;
			align-items: stretch;
		}

		.filter-section .filter-row {
			flex-direction: column;
			align-items: stretch;
		}

		.filter-section .filter-actions {
			margin-left: 0;
		}

		.add-btn {
			margin-left: 0;
			width: 100%;
		}

		.el-input {
			width: 100% !important;
		}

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