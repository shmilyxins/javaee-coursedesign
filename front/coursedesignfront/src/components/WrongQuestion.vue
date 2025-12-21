<template>
	<div class="wrong-question-container">
		<h1 class="page-title">我的错题本</h1>
		<el-card class="main-card">
			<div class="filter-bar">
				<el-select v-model="selectedSubject" placeholder="选择学科" clearable @change="filterQuestions">
					<el-option
						v-for="subject in subjects"
						:key="subject"
						:label="subject"
						:value="subject">
					</el-option>
				</el-select>
				<el-select v-model="selectedDifficulty" placeholder="选择难度" clearable @change="filterQuestions">
					<el-option label="简单" :value="1"></el-option>
					<el-option label="较易" :value="2"></el-option>
					<el-option label="一般" :value="3"></el-option>
					<el-option label="较难" :value="4"></el-option>
					<el-option label="困难" :value="5"></el-option>
				</el-select>
				<el-button @click="resetFilter" class="reset-btn">重置筛选</el-button>
			</div>
			
			<el-table 
				:data="filteredQuestions" 
				border 
				style="width: 100%"
				:header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
				empty-text="暂无错题记录"
			>
				<el-table-column label="题目内容" prop="question.content" align="center" show-overflow-tooltip />
				<el-table-column label="学科" prop="question.subject" align="center" width="120" />
				<el-table-column label="难度" align="center" width="120">
					<template #default="scope">
						<el-rate v-model="scope.row.question.difficulty" disabled :max="5" />
					</template>
				</el-table-column>
				<el-table-column label="我的答案" prop="userAnswer" align="center" width="120" />
				<el-table-column label="正确答案" prop="question.questionInfo.answer" align="center" width="120" />
				<el-table-column label="添加时间" align="center" width="180">
					<template #default="scope">
						{{new Date(scope.row.createTime).toLocaleString('zh-CN')}}
					</template>
				</el-table-column>
				<el-table-column label="操作" align="center" width="180">
					<template #default="scope">
						<div class="operation-btn-group">
							<el-button 
								size="small" 
								@click="removeFromWrongBook(scope.row)"
								class="remove-btn"
							>
								移除
							</el-button>
							<el-button 
								size="small" 
								type="primary"
								@click="viewQuestionDetail(scope.row)"
								class="detail-btn"
							>
								详情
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
		
		<!-- 题目详情对话框 -->
		<el-dialog 
			v-model="dialogVisible" 
			title="题目详情" 
			width="600px"
			:before-close="handleClose"
		>
			<div v-if="currentQuestion" class="question-detail">
				<h3>题目内容</h3>
				<p>{{ currentQuestion.question.content }}</p>
				
				<h3>选项</h3>
				<div class="options">
					<p v-if="currentQuestion.question.questionInfo.optionA">A. {{ currentQuestion.question.questionInfo.optionA }}</p>
					<p v-if="currentQuestion.question.questionInfo.optionB">B. {{ currentQuestion.question.questionInfo.optionB }}</p>
					<p v-if="currentQuestion.question.questionInfo.optionC">C. {{ currentQuestion.question.questionInfo.optionC }}</p>
					<p v-if="currentQuestion.question.questionInfo.optionD">D. {{ currentQuestion.question.questionInfo.optionD }}</p>
					<p v-if="currentQuestion.question.questionInfo.optionE">E. {{ currentQuestion.question.questionInfo.optionE }}</p>
					<p v-if="currentQuestion.question.questionInfo.optionF">F. {{ currentQuestion.question.questionInfo.optionF }}</p>
				</div>
				
				<h3>答案解析</h3>
				<p>{{ currentQuestion.question.questionInfo.analysis }}</p>
				
				<h3>我的答案</h3>
				<p>{{ currentQuestion.userAnswer }}</p>
				
				<h3>正确答案</h3>
				<p>{{ currentQuestion.question.questionInfo.answer }}</p>
			</div>
			
			<template #footer>
				<div class="dialog-footer">
					<el-button @click="dialogVisible = false">关闭</el-button>
				</div>
			</template>
		</el-dialog>
	</div>
</template>

<script setup>
	import { ref, onMounted } from 'vue'
	import request from '../api/request.js'
	import { ElMessage, ElMessageBox } from 'element-plus'
	
	onMounted(() => {
		getWrongQuestions()
	})
	
	const wrongQuestions = ref([])
	const filteredQuestions = ref([])
	const subjects = ref([])
	const selectedSubject = ref('')
	const selectedDifficulty = ref('')
	const total = ref(0)
	const pageSize = ref(10)
	const currentPage = ref(1)
	
	// 获取错题列表
	function getWrongQuestions() {
		const userId = localStorage.getItem('userId') || 1 // 默认用户ID为1
		request({
			method: 'get',
			url: 'http://127.0.0.1:8087/userQuestionRecord/findUserQuestionRecordsByUserIdAndType',
			params: {
				userId: userId,
				recordType: 1 // 错题类型
			}
		}).then(res => {
			wrongQuestions.value = res.data.data || []
			filteredQuestions.value = [...wrongQuestions.value]
			total.value = filteredQuestions.value.length
			
			// 提取学科列表
			const subjectSet = new Set()
			wrongQuestions.value.forEach(item => {
				if (item.question && item.question.subject) {
					subjectSet.add(item.question.subject)
				}
			})
			subjects.value = Array.from(subjectSet)
		}).catch(err => {
			ElMessage.error('获取错题列表失败')
			console.error(err)
		})
	}
	
	// 筛选题目
	function filterQuestions() {
		filteredQuestions.value = wrongQuestions.value.filter(item => {
			const matchSubject = selectedSubject.value ? item.question.subject === selectedSubject.value : true
			const matchDifficulty = selectedDifficulty.value ? item.question.difficulty === selectedDifficulty.value : true
			return matchSubject && matchDifficulty
		})
		total.value = filteredQuestions.value.length
	}
	
	// 重置筛选
	function resetFilter() {
		selectedSubject.value = ''
		selectedDifficulty.value = ''
		filteredQuestions.value = [...wrongQuestions.value]
		total.value = filteredQuestions.value.length
	}
	
	// 分页相关方法
	function handleCurrentChange(page){
		currentPage.value = page
	}
	
	function handleSizeChange(size) {
		pageSize.value = size
		currentPage.value = 1
	}
	
	// 移除错题
	function removeFromWrongBook(row) {
		ElMessageBox.confirm('确定要将该题目从错题本中移除吗？', '提示', {
			confirmButtonText: '确定',
			cancelButtonText: '取消',
			type: 'warning',
		}).then(() => {
			request({
				method: 'get',
				url: 'http://127.0.0.1:8087/userQuestionRecord/deleteUserQuestionRecordById',
				params: { id: row.id }
			}).then(res => {
				ElMessage.success('移除成功')
				getWrongQuestions()
			}).catch(err => {
				ElMessage.error('移除失败')
				console.error(err)
			})
		}).catch(() => {})
	}
	
	// 查看题目详情
	const dialogVisible = ref(false)
	const currentQuestion = ref(null)
	
	function viewQuestionDetail(row) {
		currentQuestion.value = row
		dialogVisible.value = true
	}
	
	function handleClose(){
		dialogVisible.value = false
		currentQuestion.value = null
	}
</script>

<style scoped>
.wrong-question-container {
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

.operation-btn-group {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
}

.remove-btn, .detail-btn {
  padding: 6px 14px;
  font-size: 13px;
  height: 32px;
}

.remove-btn {
  color: #f56c6c;
  background-color: #fef0f0;
  border-color: #fde2e2;
}

.remove-btn:hover {
  background-color: #f56c6c;
  color: #fff;
  border-color: #f56c6c;
}

.detail-btn {
  color: #409eff;
  background-color: #ecf5ff;
  border-color: #d9ecff;
}

.detail-btn:hover {
  background-color: #409eff;
  color: #fff;
  border-color: #409eff;
}

.pagination {
  margin-top: 20px;
  text-align: center;
  padding: 10px 0;
}

.question-detail h3 {
  margin: 15px 0 5px 0;
  color: #333;
}

.question-detail p {
  margin: 5px 0;
  line-height: 1.6;
}

.options p {
  margin: 3px 0;
}
</style>