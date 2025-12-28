<template>
	<div class="admin-management-container">
		<h1 class="page-title">管理员管理</h1>
		<el-card class="main-card">
			<!-- 筛选搜索区域 -->
			<div class="filter-section">
				<div class="filter-row">
					<div class="filter-item">
						<label class="filter-label">用户名：</label>
						<el-input v-model="searchForm.username" placeholder="请输入用户名" clearable
							style="width: 120px;" @keyup.enter="searchAdmin" />
					</div>
					<div class="filter-item">
						<label class="filter-label">真实姓名：</label>
						<el-input v-model="searchForm.realName" placeholder="请输入真实姓名" clearable
							style="width: 120px;" @keyup.enter="searchAdmin" />
					</div>
					<div class="filter-item">
						<label class="filter-label">邮箱：</label>
						<el-input v-model="searchForm.email" placeholder="请输入邮箱" clearable
							style="width: 150px;" @keyup.enter="searchAdmin" />
					</div>
					<div class="filter-item">
						<label class="filter-label">手机号：</label>
						<el-input v-model="searchForm.phone" placeholder="请输入手机号" clearable
							style="width: 130px;" @keyup.enter="searchAdmin" />
					</div>
					<div class="filter-item">
						<label class="filter-label">状态：</label>
						<el-select v-model="searchForm.status" placeholder="全部" clearable style="width: 80px;">
							<el-option label="启用" :value="1" />
							<el-option label="禁用" :value="0" />
						</el-select>
					</div>
					<div class="filter-item filter-actions">
						<el-button type="primary" @click="searchAdmin">
							<el-icon><Search /></el-icon> 搜索
						</el-button>
						<el-button @click="resetSearch" class="reset-btn">
							<el-icon><RefreshLeft /></el-icon> 重置
						</el-button>
						<el-button type="success" @click="showAddDialog" class="add-btn">
							<el-icon><Plus /></el-icon> 添加管理员
						</el-button>
					</div>
				</div>
			</div>

			<!-- 批量操作按钮组 -->
			<div class="batch-operations" v-if="multipleSelection.length > 0">
				<div class="batch-info">
					<el-icon><Select /></el-icon>
					<span class="selected-count">已选择 {{ multipleSelection.length }} 个管理员</span>
				</div>
				<div class="batch-buttons">
					<el-button type="warning" @click="batchResetPassword" size="small" class="batch-btn">
						<el-icon><Lock /></el-icon> 批量重置密码
					</el-button>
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

			<!-- 批量状态修改对话框 -->
			<el-dialog
				v-model="batchStatusDialogVisible"
				title="批量修改状态"
				width="500px"
			>
				<div class="batch-status-content">
					<el-alert
						:title="`将对 ${multipleSelection.length} 个管理员进行状态修改`"
						type="warning"
						:closable="false"
						style="margin-bottom: 20px"
					/>
					<div class="status-selector">
						<label>选择状态：</label>
						<el-select v-model="selectedStatus" placeholder="请选择状态" style="width: 200px">
							<el-option label="启用" value="启用"></el-option>
							<el-option label="禁用" value="禁用"></el-option>
						</el-select>
					</div>
				</div>
				<template #footer>
					<span class="dialog-footer">
						<el-button @click="batchStatusDialogVisible = false">取消</el-button>
						<el-button type="primary" @click="confirmBatchChangeStatus">确认修改</el-button>
					</span>
				</template>
			</el-dialog>

			<!-- 管理员列表 -->
			<el-table ref="adminTable" :data="adminList" border style="width: 100%" v-loading="loading"
				:header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
				@selection-change="handleSelectionChange">
				<el-table-column type="selection" width="55" align="center" />
				<el-table-column prop="id" label="ID" align="center" width="80" />
				<el-table-column label="头像" align="center" width="80">
					<template #default="scope">
						<img :src="'http://127.0.0.1:8080/' + (scope.row.userInfo?.avatar || 'default-avatar.png')"
							alt="头像" class="avatar-img"
							:onerror="`this.src='https://picsum.photos/50/50?random=${scope.row.id}'`">
					</template>
				</el-table-column>
				<el-table-column prop="username" label="用户名" align="center" width="120" />
				<el-table-column label="真实姓名" align="center" width="120">
					<template #default="scope">
						{{ scope.row.userInfo?.realName || '-' }}
					</template>
				</el-table-column>
				<el-table-column label="性别" align="center" width="80">
					<template #default="scope">
						{{ scope.row.userInfo?.gender == 1 ? '男' : scope.row.userInfo?.gender == 0 ? '女' : '-' }}
					</template>
				</el-table-column>
				<el-table-column prop="email" label="邮箱" align="center" width="180" />
				<el-table-column prop="phone" label="手机号" align="center" width="130" />
				<el-table-column label="角色" align="center" width="100">
					<template #default="scope">
						<el-tag type="danger">管理员</el-tag>
					</template>
				</el-table-column>
				<el-table-column label="状态" align="center" width="100">
					<template #default="scope">
						<el-tag :type="scope.row.status === 1 ? 'success' : 'danger'">
							{{ scope.row.status === 1 ? '启用' : '禁用' }}
						</el-tag>
					</template>
				</el-table-column>
				<el-table-column label="注册时间" align="center" width="160">
					<template #default="scope">
						{{ new Date(scope.row.createTime).toLocaleString('zh-CN') }}
					</template>
				</el-table-column>
				<el-table-column label="更新时间" align="center" width="160">
					<template #default="scope">
						{{ new Date(scope.row.updateTime).toLocaleString('zh-CN') }}
					</template>
				</el-table-column>
				<el-table-column label="操作" align="center" width="380" fixed="right">
					<template #default="scope">
						<div class="operation-btn-group">
							<el-button size="small" @click="handleDetail(scope.row)" class="detail-btn">
								<el-icon><View /></el-icon> 详情
							</el-button>
							<el-button size="small" @click="handleEdit(scope.row)" class="edit-btn"
								:disabled="scope.row.id === currentAdminId">
								<el-icon><Edit /></el-icon> 编辑
							</el-button>
							<el-button size="small" type="warning" @click="resetPassword(scope.row)"
								:disabled="scope.row.id === currentAdminId" class="reset-btn">
								<el-icon><Lock /></el-icon> 重置密码
							</el-button>
							<el-button type="danger" size="small" @click="deleteAdmin(scope.row.id)"
								:disabled="scope.row.id === currentAdminId" class="delete-btn">
								<el-icon><Delete /></el-icon> 删除
							</el-button>
						</div>
					</template>
				</el-table-column>
			</el-table>

			<!-- 分页 -->
			<el-pagination background layout="prev, pager, next, sizes, total" :total="total"
				:page-size="pageSize" :current-page="currentPage" @size-change="handleSizeChange"
				@current-change="handleCurrentChange" class="pagination" />
		</el-card>

		<!-- 添加/编辑管理员对话框 -->
		<el-dialog :title="dialogTitle" v-model="dialogVisible" width="600px" :before-close="handleClose"
			:destroy-on-close="true">
			<el-form :model="form" :rules="rules" ref="formRef" label-width="100px" class="admin-form">
				<el-form-item label="ID" v-if="!isAdd">
					<el-input v-model="form.id" readonly />
				</el-form-item>
				<el-form-item label="用户名" prop="username">
					<el-input v-model="form.username" placeholder="请输入用户名" :disabled="!isAdd" />
				</el-form-item>
				<el-form-item label="密码" v-if="isAdd">
					<el-input v-model="generatedPassword" readonly disabled />
					<div class="password-tip">初始密码自动生成为：用户名+123456</div>
				</el-form-item>
				<el-form-item label="邮箱" prop="email">
					<el-input v-model="form.email" placeholder="请输入邮箱" />
				</el-form-item>
				<el-form-item label="手机号" prop="phone">
					<el-input v-model="form.phone" placeholder="请输入手机号" />
				</el-form-item>
				<el-form-item label="真实姓名" prop="realName">
					<el-input v-model="form.realName" placeholder="请输入真实姓名" />
				</el-form-item>
				<el-form-item label="性别" prop="gender">
					<el-radio-group v-model="form.gender" class="gender-group">
						<el-radio :label="1">男</el-radio>
						<el-radio :label="0">女</el-radio>
						<el-radio :label="2">其他</el-radio>
					</el-radio-group>
				</el-form-item>
				<el-form-item label="状态" prop="status" v-if="!isAdd">
					<el-select v-model="form.status" placeholder="请选择状态" style="width: 100%">
						<el-option label="启用" :value="1"></el-option>
						<el-option label="禁用" :value="0"></el-option>
					</el-select>
				</el-form-item>

				<!-- 头像上传 -->
				<el-form-item label="头像">
					<el-upload class="avatar-uploader" action="http://127.0.0.1:8080/uploadCommit"
						:show-file-list="false" :on-success="handleAvatarSuccess" :before-upload="beforeAvatarUpload">
						<img v-if="form.avatar" :src="'http://127.0.0.1:8080/' + form.avatar" class="avatar" />
						<el-icon v-else class="avatar-uploader-icon"><Plus /></el-icon>
					</el-upload>
				</el-form-item>
			</el-form>
			<template #footer>
				<div class="dialog-footer">
					<el-button @click="dialogVisible = false">取消</el-button>
					<el-button type="primary" @click="submitForm">确定</el-button>
				</div>
			</template>
		</el-dialog>

		<!-- 重置密码对话框 -->
		<el-dialog
			v-model="resetPasswordDialogVisible"
			title="重置密码"
			width="450px"
			:destroy-on-close="true"
		>
			<el-alert
				title="重置密码"
				type="warning"
				:closable="false"
				style="margin-bottom: 20px"
			>
				<p>确定要重置管理员 <strong>{{ resetPasswordForm.username }}</strong> 的密码吗？</p>
				<p style="margin-top: 8px; font-size: 12px; color: #666;">默认密码格式：用户名+123456</p>
			</el-alert>
			<el-form :model="resetPasswordForm" label-width="100px">
				<el-form-item label="新密码">
					<el-input
						v-model="resetPasswordForm.newPassword"
						placeholder="默认密码为：用户名+123456"
						show-password
						maxlength="20"
					/>
				</el-form-item>
			</el-form>
			<template #footer>
				<div class="dialog-footer">
					<el-button @click="resetPasswordDialogVisible = false">取消</el-button>
					<el-button type="primary" @click="confirmResetPassword">确定重置</el-button>
				</div>
			</template>
		</el-dialog>

		<!-- 管理员详情对话框 -->
		<el-dialog title="管理员详情" v-model="detailDialogVisible" width="700px" :before-close="handleDetailClose"
			:destroy-on-close="true">
			<div class="admin-detail-container" v-if="selectedAdmin">
				<!-- 基本信息 -->
				<div class="detail-section">
					<h3 class="section-title">
						<el-icon><User /></el-icon> 基本信息
					</h3>
					<div class="info-grid">
						<div class="info-item">
							<span class="label">用户ID：</span>
							<span class="value">{{ selectedAdmin.id }}</span>
						</div>
						<div class="info-item">
							<span class="label">用户名：</span>
							<span class="value">{{ selectedAdmin.username }}</span>
						</div>
						<div class="info-item">
							<span class="label">真实姓名：</span>
							<span class="value">{{ selectedAdmin.userInfo?.realName || '-' }}</span>
						</div>
						<div class="info-item">
							<span class="label">性别：</span>
							<span class="value">
								{{ selectedAdmin.userInfo?.gender == 1 ? '男' : selectedAdmin.userInfo?.gender == 0 ? '女' : '-' }}
							</span>
						</div>
						<div class="info-item">
							<span class="label">邮箱：</span>
							<span class="value">{{ selectedAdmin.email || '-' }}</span>
						</div>
						<div class="info-item">
							<span class="label">手机号：</span>
							<span class="value">{{ selectedAdmin.phone || '-' }}</span>
						</div>
						<div class="info-item">
							<span class="label">角色：</span>
							<span class="value">
								<el-tag type="danger">管理员</el-tag>
							</span>
						</div>
						<div class="info-item">
							<span class="label">状态：</span>
							<span class="value">
								<el-tag :type="selectedAdmin.status === 1 ? 'success' : 'danger'">
									{{ selectedAdmin.status === 1 ? '启用' : '禁用' }}
								</el-tag>
							</span>
						</div>
					</div>
				</div>

				<!-- 头像信息 -->
				<div class="detail-section">
					<h3 class="section-title">
						<el-icon><Picture /></el-icon> 头像
					</h3>
					<div class="avatar-section">
						<img :src="'http://127.0.0.1:8080/' + (selectedAdmin.userInfo?.avatar || 'default-avatar.png')"
							alt="管理员头像" class="detail-avatar"
							:onerror="`this.src='https://picsum.photos/100/100?random=${selectedAdmin.id}'`">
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
							<span class="value">{{ new Date(selectedAdmin.createTime).toLocaleString('zh-CN') }}</span>
						</div>
						<div class="info-item">
							<span class="label">最后更新：</span>
							<span class="value">{{ new Date(selectedAdmin.updateTime).toLocaleString('zh-CN') }}</span>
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
	</div>
</template>

<script setup>
	import { ref, reactive, onMounted, computed } from 'vue'
	import { ElMessage, ElMessageBox } from 'element-plus'
	import {
		Plus, Delete, Search, RefreshLeft, View, Edit, User, Picture, Setting, Lock, Select, CloseBold
	} from '@element-plus/icons-vue'
	import request from '../api/request.js'

	// 数据相关
	const adminList = ref([])
	const loading = ref(false)
	const total = ref(0)
	const pageSize = ref(10)
	const currentPage = ref(1)

	// 当前登录的管理员ID
	const currentAdminId = ref(null)

	// 批量操作相关
	const adminTable = ref(null)
	const multipleSelection = ref([])
	const batchStatusDialogVisible = ref(false)
	const selectedStatus = ref('启用')

	// 搜索表单
	const searchForm = reactive({
		username: '',
		realName: '',
		email: '',
		phone: '',
		status: null
	})

	// 对话框相关
	const dialogVisible = ref(false)
	const detailDialogVisible = ref(false)
	const dialogTitle = ref('添加管理员')
	const isAdd = ref(false)

	// 重置密码相关
	const resetPasswordDialogVisible = ref(false)
	const resetPasswordForm = reactive({
		userId: null,
		username: '',
		newPassword: '123456'
	})
	const isEdit = ref(false)
	const formRef = ref(null)
	const selectedAdmin = ref(null)

	// 表单数据
	const form = reactive({
		id: '',
		username: '',
		password: '',
		confirmPassword: '',
		email: '',
		phone: '',
		realName: '',
		gender: 2,
		status: 1,
		avatar: ''
	})

	// 计算属性：自动生成密码提示
	const generatedPassword = computed(() => {
		if (isAdd.value && form.username) {
			return form.username + '123456'
		}
		return ''
	})

	// 表单验证规则
	const rules = {
		username: [
			{ required: true, message: '请输入用户名', trigger: 'blur' },
			{ min: 3, max: 20, message: '用户名长度在 3 到 20 个字符', trigger: 'blur' }
		],
		password: [
			{ required: true, message: '请输入密码', trigger: 'blur' },
			{ min: 6, max: 20, message: '密码长度在 6 到 20 个字符', trigger: 'blur' }
		],
		confirmPassword: [
			{
				validator: (rule, value, callback) => {
					if (isAdd.value && value !== form.password) {
						callback(new Error('两次输入密码不一致'))
					} else {
						callback()
					}
				},
				trigger: 'blur'
			}
		],
		email: [
			{ required: true, message: '请输入邮箱', trigger: 'blur' },
			{ type: 'email', message: '请输入正确的邮箱格式', trigger: 'blur' }
		],
		phone: [
			{ required: true, message: '请输入手机号', trigger: 'blur' },
			{ pattern: /^1[3-9]\d{9}$/, message: '请输入正确的手机号格式', trigger: 'blur' }
		]
	}

	// 获取管理员列表数据
	function getData() {
		loading.value = true
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/user/getAdminsByPage',
			params: {
				pageNum: currentPage.value,
				pageSize: pageSize.value
			}
		}).then(res => {
			if (res.data.code === 0) {
				// 过滤掉超级管理员admin
				const allAdmins = res.data.data.list || []
				adminList.value = allAdmins.filter(admin => admin.username !== 'admin')
				total.value = adminList.value.length
			} else {
				ElMessage.error('获取管理员列表失败: ' + res.data.msg)
			}
		}).catch(err => {
			ElMessage.error('获取管理员列表失败')
			console.error("获取管理员列表失败:", err)
		}).finally(() => {
			loading.value = false
		})
	}

	// 搜索管理员
	function searchAdmin() {
		// 检查是否有搜索条件
		const hasCondition =
			searchForm.username ||
			searchForm.realName ||
			searchForm.email ||
			searchForm.phone ||
			searchForm.status !== null

		if (!hasCondition) {
			getData()
			return
		}

		loading.value = true
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/userInfoList'
		}).then(res => {
			let filteredList = res.data.data || []

			// 过滤出管理员（role === 0）且排除超级管理员admin
			filteredList = filteredList.filter(user => user.role === 0 && user.username !== 'admin')

			// 多条件过滤
			if (searchForm.username) {
				filteredList = filteredList.filter(user =>
					user.username && user.username.toLowerCase().includes(searchForm.username.toLowerCase())
				)
			}
			if (searchForm.realName) {
				filteredList = filteredList.filter(user =>
					user.userInfo && user.userInfo.realName && user.userInfo.realName.includes(searchForm.realName)
				)
			}
			if (searchForm.email) {
				filteredList = filteredList.filter(user =>
					user.email && user.email.toLowerCase().includes(searchForm.email.toLowerCase())
				)
			}
			if (searchForm.phone) {
				filteredList = filteredList.filter(user =>
					user.phone && user.phone.includes(searchForm.phone)
				)
			}
			if (searchForm.status !== null) {
				filteredList = filteredList.filter(user =>
					user.status === searchForm.status
				)
			}

			adminList.value = filteredList
			total.value = filteredList.length
		}).catch(err => {
			ElMessage.error('搜索失败')
			console.error(err)
		}).finally(() => {
			loading.value = false
		})
	}

	// 重置搜索
	function resetSearch() {
		searchForm.username = ''
		searchForm.realName = ''
		searchForm.email = ''
		searchForm.phone = ''
		searchForm.status = null
		currentPage.value = 1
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
		dialogTitle.value = '添加管理员'
		isAdd.value = true
		isEdit.value = false
		dialogVisible.value = true
		resetForm()
	}

	// 编辑管理员
	function handleEdit(row) {
		dialogTitle.value = '编辑管理员'
		isAdd.value = false
		isEdit.value = true
		dialogVisible.value = true

		form.id = row.id
		form.username = row.username
		form.password = ''
		form.confirmPassword = ''
		form.email = row.email
		form.phone = row.phone
		form.realName = row.userInfo?.realName || ''
		form.gender = row.userInfo?.gender ?? 2
		form.status = row.status
		form.avatar = row.userInfo?.avatar || ''
	}

	// 查看详情
	function handleDetail(row) {
		selectedAdmin.value = null
		detailDialogVisible.value = true

		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/getUserDetail',
			params: { userId: row.id }
		}).then(res => {
			if (res.data && res.data.data) {
				selectedAdmin.value = res.data.data
			} else {
				selectedAdmin.value = row
			}
		}).catch(err => {
			console.error('获取管理员详情失败:', err)
			selectedAdmin.value = row
		})
	}

	// 关闭详情弹窗
	function handleDetailClose() {
		detailDialogVisible.value = false
		selectedAdmin.value = null
	}

	// 重置表单
	function resetForm() {
		form.id = ''
		form.username = ''
		form.password = ''
		form.confirmPassword = ''
		form.email = ''
		form.phone = ''
		form.realName = ''
		form.gender = 2
		form.status = 1
		form.avatar = ''
		if (formRef.value) {
			formRef.value.resetFields()
		}
	}

	// 关闭对话框
	function handleClose() {
		dialogVisible.value = false
		resetForm()
	}

	// 提交表单
	function submitForm() {
		if (!formRef.value) return

		formRef.value.validate((valid) => {
			if (valid) {
				if (isAdd.value) {
					// 添加管理员（无需密码验证，后端自动生成）
					request({
						method: 'post',
						url: 'http://127.0.0.1:8080/user/addAdmin',
						data: {
							username: form.username,
							email: form.email,
							phone: form.phone,
							role: 0,
							realName: form.realName,
							gender: form.gender,
							avatar: form.avatar
						}
					}).then(res => {
						if (res.data.code === 0) {
							const generatedPwd = res.data.data?.generatedPassword || (form.username + '123456')
							ElMessage.success(`添加管理员成功，初始密码：${generatedPwd}`)
							dialogVisible.value = false
							getData()
						} else {
							ElMessage.error('添加管理员失败: ' + res.data.msg)
						}
					}).catch(err => {
						ElMessage.error('添加管理员失败')
						console.error(err)
					})
				} else {
					// 编辑管理员
					const userParams = {
						id: form.id,
						username: form.username,
						email: form.email,
						phone: form.phone,
						realName: form.realName,
						avatar: form.avatar,
						gender: form.gender
					}

					// 如果密码不为空，则更新密码
					if (form.password) {
						userParams.password = form.password
					}

					request({
						method: 'get',
						url: 'http://127.0.0.1:8080/updateUser',
						params: userParams
					}).then(res => {
						// 更新状态
						return request({
							method: 'get',
							url: 'http://127.0.0.1:8080/updateUserStatus',
							params: {
								id: form.id,
								status: form.status === 1 ? '启用' : '禁用'
							}
						})
					}).then(() => {
						ElMessage.success('更新成功')
						dialogVisible.value = false
						getData()
					}).catch(err => {
						ElMessage.error('更新失败')
						console.error(err)
					})
				}
			}
		})
	}

	// 更新用户信息（真实姓名、性别、头像）
	function updateUserInfo(userId) {
		return request({
			method: 'post',
			url: 'http://127.0.0.1:8080/updateUserInfo',
			data: {
				userId: userId,
				realName: form.realName,
				gender: form.gender,
				avatar: form.avatar
			}
		}).then(res => {
			ElMessage.success('添加管理员成功')
			dialogVisible.value = false
			getData()
		}).catch(err => {
			ElMessage.error('更新用户信息失败')
			console.error(err)
		})
	}

	// 头像上传成功
	function handleAvatarSuccess(response) {
		if (response.code === 0) {
			form.avatar = response.data
			ElMessage.success('头像上传成功')
		}
	}

	// 头像上传前验证
	function beforeAvatarUpload(file) {
		const isJPG = file.type === 'image/jpeg' || file.type === 'image/png'
		const isLt2M = file.size / 1024 / 1024 < 2

		if (!isJPG) {
			ElMessage.error('头像图片只能是 JPG/PNG 格式!')
		}
		if (!isLt2M) {
			ElMessage.error('头像图片大小不能超过 2MB!')
		}
		return isJPG && isLt2M
	}

	// 删除管理员
	function deleteAdmin(id) {
		ElMessageBox.confirm('确定要删除这个管理员吗？', '提示', {
			confirmButtonText: '确定',
			cancelButtonText: '取消',
			type: 'warning'
		}).then(() => {
			request({
				method: 'get',
				url: 'http://127.0.0.1:8080/user/deleteUser',
				params: {
					id: id
				}
			}).then(res => {
				if (res.data.code === 0) {
					ElMessage.success('删除成功')
					getData()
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

	// 重置管理员密码
	function resetPassword(admin) {
		resetPasswordForm.userId = admin.id
		resetPasswordForm.username = admin.username
		resetPasswordForm.newPassword = admin.username + '123456'
		resetPasswordDialogVisible.value = true
	}

	// 确认重置密码
	function confirmResetPassword() {
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/user/resetPassword',
			params: {
				id: resetPasswordForm.userId,
				newPassword: resetPasswordForm.newPassword
			}
		}).then(res => {
			if (res.data.code === 0) {
				ElMessage.success(res.data.msg || '重置密码成功')
				resetPasswordDialogVisible.value = false
			} else {
				ElMessage.error(res.data.msg || '重置密码失败')
			}
		}).catch(err => {
			ElMessage.error('重置密码失败')
			console.error(err)
		})
	}

	// 批量操作相关方法
	function handleSelectionChange(val) {
		multipleSelection.value = val
	}

	function clearSelection() {
		if (adminTable.value) {
			adminTable.value.clearSelection()
		}
		multipleSelection.value = []
	}

	function batchChangeStatus() {
		if (multipleSelection.value.length === 0) {
			ElMessage.warning('请先选择管理员')
			return
		}
		batchStatusDialogVisible.value = true
	}

	function confirmBatchChangeStatus() {
		if (!selectedStatus.value) {
			ElMessage.warning('请选择状态')
			return
		}

		// 过滤掉当前登录的管理员
		const selectedAdmins = multipleSelection.value.filter(admin => admin.id !== currentAdminId.value)
		if (selectedAdmins.length === 0) {
			ElMessage.warning('不能修改自己的状态')
			return
		}

		const userIds = selectedAdmins.map(admin => admin.id).join(',')

		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/batchUpdateUserStatus',
			params: {
				ids: userIds,
				status: selectedStatus.value
			}
		}).then(res => {
			if (res.data && res.data.code === 0) {
				ElMessage.success(res.data.msg || '批量修改状态成功')
				batchStatusDialogVisible.value = false
				clearSelection()
				getData()
			} else {
				ElMessage.error(res.data?.msg || '批量修改状态失败')
			}
		}).catch(err => {
			ElMessage.error('批量修改状态失败：' + (err.message || '网络错误'))
			console.error(err)
		})
	}

	// 批量删除管理员
	function batchDelete() {
		if (multipleSelection.value.length === 0) {
			ElMessage.warning('请先选择要删除的管理员')
			return
		}

		// 过滤掉当前登录的管理员
		const selectedAdmins = multipleSelection.value.filter(admin => admin.id !== currentAdminId.value)
		if (selectedAdmins.length === 0) {
			ElMessage.warning('不能删除自己')
			return
		}

		if (selectedAdmins.length < multipleSelection.value.length) {
			ElMessage.warning('已自动排除当前登录的管理员')
		}

		ElMessageBox.confirm(
			`确定要删除选中的 ${selectedAdmins.length} 个管理员吗？此操作不可恢复！`,
			'批量删除确认',
			{
				confirmButtonText: '确定删除',
				cancelButtonText: '取消',
				type: 'warning',
				dangerouslyUseHTMLString: true
			}
		).then(() => {
			const deletePromises = selectedAdmins.map(admin => {
				return request({
					method: 'get',
					url: 'http://127.0.0.1:8080/user/deleteUser',
					params: { id: admin.id }
				})
			})

			Promise.all(deletePromises)
				.then(() => {
					ElMessage.success('批量删除成功')
					clearSelection()
					getData()
				})
				.catch(err => {
					ElMessage.error('批量删除失败')
					console.error(err)
				})
		}).catch(() => {
			// 用户取消删除
		})
	}

	// 批量重置密码
	function batchResetPassword() {
		if (multipleSelection.value.length === 0) {
			ElMessage.warning('请先选择管理员')
			return
		}

		// 过滤掉当前登录的管理员
		const selectedAdmins = multipleSelection.value.filter(admin => admin.id !== currentAdminId.value)
		if (selectedAdmins.length === 0) {
			ElMessage.warning('不能重置自己的密码')
			return
		}

		if (selectedAdmins.length < multipleSelection.value.length) {
			ElMessage.warning('已自动排除当前登录的管理员')
		}

		ElMessageBox.confirm(
			`确定要将选中的 ${selectedAdmins.length} 个管理员的密码重置为"用户名+123456"格式吗？`,
			'批量重置密码',
			{
				confirmButtonText: '确定',
				cancelButtonText: '取消',
				type: 'warning'
			}
		).then(() => {
			// 为每个管理员生成不同的密码（用户名+123456）
			const resetPromises = selectedAdmins.map(admin => {
				const newPassword = admin.username + '123456'
				return request({
					method: 'get',
					url: 'http://127.0.0.1:8080/user/resetPassword',
					params: {
						id: admin.id,
						newPassword: newPassword
					}
				})
			})

			Promise.all(resetPromises)
				.then(() => {
					ElMessage.success(`成功重置 ${selectedAdmins.length} 个管理员的密码为"用户名+123456"格式`)
					clearSelection()
					getData()
				})
				.catch(err => {
					ElMessage.error('批量重置密码失败')
					console.error(err)
				})
		}).catch(() => {
			// 用户取消操作
		})
	}

	// 组件挂载时获取数据
	onMounted(() => {
		// 获取当前登录用户ID
		const user = JSON.parse(localStorage.getItem('user') || '{}')
		currentAdminId.value = user.id

		getData()
	})
</script>

<style scoped>
	.admin-management-container {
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
		white-space: nowrap;
		color: #606266;
		font-size: 14px;
		font-weight: 500;
	}

	.filter-actions {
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

	.admin-form {
		margin-top: 15px;
	}

	.gender-group {
		display: flex;
		gap: 20px;
		margin-top: 5px;
	}

	.password-tip {
		font-size: 12px;
		color: #909399;
		margin-top: 4px;
	}

	/* 头像上传样式 */
	.avatar-uploader .avatar {
		width: 100px;
		height: 100px;
		display: block;
		border-radius: 50%;
		object-fit: cover;
	}

	.avatar-uploader .el-upload {
		border: 1px dashed #d9d9d9;
		border-radius: 6px;
		cursor: pointer;
		position: relative;
		overflow: hidden;
		transition: all 0.2s;
	}

	.avatar-uploader .el-upload:hover {
		border-color: #409eff;
	}

	.avatar-uploader-icon {
		font-size: 28px;
		color: #8c939d;
		width: 100px;
		height: 100px;
		line-height: 100px;
		text-align: center;
	}

	/* 操作栏样式 */
	.operation-btn-group {
		display: flex;
		align-items: center;
		justify-content: center;
		gap: 8px;
	}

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

	.edit-btn {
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
		color: #409eff;
		background-color: #ecf5ff;
		border-color: #d9ecff;
	}

	.edit-btn:hover {
		background-color: #409eff;
		color: #fff;
		border-color: #409eff;
		transform: translateY(-1px);
		box-shadow: 0 4px 8px rgba(64, 158, 255, 0.2);
	}

	.delete-btn {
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
		background-color: #fe8b82;
		border-color: #fecaca;
	}

	.delete-btn:hover {
		background-color: #ef4444;
		border-color: #ef4444;
		transform: translateY(-1px);
		box-shadow: 0 4px 8px rgba(239, 68, 68, 0.2);
	}

	/* 管理员详情弹窗样式 */
	.admin-detail-container {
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
		.filter-row {
			flex-direction: column;
			align-items: stretch;
		}

		.filter-actions {
			margin-left: 0;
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

	/* 批量状态修改对话框样式 */
	.batch-status-content {
		padding: 10px 0;
	}

	.status-selector {
		display: flex;
		align-items: center;
		gap: 12px;
	}

	.status-selector label {
		font-weight: 500;
		color: #606266;
		white-space: nowrap;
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

		.status-selector {
			flex-direction: column;
			align-items: flex-start;
			gap: 8px;
		}

		.status-selector .el-select {
			width: 100% !important;
		}
	}
</style>
