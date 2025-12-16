<template>
	<div class="practice-exam-container">
		<h1 class="page-title">模拟考试</h1>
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
				<el-form :model="simulationForm" label-width="120px" class="exam-form">
					<el-form-item label="试卷名称">
						<el-input v-model="simulationForm.paperName" placeholder="请输入试卷名称" />
					</el-form-item>
					<el-form-item label="考试时长">
						<el-input-number 
							v-model="simulationForm.totalTime" 
							:min="10" 
							:max="180" 
							:step="10" 
							placeholder="分钟"
						/> 分钟
					</el-form-item>
					<el-form-item label="题目数量">
						<el-input-number 
							v-model="simulationForm.questionCount" 
							:min="10" 
							:max="100" 
							:step="5" 
						/>
					</el-form-item>
					<el-form-item label="学科范围">
						<el-select 
							v-model="simulationForm.subjects" 
							multiple 
							placeholder="请选择学科范围"
							style="width: 100%"
						>
							<el-option label="中药学" value="中药学"></el-option>
							<el-option label="方剂学" value="方剂学"></el-option>
							<el-option label="中医基础理论" value="中医基础理论"></el-option>
							<el-option label="诊断学" value="诊断学"></el-option>
						</el-select>
					</el-form-item>
					<el-form-item label="难度分布">
						<div class="difficulty-distribution">
							<div class="difficulty-item">
								<span>简单：</span>
								<el-slider 
									v-model="simulationForm.difficulty.easy" 
									:max="simulationForm.questionCount" 
									:step="1" 
									show-input
								/>
							</div>
							<div class="difficulty-item">
								<span>一般：</span>
								<el-slider 
									v-model="simulationForm.difficulty.medium" 
									:max="simulationForm.questionCount" 
									:step="1" 
									show-input
								/>
							</div>
							<div class="difficulty-item">
								<span>困难：</span>
								<el-slider 
									v-model="simulationForm.difficulty.hard" 
									:max="simulationForm.questionCount" 
									:step="1" 
									show-input
								/>
							</div>
						</div>
					</el-form-item>
				</el-form>
				<div class="form-actions">
					<el-button type="primary" @click="startSimulationExam">开始考试</el-button>
					<el-button @click="resetSimulationForm">重置</el-button>
				</div>
			</div>
			
			<div v-if="selectedMode === 'chapter'" class="chapter-practice">
				<h3>章节练习设置</h3>
				<el-form :model="chapterForm" label-width="120px" class="exam-form">
					<el-form-item label="章节选择">
						<el-cascader
							v-model="chapterForm.selectedChapter"
							:options="chapterOptions"
							:props="{ expandTrigger: 'hover' }"
							placeholder="请选择章节"
							style="width: 100%"
						></el-cascader>
					</el-form-item>
					<el-form-item label="题目类型">
						<el-checkbox-group v-model="chapterForm.questionTypes">
							<el-checkbox :label="1">单选题</el-checkbox>
							<el-checkbox :label="2">多选题</el-checkbox>
							<el-checkbox :label="3">判断题</el-checkbox>
						</el-checkbox-group>
					</el-form-item>
					<el-form-item label="题目数量">
						<el-input-number 
							v-model="chapterForm.questionCount" 
							:min="5" 
							:max="50" 
							:step="5" 
						/>
					</el-form-item>
				</el-form>
				<div class="form-actions">
					<el-button type="primary" @click="startChapterPractice">开始练习</el-button>
					<el-button @click="resetChapterForm">重置</el-button>
				</div>
			</div>
		</el-card>
	</div>
</template>

<script setup>
	import { ref, reactive } from 'vue'
	import axios from 'axios'
	import { ElMessage } from 'element-plus'
	import { Document, Collection } from '@element-plus/icons-vue'
	
	const selectedMode = ref('')
	
	const simulationForm = reactive({
		paperName: '模拟考试',
		totalTime: 60,
		questionCount: 50,
		subjects: [],
		difficulty: {
			easy: 15,
			medium: 25,
			hard: 10
		}
	})
	
	const chapterForm = reactive({
		selectedChapter: [],
		questionTypes: [1, 2, 3],
		questionCount: 20
	})
	
	const chapterOptions = [
		{
			value: 'zhongyaoxue',
			label: '中药学',
			children: [
				{
					value: 'jiebiaoyao',
					label: '解表药'
				},
				{
					value: 'qingreyao',
					label: '清热药'
				},
				{
					value: 'huoxuehuayu',
					label: '活血化瘀药'
				}
			]
		},
		{
			value: 'fangjixue',
			label: '方剂学',
			children: [
				{
					value: 'jiejifa',
					label: '解表剂'
				},
				{
					value: 'qingreji',
					label: '清热剂'
				}
			]
		}
	]
	
	// 选择练习模式
	function selectMode(mode) {
		selectedMode.value = mode
	}
	
	// 重置模拟考试表单
	function resetSimulationForm() {
		simulationForm.paperName = '模拟考试'
		simulationForm.totalTime = 60
		simulationForm.questionCount = 50
		simulationForm.subjects = []
		simulationForm.difficulty.easy = 15
		simulationForm.difficulty.medium = 25
		simulationForm.difficulty.hard = 10
	}
	
	// 重置章节练习表单
	function resetChapterForm() {
		chapterForm.selectedChapter = []
		chapterForm.questionTypes = [1, 2, 3]
		chapterForm.questionCount = 20
	}
	
	// 开始模拟考试
	function startSimulationExam() {
		if (simulationForm.subjects.length === 0) {
			ElMessage.warning('请选择学科范围')
			return
		}
		
		// 验证难度分布总和
		const totalDifficulty = simulationForm.difficulty.easy + 
							  simulationForm.difficulty.medium + 
							  simulationForm.difficulty.hard
		if (totalDifficulty !== simulationForm.questionCount) {
			ElMessage.warning('难度分布总和必须等于题目数量')
			return
		}
		
		ElMessage.success('开始模拟考试功能开发中...')
		// 这里可以实现开始考试的逻辑
	}
	
	// 开始章节练习
	function startChapterPractice() {
		if (chapterForm.selectedChapter.length === 0) {
			ElMessage.warning('请选择章节')
			return
		}
		
		if (chapterForm.questionTypes.length === 0) {
			ElMessage.warning('请选择题目类型')
			return
		}
		
		ElMessage.success('开始章节练习功能开发中...')
		// 这里可以实现开始练习的逻辑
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
  border-radius: 6px;
  overflow: hidden;
}

.exam-mode-selector {
  padding: 20px;
  border-bottom: 1px solid #f0f0f0;
}

.exam-mode-selector h3 {
  margin: 0 0 20px 0;
  color: #333;
}

.mode-options {
  display: flex;
  gap: 30px;
  justify-content: center;
}

.mode-card {
  width: 250px;
  cursor: pointer;
  transition: all 0.3s;
  border: 2px solid #e5e7eb;
}

.mode-card:hover {
  border-color: #409eff;
  transform: translateY(-5px);
}

.mode-card.active {
  border-color: #409eff;
  box-shadow: 0 4px 12px rgba(64, 158, 255, 0.3);
}

.mode-content {
  text-align: center;
  padding: 20px;
}

.mode-icon {
  font-size: 48px;
  color: #409eff;
  margin-bottom: 15px;
}

.mode-card h4 {
  margin: 0 0 10px 0;
  color: #333;
}

.mode-card p {
  margin: 0;
  color: #666;
  font-size: 14px;
  line-height: 1.5;
}

.simulation-exam, .chapter-practice {
  padding: 20px;
}

.simulation-exam h3, .chapter-practice h3 {
  margin: 0 0 20px 0;
  color: #333;
}

.exam-form {
  max-width: 600px;
}

.difficulty-distribution {
  padding: 10px 0;
}

.difficulty-item {
  margin-bottom: 15px;
}

.difficulty-item span {
  display: inline-block;
  width: 60px;
  color: #666;
}

.form-actions {
  margin-top: 30px;
  text-align: center;
}

.form-actions .el-button {
  margin: 0 10px;
  padding: 12px 30px;
}
</style>