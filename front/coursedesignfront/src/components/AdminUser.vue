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
				<el-table-column label="手机号" prop="phone" align="center" />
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
		Plus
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

.edit-btn, .delete-btn {
  padding: 6px 14px;
  font-size: 13px;
  height: 32px;
  min-width: 70px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 4px; /* 图标与文字间距 */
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

.upload-demo {
  margin-top: 20px;
  border: 1px dashed #ddd;
  border-radius: 4px;
  padding: 20px;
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
}
</style>