<template>
	<div class="question-management-container">
		<h1 class="page-title">题目管理</h1>
		<el-card class="main-card">
			<div class="search-bar">
				<el-input 
					v-model="searchKeyword" 
					placeholder="请输入学科名称"
					style="width: 300px;" 
					@keyup.enter="searchQuestion"
					clearable
				>
					<template #prefix>
						<el-icon class="search-icon"><Search /></el-icon>
					</template>
				</el-input>
				<el-button type="success" @click="searchQuestion" class="search-btn">
					<el-icon><Search /></el-icon> 搜索
				</el-button>
				<el-button @click="resetSearch" class="reset-btn">重置</el-button>
				<el-button type="primary" @click="addQuestion" class="add-btn">
					<el-icon><Plus /></el-icon> 增加题目
				</el-button>
			</div>
			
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
						:rules="[{ required: true, message: '请输入学科名称', trigger: 'blur' }]"
					>
						<el-input v-model="form.subject" />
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
							placeholder="单选题填A/B/C/D，多选题填A,B,C（逗号分隔），判断题填对/错"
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
			
			<el-table 
				:data="questionList" 
				border 
				:cell-style="{ padding: '12px' }" 
				style="width: 100%"
				:header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
				empty-text="暂无题目数据"
				:row-class-name="tableRowClassName"
				v-loading="loading"
			>
				<el-table-column label="ID" prop="id" align="center" width="80" />
				<el-table-column label="题目内容" prop="content" align="center" show-overflow-tooltip width="200" />
				<el-table-column label="答案" prop="questionInfo.answer" align="center" width="60" show-overflow-tooltip />
				<el-table-column label="解析" prop="questionInfo.analysis" align="center" show-overflow-tooltip width="180" />
				<el-table-column label="创建人ID" prop="creatorId" align="center" width="80" />
				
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
				<el-table-column label="操作" align="center" width="180">
					<template #default="scope">
						<div class="operation-btn-group">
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
	import { Edit, Delete, Search, Plus } from '@element-plus/icons-vue'
	import { ElMessage, ElMessageBox } from 'element-plus'
	
	onMounted(() => {
		getData()
	})
	
	const questionList = ref([])
	const total = ref(0)
	const pageSize = ref(10)
	const currentPage = ref(1)
	const loading = ref(false)
	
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
		}).catch(err => {
			ElMessage.error('获取题目列表失败')
			console.error("获取题目列表失败:", err)
		}).finally(() => {
			loading.value = false
		})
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
	
	function searchQuestion() {
		if (!searchKeyword.value.trim()) {
			getData()
			return
		}
		
		loading.value = true
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/searchQuestion',
			params: { keyword: searchKeyword.value }
		}).then(res => {
			questionList.value = res.data.data || []
			total.value = questionList.value.length
		}).catch(err => {
			ElMessage.error('搜索题目失败')
			console.error("搜索题目失败:", err)
		}).finally(() => {
			loading.value = false
		})
	}
	
	function resetSearch() {
		searchKeyword.value = ''
		getData()
	}
	
	// 表格行样式
	function tableRowClassName({ row, rowIndex }) {
		return rowIndex % 2 === 0 ? 'even-row' : 'odd-row'
	}
</script>

<style scoped>
.question-management-container {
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

.edit-btn, .delete-btn {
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
}
</style>