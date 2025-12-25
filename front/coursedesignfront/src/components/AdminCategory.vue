<template>
  <div class="user-management-container">
    <h1 class="page-title">分类管理</h1>
    <el-card class="main-card">
      <!-- 筛选搜索区域 -->
      <div class="filter-section">
        <div class="filter-row">
          <div class="filter-item">
            <label class="filter-label">分类名称：</label>
            <el-input
              v-model="searchKeyword"
              placeholder="请输入分类名称"
              style="width: 180px;"
              clearable
              @keyup.enter="searchCategory"
            >
            </el-input>
          </div>
          <div class="filter-item">
            <label class="filter-label">分类描述：</label>
            <el-input
              v-model="searchDescription"
              placeholder="请输入描述关键词"
              style="width: 180px;"
              clearable
              @keyup.enter="searchCategory"
            >
            </el-input>
          </div>
          <div class="filter-item">
            <label class="filter-label">状态：</label>
            <el-select v-model="searchStatus" placeholder="请选择" clearable style="width: 100px;">
              <el-option label="启用" :value="1"></el-option>
              <el-option label="禁用" :value="0"></el-option>
            </el-select>
          </div>
          <div class="filter-actions">
            <el-button type="success" @click="searchCategory" class="search-btn">
              <el-icon><Search /></el-icon> 搜索
            </el-button>
            <el-button @click="resetSearch" class="reset-btn">
              <el-icon><RefreshLeft /></el-icon> 重置
            </el-button>
            <el-button type="primary" @click="showAddDialog" class="add-btn">
              <el-icon><Plus /></el-icon> 新增分类
            </el-button>
          </div>
        </div>
      </div>
      
      <!-- 批量操作按钮组 -->
      <div class="batch-operations" v-if="selectedCategories.length > 0">
        <div class="batch-info">
          <el-icon><Select /></el-icon>
          <span class="selected-count">已选择 {{ selectedCategories.length }} 个分类</span>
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

      <!-- 分类表格 -->
      <el-table
        :data="categoryList"
        border
        :cell-style="{ padding: '12px' }"
        style="width: 100%"
        :header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
        empty-text="暂无数据"
        v-loading="loading"
        @selection-change="handleSelectionChange"
        ref="categoryTable"
      >
        <el-table-column type="selection" width="55" align="center"></el-table-column>
        <el-table-column prop="id" label="ID" width="80" align="center"></el-table-column>
        <el-table-column prop="name" label="分类名称" width="150" align="center" show-overflow-tooltip></el-table-column>
        <el-table-column prop="description" label="分类描述" width="200" align="center" show-overflow-tooltip></el-table-column>
        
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
        <el-table-column label="更新时间" width="180" align="center">
          <template #default="scope">
            {{ new Date(scope.row.updateTime).toLocaleString('zh-CN') }}
          </template>
        </el-table-column>
		<el-table-column label="创建者" width="100" align="center">
		  <template #default="scope">
		    {{ getCreatorName(scope.row.creatorId) }}
		  </template>
		</el-table-column>
        <!-- 新增题目管理列 -->
        <el-table-column label="题目管理" align="center" width="120">
          <template #default="scope">
            <el-button 
              size="small" 
              type="primary" 
              @click="manageQuestions(scope.row)"
              class="question-manage-btn"
            >
              管理题目
            </el-button>
          </template>
        </el-table-column>
        <el-table-column label="操作" align="center" width="320" fixed="right">
          <template #default="scope">
            <div class="operation-btn-group">
              <el-button
                size="small"
                @click="showDetailDialog(scope.row)"
                class="detail-btn"
              >
                <el-icon><InfoFilled /></el-icon> 详情
              </el-button>
              <el-button
                size="small"
                @click="showEditDialog(scope.row)"
                class="edit-btn"
              >
                <el-icon><Edit /></el-icon> 编辑
              </el-button>
              <el-button
                size="small"
                type="danger"
                @click="deleteCategory(scope.row.id)"
                class="delete-btn"
              >
                <el-icon><Delete /></el-icon> 删除
              </el-button>
            </div>
          </template>
        </el-table-column>
      </el-table>
      
      <!-- 分页 -->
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
    
    <!-- 添加/编辑分类对话框 -->
    <el-dialog 
      :title="dialogTitle" 
      v-model="dialogVisible" 
      width="500px"
      :before-close="handleClose"
      :destroy-on-close="true"
    >
      <el-form 
        :model="form" 
        :rules="categoryRules" 
        ref="categoryFormRef" 
        label-width="100px"
        style="max-width: 600px"
        class="user-form"
      >
        <el-form-item label="ID" v-if="!isAdd">
          <el-input v-model="form.id" readonly />
        </el-form-item>
        <el-form-item label="分类名称" prop="name">
          <el-input v-model="form.name" placeholder="请输入分类名称"></el-input>
        </el-form-item>
        <el-form-item label="分类描述" prop="description">
          <el-input v-model="form.description" type="textarea" :rows="3" placeholder="请输入分类描述"></el-input>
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
          <el-button type="primary" @click="saveCategory">确认</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 详情对话框 -->
    <el-dialog
      title="分类详情"
      v-model="detailDialogVisible"
      width="600px"
      :destroy-on-close="true"
    >
      <div class="detail-container" v-if="currentDetail.id">
        <div class="detail-section">
          <h3 class="detail-section-title">基本信息</h3>
          <el-descriptions :column="1" border>
            <el-descriptions-item label="分类ID">
              <span class="detail-value">{{ currentDetail.id }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="分类名称">
              <span class="detail-value">{{ currentDetail.name }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="分类描述">
              <span class="detail-value">{{ currentDetail.description || '无描述' }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="状态">
              <el-tag :type="currentDetail.status === 1 ? 'success' : 'danger'">
                {{ currentDetail.status === 1 ? '启用' : '禁用' }}
              </el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="创建者">
              <span class="detail-value">{{ getCreatorName(currentDetail.creatorId) }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="创建时间">
              <span class="detail-value">{{ new Date(currentDetail.createTime).toLocaleString('zh-CN') }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="更新时间">
              <span class="detail-value">{{ new Date(currentDetail.updateTime).toLocaleString('zh-CN') }}</span>
            </el-descriptions-item>
          </el-descriptions>
        </div>

        <!-- 题目统计信息 -->
        <div class="detail-section">
          <h3 class="detail-section-title">题目统计</h3>
          <el-row :gutter="20">
            <el-col :span="8">
              <div class="stat-card">
                <div class="stat-label">题目总数</div>
                <div class="stat-value">{{ categoryStats.totalQuestions || 0 }}</div>
              </div>
            </el-col>
            <el-col :span="8">
              <div class="stat-card">
                <div class="stat-label">单选题</div>
                <div class="stat-value stat-single">{{ categoryStats.singleChoice || 0 }}</div>
              </div>
            </el-col>
            <el-col :span="8">
              <div class="stat-card">
                <div class="stat-label">多选题</div>
                <div class="stat-value stat-multiple">{{ categoryStats.multipleChoice || 0 }}</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20" style="margin-top: 15px;">
            <el-col :span="8">
              <div class="stat-card">
                <div class="stat-label">判断题</div>
                <div class="stat-value stat-judge">{{ categoryStats.judgeChoice || 0 }}</div>
              </div>
            </el-col>
            <el-col :span="8">
              <div class="stat-card">
                <div class="stat-label">简单题</div>
                <div class="stat-value stat-easy">{{ categoryStats.easyQuestions || 0 }}</div>
              </div>
            </el-col>
            <el-col :span="8">
              <div class="stat-card">
                <div class="stat-label">一般题</div>
                <div class="stat-value stat-medium">{{ categoryStats.mediumQuestions || 0 }}</div>
              </div>
            </el-col>
          </el-row>
          <el-row :gutter="20" style="margin-top: 15px;">
            <el-col :span="8">
              <div class="stat-card">
                <div class="stat-label">困难题</div>
                <div class="stat-value stat-hard">{{ categoryStats.hardQuestions || 0 }}</div>
              </div>
            </el-col>
          </el-row>
        </div>
      </div>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="detailDialogVisible = false">关闭</el-button>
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
          已选择 <span class="highlight">{{ selectedCategories.length }}</span> 个分类，请选择要设置的状态：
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

    <!-- 题目管理对话框 -->
    <el-dialog 
      title="题目管理" 
      v-model="questionDialogVisible" 
      width="80%"
      :before-close="handleQuestionDialogClose"
      :destroy-on-close="true"
    >
      <div class="question-management-section">
        <div class="question-header">
          <h3>分类 "{{ currentCategory.name }}" 下的题目</h3>
          <el-button type="primary" @click="addQuestionToCategory" class="add-question-btn">
            <el-icon><Plus /></el-icon> 添加题目
          </el-button>
        </div>
        
        <!-- 题目筛选搜索 -->
        <div class="question-filter-section">
          <div class="filter-row">
            <div class="filter-item">
              <label class="filter-label">关键词：</label>
              <el-input
                v-model="questionSearchKeyword"
                placeholder="请输入题目内容"
                style="width: 180px;"
                clearable
                @keyup.enter="searchQuestionsInCategory"
              >
              </el-input>
            </div>
            <div class="filter-item">
              <label class="filter-label">题目类型：</label>
              <el-select v-model="questionSearchType" placeholder="请选择" clearable style="width: 100px;">
                <el-option label="单选题" :value="1"></el-option>
                <el-option label="多选题" :value="2"></el-option>
                <el-option label="判断题" :value="3"></el-option>
              </el-select>
            </div>
            <div class="filter-item">
              <label class="filter-label">难度：</label>
              <el-select v-model="questionSearchDifficulty" placeholder="请选择" clearable style="width: 100px;">
                <el-option label="1级" :value="1"></el-option>
                <el-option label="2级" :value="2"></el-option>
                <el-option label="3级" :value="3"></el-option>
                <el-option label="4级" :value="4"></el-option>
                <el-option label="5级" :value="5"></el-option>
              </el-select>
            </div>
            <div class="filter-item">
              <label class="filter-label">状态：</label>
              <el-select v-model="questionSearchStatus" placeholder="请选择" clearable style="width: 90px;">
                <el-option label="启用" :value="1"></el-option>
                <el-option label="禁用" :value="0"></el-option>
              </el-select>
            </div>
            <div class="filter-actions">
              <el-button type="success" @click="searchQuestionsInCategory" class="search-btn">
                <el-icon><Search /></el-icon> 搜索
              </el-button>
              <el-button @click="resetQuestionSearch" class="reset-btn">
                <el-icon><RefreshLeft /></el-icon> 重置
              </el-button>
            </div>
          </div>
        </div>

        <!-- 批量操作按钮组 -->
        <div class="batch-operations" v-if="selectedQuestionsInDialog.length > 0">
          <div class="batch-info">
            <el-icon><Select /></el-icon>
            <span class="selected-count">已选择 {{ selectedQuestionsInDialog.length }} 道题目</span>
          </div>
          <div class="batch-buttons">
            <el-button type="danger" @click="batchDeleteQuestionsInDialog" size="small" class="batch-btn">
              <el-icon><Delete /></el-icon> 批量删除
            </el-button>
            <el-button @click="clearQuestionSelection" size="small" class="batch-btn">
              <el-icon><CloseBold /></el-icon> 清空选择
            </el-button>
          </div>
        </div>

        <!-- 题目表格 -->
        <el-table
          :data="questionList"
          border
          :cell-style="{ padding: '12px' }"
          style="width: 100%"
          :header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
          empty-text="暂无题目数据"
          v-loading="questionLoading"
          height="400"
          @selection-change="handleQuestionSelectionChange"
          ref="questionTableInDialog"
        >
          <el-table-column type="selection" width="55" align="center" />
          <el-table-column label="ID" prop="id" align="center" width="80" />
          <el-table-column label="题目内容" prop="content" align="center" show-overflow-tooltip width="200" />
          <el-table-column label="答案" prop="questionInfo.answer" align="center" width="80" show-overflow-tooltip />
          <el-table-column label="解析" prop="questionInfo.analysis" align="center" show-overflow-tooltip width="180" />
          <el-table-column label="更新时间" align="center" width="180">
            <template #default="scope">
              {{new Date(scope.row.updateTime).toLocaleString('zh-CN')}}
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
          <el-table-column label="创建者" align="center" width="100">
            <template #default="scope">
              {{ getCreatorName(scope.row.creatorId) }}
            </template>
          </el-table-column>
          <el-table-column label="操作" align="center" width="280" fixed="right">
            <template #default="scope">
              <div class="operation-btn-group">
                <el-button
                  size="small"
                  @click="showQuestionDetail(scope.row)"
                  class="detail-btn"
                >
                  <el-icon><InfoFilled /></el-icon> 详情
                </el-button>
                <el-button
                  size="small"
                  @click="editQuestion(scope.row)"
                  class="edit-btn"
                >
                  <el-icon><Edit /></el-icon> 编辑
                </el-button>
                <el-button
                  size="small"
                  type="danger"
                  @click="deleteQuestionFromCategory(scope.row.id)"
                  class="delete-btn"
                >
                  <el-icon><Delete /></el-icon> 删除
                </el-button>
              </div>
            </template>
          </el-table-column>
        </el-table>
        
        <!-- 题目分页 -->
        <el-pagination
          background
          layout="prev, pager, next, sizes, total"
          :total="questionTotal"
          :page-size="questionPageSize"
          :current-page="questionCurrentPage"
          @size-change="handleQuestionSizeChange"
          @current-change="handleQuestionCurrentChange"
          class="pagination"
        />
      </div>
    </el-dialog>
    
    <!-- 添加/编辑题目对话框 -->
    <el-dialog 
      :title="questionDialogTitle" 
      v-model="questionDialogFormVisible" 
      width="600px"
      :before-close="handleQuestionFormClose"
      :destroy-on-close="true"
    >
      <el-form 
        :model="questionForm" 
        label-width="100px" 
        style="max-width: 600px" 
        class="question-form"
        :rules="questionRules"
        ref="questionFormRef"
      >
        <el-form-item label="ID" v-if="!isAddQuestion">
          <el-input v-model="questionForm.id" readonly />
        </el-form-item>
        <el-form-item label="题目内容" prop="content">
          <el-input v-model="questionForm.content" type="textarea" :rows="3" />
        </el-form-item>
        <el-form-item label="题目描述">
          <el-input v-model="questionForm.description" type="textarea" :rows="2" />
        </el-form-item>
        <el-form-item label="题目类型" prop="type">
          <el-select v-model="questionForm.type" placeholder="请选择题目类型">
            <el-option label="单选题" :value="1"></el-option>
            <el-option label="多选题" :value="2"></el-option>
            <el-option label="判断题" :value="3"></el-option>
          </el-select>
        </el-form-item>
        <el-form-item label="学科" prop="subject">
          <el-input v-model="questionForm.subject" :readonly="!isAddQuestion" />
        </el-form-item>
        <el-form-item label="难度">
          <el-rate v-model="questionForm.difficulty" :max="5" />
        </el-form-item>
        
        <!-- 选项区域，根据题目类型动态调整显示 -->
        <template v-if="questionForm.type === 1 || questionForm.type === 2">
          <el-form-item label="选项A">
            <el-input v-model="questionForm.optionA" />
          </el-form-item>
          <el-form-item label="选项B">
            <el-input v-model="questionForm.optionB" />
          </el-form-item>
          <el-form-item label="选项C">
            <el-input v-model="questionForm.optionC" />
          </el-form-item>
          <el-form-item label="选项D">
            <el-input v-model="questionForm.optionD" />
          </el-form-item>
          <el-form-item label="选项E" v-if="questionForm.type === 2">
            <el-input v-model="questionForm.optionE" />
          </el-form-item>
          <el-form-item label="选项F" v-if="questionForm.type === 2">
            <el-input v-model="questionForm.optionF" />
          </el-form-item>
        </template>
        
        <el-form-item label="正确答案" prop="answer">
          <el-input 
            v-model="questionForm.answer" 
            placeholder="单选题填A/B/C/D，多选题填A,B,C（逗号分隔），判断题填对/错"
          />
        </el-form-item>
        <el-form-item label="答案解析">
          <el-input v-model="questionForm.analysis" type="textarea" :rows="2" />
        </el-form-item>
      </el-form>
      
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="questionDialogFormVisible = false">取消</el-button>
          <el-button type="primary" @click="saveQuestion">确认</el-button>
        </div>
      </template>
    </el-dialog>

    <!-- 题目详情对话框 -->
    <el-dialog
      title="题目详情"
      v-model="questionDetailDialogVisible"
      width="700px"
      :destroy-on-close="true"
    >
      <div class="question-detail-container" v-if="currentQuestionDetail.id">
        <div class="detail-section">
          <h3 class="detail-section-title">基本信息</h3>
          <el-descriptions :column="2" border>
            <el-descriptions-item label="题目ID" :span="1">
              <span class="detail-value">{{ currentQuestionDetail.id }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="题目类型" :span="1">
              <el-tag v-if="currentQuestionDetail.type === 1" type="primary">单选题</el-tag>
              <el-tag v-else-if="currentQuestionDetail.type === 2" type="success">多选题</el-tag>
              <el-tag v-else-if="currentQuestionDetail.type === 3" type="warning">判断题</el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="学科" :span="1">
              <span class="detail-value">{{ currentQuestionDetail.subject }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="难度" :span="1">
              <el-rate v-model="currentQuestionDetail.difficulty" disabled :max="5" />
            </el-descriptions-item>
            <el-descriptions-item label="题目内容" :span="2">
              <span class="detail-value content-text">{{ currentQuestionDetail.content }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="题目描述" :span="2">
              <span class="detail-value">{{ currentQuestionDetail.description || '无描述' }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="创建者" :span="1">
              <span class="detail-value">{{ getCreatorName(currentQuestionDetail.creatorId) }}</span>
            </el-descriptions-item>
            <el-descriptions-item label="创建时间" :span="1">
              <span class="detail-value">{{ new Date(currentQuestionDetail.createTime).toLocaleString('zh-CN') }}</span>
            </el-descriptions-item>
          </el-descriptions>
        </div>

        <!-- 选项和答案区域 -->
        <div class="detail-section">
          <h3 class="detail-section-title">答案信息</h3>
          <div v-if="currentQuestionDetail.type === 1 || currentQuestionDetail.type === 2" class="options-container">
            <div class="option-item" v-if="currentQuestionDetail.questionInfo?.optionA">
              <span class="option-label">A.</span>
              <span class="option-text">{{ currentQuestionDetail.questionInfo.optionA }}</span>
            </div>
            <div class="option-item" v-if="currentQuestionDetail.questionInfo?.optionB">
              <span class="option-label">B.</span>
              <span class="option-text">{{ currentQuestionDetail.questionInfo.optionB }}</span>
            </div>
            <div class="option-item" v-if="currentQuestionDetail.questionInfo?.optionC">
              <span class="option-label">C.</span>
              <span class="option-text">{{ currentQuestionDetail.questionInfo.optionC }}</span>
            </div>
            <div class="option-item" v-if="currentQuestionDetail.questionInfo?.optionD">
              <span class="option-label">D.</span>
              <span class="option-text">{{ currentQuestionDetail.questionInfo.optionD }}</span>
            </div>
            <div class="option-item" v-if="currentQuestionDetail.type === 2 && currentQuestionDetail.questionInfo?.optionE">
              <span class="option-label">E.</span>
              <span class="option-text">{{ currentQuestionDetail.questionInfo.optionE }}</span>
            </div>
            <div class="option-item" v-if="currentQuestionDetail.type === 2 && currentQuestionDetail.questionInfo?.optionF">
              <span class="option-label">F.</span>
              <span class="option-text">{{ currentQuestionDetail.questionInfo.optionF }}</span>
            </div>
          </div>

          <el-descriptions :column="1" border class="answer-section">
            <el-descriptions-item label="正确答案">
              <el-tag type="success" class="answer-tag">{{ currentQuestionDetail.questionInfo?.answer || '未设置' }}</el-tag>
            </el-descriptions-item>
            <el-descriptions-item label="答案解析">
              <span class="detail-value analysis-text">{{ currentQuestionDetail.questionInfo?.analysis || '无解析' }}</span>
            </el-descriptions-item>
          </el-descriptions>
        </div>
      </div>
      <template #footer>
        <div class="dialog-footer">
          <el-button type="primary" @click="questionDetailDialogVisible = false">关闭</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, onMounted, reactive } from 'vue'
import request from '../api/request.js'
import { ElMessage, ElMessageBox } from 'element-plus'
import { Edit, Delete, Search, Plus, InfoFilled, RefreshLeft, Select, Setting, CloseBold, Warning } from '@element-plus/icons-vue'

// 数据相关
const categoryList = ref([])
const loading = ref(false)
const total = ref(0)
const pageSize = ref(10)
const currentPage = ref(1)

// 批量选择相关
const selectedCategories = ref([])
const categoryTable = ref(null)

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
const searchDescription = ref('')
const searchStatus = ref(null)

// 对话框相关
const dialogVisible = ref(false)
const dialogTitle = ref('')
const isAdd = ref(false)

// 详情对话框相关
const detailDialogVisible = ref(false)
const currentDetail = ref({})
const categoryStats = ref({
  totalQuestions: 0,
  singleChoice: 0,
  multipleChoice: 0,
  judgeChoice: 0,
  easyQuestions: 0,
  mediumQuestions: 0,
  hardQuestions: 0
})

// 分类表单
const form = reactive({
  id: '',
  name: '',
  description: '',
  status: 1
})

// 表单验证规则
const categoryRules = {
  name: [
    { required: true, message: '请输入分类名称', trigger: 'blur' },
    { min: 1, max: 50, message: '长度在 1 到 50 个字符', trigger: 'blur' }
  ],
  description: [
    { required: false, message: '请输入分类描述', trigger: 'blur' }
  ],
  status: [
    { required: true, message: '请选择状态', trigger: 'blur' }
  ]
}

// 表单引用
const categoryFormRef = ref()

// 获取分类列表数据（与题库管理方式一致）
function getData() {
  loading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/category/categoryListByPage',
    params: {
      pageSize: pageSize.value,
      pageNum: currentPage.value
    }
  }).then(res => {
    console.log('获取分类列表响应:', res)
    if (res.data && res.data.code === 0) {
      // 检查返回的数据结构
      if (res.data.data && res.data.data.list) {
        categoryList.value = res.data.data.list
        total.value = res.data.data.total || 0
      } else if (Array.isArray(res.data.data)) {
        // 如果直接返回数组
        categoryList.value = res.data.data
        total.value = res.data.data.length
      } else {
        // 如果返回的是单个对象或其他结构
        categoryList.value = []
        total.value = 0
        console.warn('返回的数据结构不符合预期:', res.data.data)
      }
      // 获取创建者名称
      loadUserNames()
    } else {
      ElMessage.error(res.data?.msg || '获取分类列表失败')
      console.error("获取分类列表失败:", res.data)
    }
  }).catch(err => {
    ElMessage.error('获取分类列表失败: ' + err.message)
    console.error("获取分类列表失败:", err)
  }).finally(() => {
    loading.value = false
  })
}

// 批量获取用户名称
function loadUserNames() {
  // 收集所有唯一的创建者ID
  const creatorIds = [...new Set(categoryList.value.map(c => c.creatorId).filter(id => id))]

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

// 获取分类及其题目信息
function getCategoriesWithQuestions() {
  loading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/category/getAllCategoriesWithQuestions'
  }).then(res => {
    // 这里可以处理返回的数据，如果需要在前端显示分类和题目的关联信息
    console.log('分类及其题目信息:', res.data.data)
  }).catch(err => {
    ElMessage.error('获取分类及题目列表失败')
    console.error("获取分类及题目列表失败:", err)
  }).finally(() => {
    loading.value = false
  })
}

// 搜索分类
function searchCategory() {
  // 检查是否有筛选条件
  const hasFilter = searchKeyword.value.trim() ||
                    searchDescription.value.trim() ||
                    searchStatus.value !== null

  if (!hasFilter) {
    getData()
    return
  }

  loading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/category/searchCategory',
    params: { keyword: searchKeyword.value || '' }
  }).then(res => {
    if (res.data && res.data.code === 0) {
      let filteredList = res.data.data || []

      // 前端筛选：按描述筛选
      if (searchDescription.value.trim()) {
        filteredList = filteredList.filter(item =>
          item.description && item.description.includes(searchDescription.value.trim())
        )
      }

      // 前端筛选：按状态筛选
      if (searchStatus.value !== null) {
        filteredList = filteredList.filter(item => item.status === searchStatus.value)
      }

      categoryList.value = filteredList
      total.value = filteredList.length
      // 获取创建者名称
      loadUserNames()
    } else {
      ElMessage.error(res.data?.msg || '搜索分类失败')
      console.error("搜索分类失败:", res.data)
    }
  }).catch(err => {
    ElMessage.error('搜索分类失败: ' + err.message)
    console.error("搜索分类失败:", err)
  }).finally(() => {
    loading.value = false
  })
}

// 重置搜索
function resetSearch() {
  searchKeyword.value = ''
  searchDescription.value = ''
  searchStatus.value = null
  getData()
}

// 分页相关方法
function handleCurrentChange(page) {
  currentPage.value = page
  getData()
}

function handleSizeChange(size) {
  pageSize.value = size
  currentPage.value = 1
  getData()
}

// 显示添加对话框
function showAddDialog() {
  isAdd.value = true
  dialogTitle.value = '新增分类'
  dialogVisible.value = true
  resetForm()
}

// 显示编辑对话框
function showEditDialog(row) {
  isAdd.value = false
  dialogTitle.value = '编辑分类'
  dialogVisible.value = true
  
  // 赋值
  form.id = row.id
  form.name = row.name
  form.description = row.description
  form.status = row.status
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
  form.status = 1
}

// 保存分类
function saveCategory() {
  if (!categoryFormRef.value) return
  
  categoryFormRef.value.validate((valid) => {
    if (valid) {
      const url = isAdd.value ? 'addCategory' : 'updateCategory'
      
      // 获取当前登录用户的ID
      const currentUser = JSON.parse(localStorage.getItem('user') || '{}');
      const currentUserId = currentUser.id || 1; // 默认为管理员ID
      
      const params = {
        id: form.id,
        name: form.name,
        description: form.description,
        creatorId: isAdd.value ? currentUserId : undefined, // 只在添加时设置创建者ID
        status: form.status
      }
      
      request({
        method: 'get',
        url: `http://127.0.0.1:8080/category/${url}`,
        params: params
      }).then(res => {
        ElMessage.success(isAdd.value ? '添加分类成功' : '更新分类成功')
        dialogVisible.value = false
        getData() // 刷新列表
      }).catch(err => {
        ElMessage.error(isAdd.value ? '添加分类失败' : '更新分类失败')
        console.error(err)
      })
    }
  })
}

// 删除分类
function deleteCategory(id) {
  ElMessageBox.confirm('确定要删除这个分类吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/category/deleteCategory',
      params: { id }
    }).then(res => {
      ElMessage.success('删除成功')
      getData() // 刷新列表
    }).catch(err => {
      ElMessage.error('删除失败')
      console.error(err)
    })
  }).catch(() => {
    // 用户取消删除
  })
}

// 处理选择变化
function handleSelectionChange(selection) {
  selectedCategories.value = selection
}

// 清空选择
function clearSelection() {
  categoryTable.value.clearSelection()
  selectedCategories.value = []
}

// 批量删除
function batchDelete() {
  if (selectedCategories.value.length === 0) {
    ElMessage.warning('请选择要删除的分类')
    return
  }

  const categoryIds = selectedCategories.value.map(c => c.id)
  const categoryNames = selectedCategories.value.map(c => `分类: ${c.name}`)

  ElMessageBox.confirm(
    `确定要删除选中的 ${selectedCategories.value.length} 个分类吗`,
    '批量删除确认',
    {
      confirmButtonText: '确定删除',
      cancelButtonText: '取消',
      type: 'warning',
      dangerouslyUseHTMLString: true
    }
  ).then(() => {
    // 逐个删除分类
    const deletePromises = categoryIds.map(id =>
      request({
        method: 'get',
        url: 'http://127.0.0.1:8080/category/deleteCategory',
        params: { id }
      })
    )

    Promise.all(deletePromises)
      .then(() => {
        ElMessage.success(`成功删除 ${selectedCategories.value.length} 个分类`)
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
  if (selectedCategories.value.length === 0) {
    ElMessage.warning('请选择要修改状态的分类')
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
  const categoryIds = selectedCategories.value.map(c => c.id)

  // 逐个更新状态
  const updatePromises = selectedCategories.value.map(category =>
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/category/updateCategory',
      params: {
        id: category.id,
        name: category.name,
        description: category.description,
        status: status
      }
    })
  )

  Promise.all(updatePromises)
    .then(() => {
      ElMessage.success(`成功将 ${selectedCategories.value.length} 个分类状态设置为${selectedStatus.value}`)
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

// 显示详情对话框
function showDetailDialog(row) {
  currentDetail.value = { ...row }
  detailDialogVisible.value = true
  // 获取该分类的题目统计数据
  getCategoryStats(row.name)
  // 获取创建者名称
  if (row.creatorId && !userMap.value.has(row.creatorId)) {
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/findUserById',
      params: { id: row.creatorId }
    }).then(res => {
      if (res.data && res.data.data) {
        userMap.value.set(res.data.data.id, res.data.data.username)
      }
    }).catch(() => {})
  }
}

// 获取分类的题目统计
function getCategoryStats(categoryName) {
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/questionListByPage',
    params: {
      pageSize: 1000,
      pageNum: 1
    }
  }).then(res => {
    const allQuestions = res.data.data.list || []
    const categoryQuestions = allQuestions.filter(q => q.subject === categoryName)

    // 统计各种类型的题目数量
    // 难度分类：1-2星为简单题，3-4星为一般题，5星为困难题
    categoryStats.value = {
      totalQuestions: categoryQuestions.length,
      singleChoice: categoryQuestions.filter(q => q.type === 1).length,
      multipleChoice: categoryQuestions.filter(q => q.type === 2).length,
      judgeChoice: categoryQuestions.filter(q => q.type === 3).length,
      easyQuestions: categoryQuestions.filter(q => q.difficulty <= 2).length,
      mediumQuestions: categoryQuestions.filter(q => q.difficulty >= 3 && q.difficulty <= 4).length,
      hardQuestions: categoryQuestions.filter(q => q.difficulty === 5).length
    }
  }).catch(err => {
    console.error('获取题目统计失败:', err)
    categoryStats.value = {
      totalQuestions: 0,
      singleChoice: 0,
      multipleChoice: 0,
      judgeChoice: 0,
      easyQuestions: 0,
      mediumQuestions: 0,
      hardQuestions: 0
    }
  })
}

// 组件挂载时获取数据
onMounted(() => {
  getData()
})

// 题目管理相关
const questionDialogVisible = ref(false)
const currentCategory = ref({})
const questionList = ref([])
const questionLoading = ref(false)
const questionTotal = ref(0)
const questionPageSize = ref(10)
const questionCurrentPage = ref(1)
const questionSearchKeyword = ref('')
const questionSearchType = ref(null)
const questionSearchDifficulty = ref(null)
const questionSearchStatus = ref(null)

// 批量选择题目相关
const selectedQuestionsInDialog = ref([])
const questionTableInDialog = ref(null)

// 题目表单相关
const questionDialogFormVisible = ref(false)
const questionDialogTitle = ref('')
const isAddQuestion = ref(false)
const questionFormRef = ref()

// 题目表单
const questionForm = reactive({
  id: '',
  content: '',
  description: '',
  type: 1,
  subject: '',
  difficulty: 1,
  optionA: '',
  optionB: '',
  optionC: '',
  optionD: '',
  optionE: '',
  optionF: '',
  answer: '',
  analysis: ''
})

// 题目表单验证规则
const questionRules = {
  content: [
    { required: true, message: '请输入题目内容', trigger: 'blur' }
  ],
  type: [
    { required: true, message: '请选择题目类型', trigger: 'change' }
  ],
  subject: [
    { required: true, message: '请输入学科名称', trigger: 'blur' }
  ],
  answer: [
    { required: true, message: '请输入正确答案', trigger: 'blur' }
  ]
}

// 题目详情相关
const questionDetailDialogVisible = ref(false)
const currentQuestionDetail = ref({})

// 管理题目
function manageQuestions(row) {
  currentCategory.value = row
  questionDialogVisible.value = true
  getQuestionsByCategory(row.name)
}

// 获取分类下的题目
function getQuestionsByCategory(subject) {
  questionLoading.value = true
  // 获取所有题目，不分页，确保能获取到最新添加的题目
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/questionListByPage',
    params: {
      pageSize: 1000, // 获取所有题目
      pageNum: 1
    }
  }).then(res => {
    // 过滤出属于当前分类的题目
    const allQuestions = res.data.data.list || []
    questionList.value = allQuestions.filter(q => q.subject === subject)
    questionTotal.value = questionList.value.length
    // 重置分页参数
    questionCurrentPage.value = 1
    // 获取创建者名称
    loadQuestionUserNames()
  }).catch(err => {
    ElMessage.error('获取题目列表失败')
    console.error("获取题目列表失败:", err)
  }).finally(() => {
    questionLoading.value = false
  })
}

// 为题目列表加载用户名称
function loadQuestionUserNames() {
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

// 搜索分类下的题目
function searchQuestionsInCategory() {
  // 检查是否有筛选条件
  const hasFilter = questionSearchKeyword.value.trim() ||
                    questionSearchType.value !== null ||
                    questionSearchDifficulty.value !== null ||
                    questionSearchStatus.value !== null

  if (!hasFilter) {
    getQuestionsByCategory(currentCategory.value.name)
    return
  }

  questionLoading.value = true
  request({
    method: 'get',
    url: 'http://127.0.0.1:8080/searchQuestion',
    params: {
      keyword: questionSearchKeyword.value || undefined,
      type: questionSearchType.value,
      subject: currentCategory.value.name,
      difficulty: questionSearchDifficulty.value,
      status: questionSearchStatus.value
    }
  }).then(res => {
    questionList.value = res.data.data || []
    questionTotal.value = questionList.value.length
    // 获取创建者名称
    loadQuestionUserNames()
  }).catch(err => {
    ElMessage.error('搜索题目失败')
    console.error("搜索题目失败:", err)
  }).finally(() => {
    questionLoading.value = false
  })
}

// 重置题目搜索
function resetQuestionSearch() {
  questionSearchKeyword.value = ''
  questionSearchType.value = null
  questionSearchDifficulty.value = null
  questionSearchStatus.value = null
  getQuestionsByCategory(currentCategory.value.name)
}

// 题目分页相关方法
function handleQuestionCurrentChange(page) {
  questionCurrentPage.value = page
  getQuestionsByCategory(currentCategory.value.name)
}

function handleQuestionSizeChange(size) {
  questionPageSize.value = size
  questionCurrentPage.value = 1
  getQuestionsByCategory(currentCategory.value.name)
}

// 关闭题目对话框
function handleQuestionDialogClose() {
  questionDialogVisible.value = false
  currentCategory.value = {}
  questionList.value = []
  selectedQuestionsInDialog.value = []
}

// 添加题目到分类
function addQuestionToCategory() {
  isAddQuestion.value = true
  questionDialogTitle.value = '添加题目'
  questionDialogFormVisible.value = true
  resetQuestionForm()
  
  // 设置默认学科为当前分类名称
  questionForm.subject = currentCategory.value.name
}

// 编辑题目
function editQuestion(row) {
  isAddQuestion.value = false
  questionDialogTitle.value = '编辑题目'
  questionDialogFormVisible.value = true
  
  // 赋值基础信息
  questionForm.id = row.id
  questionForm.content = row.content
  questionForm.description = row.description
  questionForm.type = row.type
  questionForm.subject = row.subject
  questionForm.difficulty = row.difficulty
  
  // 提取questionInfo中的数据
  const questionInfo = row.questionInfo || {}
  questionForm.optionA = questionInfo.optionA || ''
  questionForm.optionB = questionInfo.optionB || ''
  questionForm.optionC = questionInfo.optionC || ''
  questionForm.optionD = questionInfo.optionD || ''
  questionForm.optionE = questionInfo.optionE || ''
  questionForm.optionF = questionInfo.optionF || ''
  questionForm.answer = questionInfo.answer || ''
  questionForm.analysis = questionInfo.analysis || ''
}

// 重置题目表单
function resetQuestionForm() {
  questionForm.id = ''
  questionForm.content = ''
  questionForm.description = ''
  questionForm.type = 1
  questionForm.subject = currentCategory.value.name
  questionForm.difficulty = 1
  questionForm.optionA = ''
  questionForm.optionB = ''
  questionForm.optionC = ''
  questionForm.optionD = ''
  questionForm.optionE = ''
  questionForm.optionF = ''
  questionForm.answer = ''
  questionForm.analysis = ''
}

// 关闭题目表单对话框
function handleQuestionFormClose() {
  questionDialogFormVisible.value = false
}

// 保存题目
function saveQuestion() {
  if (!questionFormRef.value) return
  
  questionFormRef.value.validate((valid) => {
    if (valid) {
      const url = isAddQuestion.value ? 'addQuestion' : 'updateQuestion'
      
      // 获取当前登录用户的ID
      const currentUser = JSON.parse(localStorage.getItem('user') || '{}');
      const currentUserId = currentUser.id || 1; // 默认为管理员ID
      
      const params = {
        // 基础参数
        id: questionForm.id, // 修改时需要传递id
        content: questionForm.content,
        type: questionForm.type,
        subject: questionForm.subject,
        difficulty: questionForm.difficulty,
        description: questionForm.description,
        status: 1, // 默认启用
        // 平级选项和答案（与后端接口参数名完全一致）
        optionA: questionForm.optionA,
        optionB: questionForm.optionB,
        optionC: questionForm.optionC,
        optionD: questionForm.optionD,
        optionE: questionForm.optionE,
        optionF: questionForm.optionF,
        answer: questionForm.answer,
        analysis: questionForm.analysis,
        creatorId: currentUserId
      }
      
      request({
        method: 'get',
        url: `http://127.0.0.1:8080/${url}`,
        params: params
      }).then(res => {
        ElMessage.success(isAddQuestion.value ? '添加题目成功' : '更新题目成功')
        questionDialogFormVisible.value = false
        // 重置分页参数并刷新题目列表
        questionCurrentPage.value = 1
        getQuestionsByCategory(currentCategory.value.name) // 刷新题目列表
      }).catch(err => {
        ElMessage.error(isAddQuestion.value ? '添加题目失败' : '更新题目失败')
        console.error(`${isAddQuestion.value ? '添加' : '更新'}题目失败:`, err)
      })
    }
  })
}

// 从分类中删除题目
function deleteQuestionFromCategory(id) {
  ElMessageBox.confirm('确定要删除这个题目吗？', '提示', {
    confirmButtonText: '确定',
    cancelButtonText: '取消',
    type: 'warning'
  }).then(() => {
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/deleteQuestionById',
      params: { id }
    }).then(res => {
      ElMessage.success('删除成功')
      // 重置分页参数并刷新题目列表
      questionCurrentPage.value = 1
      getQuestionsByCategory(currentCategory.value.name) // 刷新题目列表
    }).catch(err => {
      ElMessage.error('删除失败')
      console.error(err)
    })
  }).catch(() => {
    // 用户取消删除
  })
}

// 处理题目选择变化
function handleQuestionSelectionChange(selection) {
  selectedQuestionsInDialog.value = selection
}

// 清空题目选择
function clearQuestionSelection() {
  questionTableInDialog.value.clearSelection()
  selectedQuestionsInDialog.value = []
}

// 批量删除题目
function batchDeleteQuestionsInDialog() {
  if (selectedQuestionsInDialog.value.length === 0) {
    ElMessage.warning('请选择要删除的题目')
    return
  }

  const questionIds = selectedQuestionsInDialog.value.map(q => q.id)

  ElMessageBox.confirm(
    `确定要删除选中的 ${selectedQuestionsInDialog.value.length} 道题目吗`,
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
        ElMessage.success(`成功删除 ${selectedQuestionsInDialog.value.length} 道题目`)
        clearQuestionSelection()
        // 重置分页参数并刷新题目列表
        questionCurrentPage.value = 1
        getQuestionsByCategory(currentCategory.value.name)
      })
      .catch((error) => {
        ElMessage.error('批量删除失败，请重试')
        console.error('批量删除失败:', error)
      })
  }).catch(() => {
    // 用户取消操作
  })
}

// 显示题目详情
function showQuestionDetail(row) {
  currentQuestionDetail.value = { ...row }
  questionDetailDialogVisible.value = true
  // 获取创建者名称
  if (row.creatorId && !userMap.value.has(row.creatorId)) {
    request({
      method: 'get',
      url: 'http://127.0.0.1:8080/findUserById',
      params: { id: row.creatorId }
    }).then(res => {
      if (res.data && res.data.data) {
        userMap.value.set(res.data.data.id, res.data.data.username)
      }
    }).catch(() => {})
  }
}
</script>

<style scoped>
.user-management-container {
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

.pagination {
  margin-top: 20px;
  text-align: center;
  padding: 10px 0;
}

.user-form {
  margin-top: 15px;
}

.gender-group {
  display: flex;
  gap: 20px;
  margin-top: 5px;
}

/* 优化后的操作栏样式 */
.operation-btn-group {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 12px;
}

.edit-btn, .delete-btn, .detail-btn, .question-manage-btn {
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
  transform: translateY(-1px);
  box-shadow: 0 4px 8px rgba(64, 158, 255, 0.2);
}

.delete-btn {
  color: #fff;
  background-color: #fe8b82;
  border-color: #fe8b82;
}

.delete-btn:hover {
  background-color: #ef4444;
  border-color: #ef4444;
  transform: translateY(-1px);
  box-shadow: 0 4px 8px rgba(239, 68, 68, 0.2);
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

/* 按钮激活状态（点击时） */
.edit-btn:active, .delete-btn:active, .detail-btn:active, .question-manage-btn:active {
  transform: translateY(0);
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
}

.question-manage-btn {
  background-color: #67c23a;
  border-color: #b3e19d;
  color: #fff;
  transition: all 0.2s ease;
}

.question-manage-btn:hover {
  background-color: #529b2e;
  border-color: #67c23a;
  transform: translateY(-1px);
  box-shadow: 0 4px 8px rgba(103, 194, 58, 0.2);
}

/* 题目管理对话框样式 */
.question-management-section {
  padding: 20px;
}

.question-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  margin-bottom: 20px;
}

.question-header h3 {
  margin: 0;
  color: #333;
}

.add-question-btn {
  padding: 8px 16px;
}

.question-search-bar {
  display: flex;
  align-items: center;
  padding: 15px 0;
  gap: 15px;
  flex-wrap: wrap;
}

/* 题目筛选区域样式 */
.question-filter-section {
  padding: 15px 0;
}

.question-filter-section .filter-row {
  display: flex;
  align-items: center;
  gap: 12px;
  flex-wrap: wrap;
}

.question-filter-section .filter-item {
  display: flex;
  align-items: center;
  gap: 6px;
}

.question-filter-section .filter-label {
  font-size: 14px;
  color: #606266;
  white-space: nowrap;
  font-weight: 500;
}

.question-filter-section .filter-actions {
  display: flex;
  gap: 8px;
  margin-left: auto;
}

/* 题目类型标签样式 */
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

/* 详情对话框样式 */
.detail-container {
  padding: 10px;
}

.detail-section {
  margin-bottom: 25px;
}

.detail-section-title {
  font-size: 16px;
  font-weight: 600;
  color: #333;
  margin-bottom: 15px;
  padding-bottom: 8px;
  border-bottom: 2px solid #409eff;
}

.detail-value {
  color: #606266;
  font-weight: 500;
}

/* 统计卡片样式 */
.stat-card {
  background: linear-gradient(135deg, #f5f7fa 0%, #ffffff 100%);
  border-radius: 8px;
  padding: 15px;
  text-align: center;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
  transition: all 0.3s ease;
}

.stat-card:hover {
  transform: translateY(-2px);
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.12);
}

.stat-label {
  font-size: 14px;
  color: #909399;
  margin-bottom: 8px;
}

.stat-value {
  font-size: 24px;
  font-weight: bold;
  color: #303133;
}

.stat-single {
  color: #409eff;
}

.stat-multiple {
  color: #67c23a;
}

.stat-judge {
  color: #f9a825;
}

.stat-easy {
  color: #95de64;
}

.stat-medium {
  color: #faad14;
}

.stat-hard {
  color: #ff4d4f;
}

/* 固定列样式 */
.el-table__fixed-right {
  height: 100% !important;
  box-shadow: -5px 0 10px rgba(0, 0, 0, 0.1);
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
  
  .question-header {
    flex-direction: column;
    gap: 15px;
    align-items: stretch;
  }
  
  .question-search-bar {
    flex-direction: column;
    align-items: stretch;
  }

  .question-filter-section .filter-row {
    flex-direction: column;
    align-items: stretch;
  }

  .question-filter-section .filter-actions {
    margin-left: 0;
  }

  /* 移动端确保操作栏可见 */
  .el-table__fixed-right {
    position: sticky !important;
    right: 0;
    z-index: 10;
  }

  .operation-btn-group {
    flex-wrap: wrap;
    gap: 8px;
    justify-content: center;
  }

  .edit-btn, .delete-btn, .detail-btn, .question-manage-btn {
    flex: 1;
    min-width: 60px;
    padding: 8px 12px;
    font-size: 12px;
    height: 36px;
  }
}

/* 题目详情对话框样式 */
.question-detail-container {
  padding: 10px;
}

.content-text {
  white-space: pre-wrap;
  word-break: break-word;
  line-height: 1.6;
}

.options-container {
  margin-bottom: 20px;
  padding: 15px;
  background-color: #f8f9fa;
  border-radius: 8px;
}

.option-item {
  display: flex;
  align-items: flex-start;
  padding: 8px 0;
  border-bottom: 1px solid #e9ecef;
}

.option-item:last-child {
  border-bottom: none;
}

.option-label {
  font-weight: 600;
  color: #409eff;
  min-width: 30px;
  flex-shrink: 0;
}

.option-text {
  color: #606266;
  line-height: 1.6;
}

.answer-section {
  margin-top: 15px;
}

.answer-tag {
  font-size: 14px;
  padding: 6px 12px;
  font-weight: 500;
}

.analysis-text {
  white-space: pre-wrap;
  word-break: break-word;
  line-height: 1.6;
}
</style>