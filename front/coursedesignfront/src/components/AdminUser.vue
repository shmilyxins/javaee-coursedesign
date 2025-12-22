<template>
	<div class="user-management-container">
		<h1 class="page-title">用户管理</h1>
		<el-card class="main-card">
			<div class="search-bar">
				<el-input 
					v-model="searchKeyword" 
					placeholder="请输入用户名、真实姓名、邮箱或手机号"
					style="width: 300px;" 
					@keyup.enter="searchUser"
					clearable
				>
					<template #prefix>
						<el-icon class="search-icon"><Search /></el-icon>
					</template>
				</el-input>
				<el-button type="success" @click="searchUser" class="search-btn">
					<el-icon><Search /></el-icon> 搜索
				</el-button>
				<el-button @click="resetSearch" class="reset-btn">重置</el-button>
				<el-button type="primary" @click="addUser" class="add-btn">
					<el-icon><Plus /></el-icon> 增加用户
				</el-button>
			</div>
			
			<el-dialog 
				v-model="dialogVisible" 
				title="编辑或增加用户" 
				width="500px" 
				:before-close="handleClose"
				:destroy-on-close="true"
			>
				<el-form :model="form" label-width="100px" style="max-width: 600px" class="user-form">
					<el-form-item label="id" v-if="!isAdd">
						<el-input v-model="form.id" readonly />
					</el-form-item>
					<el-form-item label="用户名" :rules="[{ required: true, message: '请输入用户名', trigger: 'blur' }]">
						<el-input v-model="form.username" />
					</el-form-item>
					<el-form-item label="密码" :rules="[{ required: isAdd, message: '请输入密码', trigger: 'blur' }]">
						<el-input v-model="form.password" type="password" />
					</el-form-item>
					<el-form-item label="邮箱">
						<el-input v-model="form.email" />
					</el-form-item>
					<el-form-item label="手机号">
						<el-input v-model="form.phone" />
					</el-form-item>
					<el-form-item label="真实姓名">
						<el-input v-model="form.realName" />
					</el-form-item>
					<el-form-item label="性别">
					  <el-radio-group v-model="form.gender" class="gender-group">
					    <el-radio label="1">男</el-radio>
					    <el-radio label="0">女</el-radio>
						<el-radio label="2">其他</el-radio>
					  </el-radio-group>
					</el-form-item>
				</el-form>
				
				<el-upload 
					class="upload-demo" 
					drag 
					:on-success="handleSuccess"
					action="http://127.0.0.1:8080/uploadCommit" 
					multiple
					:limit="1"
				>
					<el-icon class="el-icon--upload"><UploadFilled /></el-icon>
					<div class="el-upload__text">
						Drop file here or <em>click to upload</em>
					</div>
					<template #tip>
						<div class="el-upload__tip">
							jpg/png files with a size less than 500kb
						</div>
					</template>
				</el-upload>
				
				<template #footer>
					<div class="dialog-footer">
						<el-button @click="dialogVisible = false">取消</el-button>
						<el-button type="primary" @click="updateUser">
							确认
						</el-button>
					</div>
				</template>
			</el-dialog>

			<!-- 用户详情弹窗 -->
			<el-dialog
				v-model="detailDialogVisible"
				title="用户详情"
				width="700px"
				:before-close="handleDetailClose"
				:destroy-on-close="true"
			>
				<div class="user-detail-container" v-if="selectedUser">
					<!-- 基本信息 -->
					<div class="detail-section">
						<h3 class="section-title">
							<el-icon><User /></el-icon> 基本信息
						</h3>
						<div class="info-grid">
							<div class="info-item">
								<span class="label">用户ID：</span>
								<span class="value">{{ selectedUser.id }}</span>
							</div>
							<div class="info-item">
								<span class="label">用户名：</span>
								<span class="value">{{ selectedUser.username }}</span>
							</div>
							<div class="info-item">
								<span class="label">真实姓名：</span>
								<span class="value">{{ selectedUser.userInfo?.realName || '未设置' }}</span>
							</div>
							<div class="info-item">
								<span class="label">性别：</span>
								<span class="value">
									{{ selectedUser.userInfo?.gender == 1 ? '男' : selectedUser.userInfo?.gender == 0 ? '女' : '其他' }}
								</span>
							</div>
							<div class="info-item">
								<span class="label">邮箱：</span>
								<span class="value">{{ selectedUser.email || '未设置' }}</span>
							</div>
							<div class="info-item">
								<span class="label">手机号：</span>
								<span class="value">{{ selectedUser.phone || '未设置' }}</span>
							</div>
						</div>
					</div>

					<!-- 头像信息 -->
					<div class="detail-section">
						<h3 class="section-title">
							<el-icon><Picture /></el-icon> 头像
						</h3>
						<div class="avatar-section">
							<img
								:src="'http://127.0.0.1:8080/' + selectedUser.userInfo?.avatar"
								alt="用户头像"
								class="detail-avatar"
								:onerror="`this.src='https://picsum.photos/100/100?random=${selectedUser.id}'`"
							>
						</div>
					</div>

					<!-- 账户信息 -->
					<div class="detail-section">
						<h3 class="section-title">
							<el-icon><Setting /></el-icon> 账户信息
						</h3>
						<div class="info-grid">
							<div class="info-item">
								<span class="label">注册时间：</span>
								<span class="value">{{ new Date(selectedUser.createTime).toLocaleString('zh-CN') }}</span>
							</div>
							<div class="info-item">
								<span class="label">最后更新：</span>
								<span class="value">{{ new Date(selectedUser.updateTime).toLocaleString('zh-CN') }}</span>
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

			<el-table 
				:data="userInfoList" 
				border 
				:cell-style="{ padding: '12px' }" 
				style="width: 100%"
				:header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
				empty-text="暂无数据"
				v-loading="loading"
			>
				<el-table-column label="ID" prop="id" align="center" width="80" />
				<el-table-column label="用户名" prop="username" align="center" />
				<el-table-column label="头像" prop="avatar" align="center" width="100">
					<template #default="scope">
						<img 
							:src="'http://127.0.0.1:8080/' + scope.row.userInfo.avatar" 
							alt="头像"
							class="avatar-img"
							:onerror="`this.src='https://picsum.photos/50/50?random=${scope.row.id}'`"
						>
					</template>
				</el-table-column>
				<el-table-column label="真实姓名" prop="userInfo.realName" align="center" />
				<el-table-column label="性别" prop="userInfo.gender" align="center" width="80">
					<template #default="scope">
						{{scope.row.userInfo.gender == 1 ? '男':scope.row.userInfo.gender == 0 ?'女':'其他'}}
					</template>
				</el-table-column>
				<el-table-column label="邮箱" prop="email" align="center" />
				<el-table-column label="手机号" prop="phone" align="center" width="140"/>
				<el-table-column label="注册时间" align="center">
					<template #default="scope">
						{{new Date(scope.row.createTime).toLocaleString('zh-CN')}}
					</template>
				</el-table-column>
				<el-table-column label="更新时间" align="center">
					<template #default="scope">
						{{new Date(scope.row.updateTime).toLocaleString('zh-CN')}}
					</template>
				</el-table-column>
				<!-- 优化后的操作栏 -->
				<el-table-column label="操作" align="center" width="300">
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
	import {
		ref,
		onMounted,
		reactive
	} from 'vue'
	import request from '../api/request.js'
	import {
		Edit,
		Delete,
		UploadFilled,
		Search,
		Plus,
		View,
		User,
		Picture,
		Setting
	} from '@element-plus/icons-vue'
	import { ElMessage, ElMessageBox } from 'element-plus'
	
	onMounted(() => {
		getData()
	})
	
	const userInfoList = ref([])
	const total = ref(0)
	const pageSize = ref(10)
	const currentPage = ref(1)
	const loading = ref(false)
	
	// 获取用户列表数据
	function getData() {
		loading.value = true
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/userListByPage',
			params:{
				pageSize: pageSize.value,
				pageNum: currentPage.value
			}
		}).then(res => {
			userInfoList.value = res.data.data.list || []
			total.value = res.data.data.total || 0
		}).catch(err => {
			ElMessage.error('获取数据失败')
			console.error(err)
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
	
	// 删除用户
	function handleDelete(id) {
	  ElMessageBox.confirm('确定要删除该用户吗？', '提示', {
	    confirmButtonText: '确定',
	    cancelButtonText: '取消',
	    type: 'warning',
	  }).then(() => {
	    request({
	      method: 'get',
	      url: 'http://127.0.0.1:8080/deleteUserById',
	      params: { id }
	    }).then(res => {
	      ElMessage.success('删除成功')
	      getData()
	    }).catch(err => {
	      ElMessage.error('删除失败')
	      console.error(err)
	    })
	  }).catch(() => {
	
	  })
	}
	
	// 对话框相关
	const dialogVisible = ref(false)
	const form = reactive({
		id: '',
		username: '',
		password: '',
		email: '',
		phone: '',
		realName: '',
		avatar: '',
		gender: ''
	})
	const isAdd = ref(false)

	// 详情弹窗相关
	const detailDialogVisible = ref(false)
	const selectedUser = ref(null)
	const detailLoading = ref(false)

	function addUser() {
		isAdd.value = true
		dialogVisible.value = true
		// 重置表单
		Object.keys(form).forEach(key => {
			form[key] = ''
		})
	}
	
	function handleClose(){
		dialogVisible.value = false
	}
	
	// 编辑用户
	function handleEdit(row) {
		isAdd.value = false
		dialogVisible.value = true
		form.id = row.id
		form.username = row.username
		form.password = '' // 编辑时密码清空，避免展示原密码
		form.email = row.email
		form.phone = row.phone
		form.realName = row.userInfo?.realName || ''
		form.gender = row.userInfo?.gender?.toString() || ''
		form.avatar = row.userInfo?.avatar || ''
	}

	// 保存用户信息
	function updateUser() {
		if (!form.username) {
			ElMessage.warning('请输入用户名')
			return
		}
		
		if (isAdd.value && !form.password) {
			ElMessage.warning('请输入密码')
			return
		}
		
		const url = isAdd.value ? 'registerCommit' : 'updateUser'
		
		request({
			method: 'get',
			url: `http://127.0.0.1:8080/${url}`,
			params: form
		}).then(res => {
			ElMessage.success(isAdd.value ? '添加成功' : '更新成功')
			dialogVisible.value = false
			getData()
		}).catch(err => {
			ElMessage.error(isAdd.value ? '添加失败' : '更新失败')
			console.error(err)
		})
	}

	// 上传成功回调
	function handleSuccess(response, file, filelist) {
		console.log(response)
		form.avatar = response.data
		ElMessage.success('上传成功')
	}
	
	// 搜索功能
	const searchKeyword = ref('')

	function searchUser() {
		if (!searchKeyword.value.trim()) {
			getData()
			return
		}
		
		loading.value = true
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/searchUser',
			params: { keyword: searchKeyword.value }
		}).then(res => {
			userInfoList.value = res.data.data || []
			total.value = userInfoList.value.length
		}).catch(err => {
			ElMessage.error('搜索失败')
			console.error(err)
		}).finally(() => {
			loading.value = false
		})
	}

	function resetSearch() {
		searchKeyword.value = ''
		getData()
	}

	// 查看用户详情
	function handleDetail(row) {
		selectedUser.value = null
		detailDialogVisible.value = true
		detailLoading.value = true

		// 获取完整的用户信息，包括userInfo关联数据
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/getUserDetail',
			params: { userId: row.id }
		}).then(res => {
			if (res.data && res.data.data) {
				selectedUser.value = res.data.data
			} else {
				// 如果没有单独的详情接口，直接使用列表中的数据
				selectedUser.value = row
			}
		}).catch(err => {
			console.error('获取用户详情失败:', err)
			ElMessage.warning('获取详细信息失败，显示基本信息')
			// 如果获取详情失败，仍然显示基本信息
			selectedUser.value = row
		}).finally(() => {
			detailLoading.value = false
		})
	}

	// 关闭详情弹窗
	function handleDetailClose() {
		detailDialogVisible.value = false
		selectedUser.value = null
	}
</script>

<style scoped>
.user-management-container {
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

.avatar-img {
  width: 50px;
  height: 50px;
  border-radius: 50%;
  object-fit: cover;
  border: 1px solid #eee;
  transition: transform 0.2s;
}

.avatar-img:hover {
  transform: scale(1.1);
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
  gap: 12px; /* 按钮间距，视觉舒适 */
}

/* 统一所有操作按钮的基础样式 */
.edit-btn, .delete-btn, .detail-btn {
  padding: 6px 14px;
  font-size: 13px;
  height: 32px;
  min-width: 70px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 4px; /* 图标与文字间距 */
  box-sizing: border-box; /* 确保padding不会影响总尺寸 */
  font-weight: 500;
  border-radius: 4px;
  cursor: pointer;
  transition: all 0.2s ease;
  white-space: nowrap; /* 防止文字换行 */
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
.edit-btn:active, .delete-btn:active, .detail-btn:active {
  transform: translateY(0);
  box-shadow: 0 2px 4px rgba(0, 0, 0, 0.1);
}

.upload-demo {
  margin-top: 20px;
  border: 1px dashed #ddd;
  border-radius: 4px;
  padding: 20px;
}

/* 用户详情弹窗样式 */
.user-detail-container {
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

.avatar-section {
	display: flex;
	justify-content: center;
	padding: 20px 0;
}

.detail-avatar {
	width: 100px;
	height: 100px;
	border-radius: 50%;
	object-fit: cover;
	border: 3px solid #f0f0f0;
	box-shadow: 0 2px 8px rgba(0, 0, 0, 0.1);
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

  .info-grid {
    grid-template-columns: 1fr;
    gap: 12px;
  }

  .info-item {
    flex-direction: column;
    align-items: flex-start;
  }

  .info-item .label {
    width: auto;
    margin-bottom: 4px;
  }

  .operation-btn-group {
    flex-wrap: wrap;
    gap: 8px;
    justify-content: center;
  }

  .edit-btn, .delete-btn, .detail-btn {
    flex: 1;
    min-width: 60px;
    padding: 8px 12px; /* 移动端增加内边距，便于触摸 */
    font-size: 12px; /* 稍微减小字体大小 */
    height: 36px; /* 稍微增加高度，便于触摸 */
  }
}
</style>