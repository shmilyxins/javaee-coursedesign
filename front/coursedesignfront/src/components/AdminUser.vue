<template>
	<div class="user-management-container">
		<h1 class="page-title">用户管理</h1>
		<el-card class="main-card">
			<!-- 筛选搜索区域 -->
			<div class="filter-section">
				<!-- 第一行：用户名、真实姓名、邮箱 -->
				<div class="filter-row">
					<div class="filter-item">
						<label class="filter-label">用户名：</label>
						<el-input
							v-model="searchForm.username"
							placeholder="请输入用户名"
							clearable
							style="width: 130px;"
							@keyup.enter="searchUser"
						/>
					</div>
					<div class="filter-item">
						<label class="filter-label">真实姓名：</label>
						<el-input
							v-model="searchForm.realName"
							placeholder="请输入真实姓名"
							clearable
							style="width: 120px;"
							@keyup.enter="searchUser"
						/>
					</div>
					<div class="filter-item">
						<label class="filter-label">邮箱：</label>
						<el-input
							v-model="searchForm.email"
							placeholder="请输入邮箱"
							clearable
							style="width: 150px;"
							@keyup.enter="searchUser"
						/>
					</div>
				</div>
				<!-- 第二行：手机号、状态、搜索按钮等 -->
				<div class="filter-row">
					<div class="filter-item">
						<label class="filter-label">手机号：</label>
						<el-input
							v-model="searchForm.phone"
							placeholder="请输入手机号"
							clearable
							style="width: 130px;"
							@keyup.enter="searchUser"
						/>
					</div>
					<div class="filter-item">
						<label class="filter-label">状态：</label>
						<el-select
							v-model="searchForm.status"
							placeholder="全部"
							clearable
							style="width: 90px;"
						>
							<el-option label="启用" :value="1" />
							<el-option label="禁用" :value="0" />
						</el-select>
					</div>
					<div class="filter-item filter-actions">
						<el-button type="primary" @click="searchUser">
							<el-icon><Search /></el-icon> 搜索
						</el-button>
						<el-button @click="resetSearch" class="reset-btn">
							<el-icon><RefreshLeft /></el-icon> 重置
						</el-button>
						<el-button type="success" @click="addUser" class="add-btn">
							<el-icon><Plus /></el-icon> 增加用户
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
			<div class="batch-operations" v-if="multipleSelection.length > 0">
				<div class="batch-info">
					<el-icon><Select /></el-icon>
					<span class="selected-count">已选择 {{ multipleSelection.length }} 个用户</span>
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
						:title="`将对 ${multipleSelection.length} 个用户进行状态修改`"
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

			<!-- 导入对话框 -->
			<el-dialog
				v-model="importDialogVisible"
				title="导入用户数据"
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
								<p>Excel文件需包含以下列（按顺序）：</p>
								<p>用户名、密码、邮箱、手机号、真实姓名、性别(1男/0女/2其他)、状态(1启用/0禁用)</p>
							</el-alert>
							<el-upload
								ref="uploadRef"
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
								<p>JSON文件格式：用户对象数组，包含字段：username, password, email, phone, realName, gender, status</p>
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
					<p>确定要重置用户 <strong>{{ resetPasswordForm.username }}</strong> 的密码吗？</p>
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
					<el-form-item label="密码" v-if="isAdd">
						<el-input v-model="generatedPassword" readonly disabled />
						<div class="password-tip">初始密码自动生成为：用户名+123456</div>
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
					<el-form-item label="状态" v-if="!isAdd">
						<el-select v-model="form.status" placeholder="请选择状态" style="width: 100%">
							<el-option label="启用" :value="1"></el-option>
							<el-option label="禁用" :value="0"></el-option>
						</el-select>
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
							<div class="info-item">
								<span class="label">状态：</span>
								<span class="value">
									<el-tag :type="selectedUser.status === 1 ? 'success' : 'danger'">
										{{ selectedUser.status === 1 ? '启用' : '禁用' }}
									</el-tag>
								</span>
							</div>
							<div class="info-item">
								<span class="label">角色：</span>
								<span class="value">
									<el-tag :type="selectedUser.role === 0 ? 'warning' : 'primary'">
										{{ selectedUser.role === 0 ? '管理员' : '普通用户' }}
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
				ref="userTable"
				:data="userInfoList"
				border
				:cell-style="{ padding: '12px' }"
				style="width: 100%"
				:header-cell-style="{ backgroundColor: '#f5f7fa', fontWeight: 'bold' }"
				empty-text="暂无数据"
				v-loading="loading"
				@selection-change="handleSelectionChange"
			>
				<el-table-column type="selection" width="55" align="center" />
				<el-table-column label="ID" prop="id" align="center" width="100" />
				<el-table-column label="用户名" prop="username" align="center" width="120"/>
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
				
				<el-table-column label="真实姓名" prop="userInfo.realName" align="center" width="120"/>
				<el-table-column label="性别" prop="userInfo.gender" align="center" width="80">
					<template #default="scope">
						{{scope.row.userInfo.gender == 1 ? '男':scope.row.userInfo.gender == 0 ?'女':'其他'}}
					</template>
				</el-table-column>
				<el-table-column label="邮箱" prop="email" align="center" width="140"/>
				<el-table-column label="手机号" prop="phone" align="center" width="140"/>
				<el-table-column label="状态" align="center" width="100">
					<template #default="scope">
						<el-tag :type="scope.row.status === 1 ? 'success' : 'danger'">
							{{ scope.row.status === 1 ? '启用' : '禁用' }}
						</el-tag>
					</template>
				</el-table-column>
				<el-table-column label="注册时间" align="center" width="140">
					<template #default="scope">
						{{new Date(scope.row.createTime).toLocaleString('zh-CN')}}
					</template>
				</el-table-column>
				<el-table-column label="更新时间" align="center" width="140">
					<template #default="scope">
						{{new Date(scope.row.updateTime).toLocaleString('zh-CN')}}
					</template>
				</el-table-column>
				<!-- 优化后的操作栏 -->
				<el-table-column label="操作" align="center" width="420" fixed="right">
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
								type="warning"
								@click="resetPassword(scope.row)"
								class="reset-btn"
							>
								<el-icon><Lock /></el-icon> 重置密码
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
		reactive,
		computed
	} from 'vue'
	import request from '../api/request.js'
	import * as XLSX from 'xlsx'
	import {
		Edit,
		Delete,
		UploadFilled,
		Search,
		RefreshLeft,
		Plus,
		View,
		User,
		Picture,
		Setting,
		Close,
		Select,
		CloseBold,
		Download,
		Upload,
		ArrowDown,
		Document,
		Lock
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
		gender: '',
		status: 1
	})
	const isAdd = ref(false)

	// 计算属性：自动生成密码提示
	const generatedPassword = computed(() => {
		if (isAdd.value && form.username) {
			return form.username + '123456'
		}
		return ''
	})

	// 详情弹窗相关
	const detailDialogVisible = ref(false)
	const selectedUser = ref(null)
	const detailLoading = ref(false)

	// 批量操作相关
	const userTable = ref(null)
	const multipleSelection = ref([])
	const batchStatusDialogVisible = ref(false)
	const selectedStatus = ref('启用')

	// 重置密码相关
	const resetPasswordDialogVisible = ref(false)
	const resetPasswordForm = reactive({
		userId: null,
		username: '',
		newPassword: '123456'
	})

	// 导入/导出相关
	const importDialogVisible = ref(false)
	const importType = ref('excel')
	const importing = ref(false)
	const excelFileName = ref('')
	const jsonFileName = ref('')
	const excelFile = ref(null)
	const jsonFile = ref(null)

	// 获取所有用户数据（用于导出）
	async function getAllUsers() {
		try {
			const res = await request({
				method: 'get',
				url: 'http://127.0.0.1:8080/userInfoList'
			})
			return res.data.data || []
		} catch (err) {
			ElMessage.error('获取用户数据失败')
			console.error(err)
			return []
		}
	}

	// 导出功能
	async function handleExport(format) {
		try {
			const users = await getAllUsers()
			if (users.length === 0) {
				ElMessage.warning('暂无数据可导出')
				return
			}

			if (format === 'excel') {
				exportToExcel(users)
			} else if (format === 'json') {
				exportToJson(users)
			}
		} catch (err) {
			ElMessage.error('导出失败')
			console.error(err)
		}
	}

	// 导出为Excel
	function exportToExcel(users) {
		// 准备Excel数据
		const excelData = users.map((user, index) => ({
			'序号': index + 1,
			'用户名': user.username || '',
			'密码': '', // 不导出密码
			'邮箱': user.email || '',
			'手机号': user.phone || '',
			'真实姓名': user.userInfo?.realName || '',
			'性别': user.userInfo?.gender == 1 ? '男' : user.userInfo?.gender == 0 ? '女' : '其他',
			'状态': user.status === 1 ? '启用' : '禁用'
		}))

		// 创建工作表
		const ws = XLSX.utils.json_to_sheet(excelData)
		ws['!cols'] = [
			{ wch: 8 },  // 序号
			{ wch: 15 }, // 用户名
			{ wch: 15 }, // 密码
			{ wch: 20 }, // 邮箱
			{ wch: 15 }, // 手机号
			{ wch: 15 }, // 真实姓名
			{ wch: 8 },  // 性别
			{ wch: 8 }   // 状态
		]

		// 创建工作簿
		const wb = XLSX.utils.book_new()
		XLSX.utils.book_append_sheet(wb, ws, '用户列表')

		// 生成文件名
		const fileName = `用户列表_${new Date().getTime()}.xlsx`

		// 导出文件
		XLSX.writeFile(wb, fileName)
		ElMessage.success(`成功导出 ${users.length} 条用户数据`)
	}

	// 导出为JSON
	function exportToJson(users) {
		const jsonData = users.map(user => ({
			username: user.username,
			email: user.email,
			phone: user.phone,
			realName: user.userInfo?.realName || '',
			gender: user.userInfo?.gender || 2,
			status: user.status || 1
		}))

		const jsonStr = JSON.stringify(jsonData, null, 2)
		const blob = new Blob([jsonStr], { type: 'application/json' })
		const url = URL.createObjectURL(blob)
		const a = document.createElement('a')
		a.href = url
		a.download = `用户列表_${new Date().getTime()}.json`
		a.click()
		URL.revokeObjectURL(url)
		ElMessage.success(`成功导出 ${users.length} 条用户数据`)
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
					// 映射Excel列到后端字段
					const userData = {
						username: row['用户名'],
						password: row['密码'] || '123456', // 默认密码
						email: row['邮箱'],
						phone: row['手机号'],
						realName: row['真实姓名'],
						gender: row['性别'] === '男' ? 1 : row['性别'] === '女' ? 0 : 2,
						status: row['状态'] === '启用' ? 1 : 0
					}

					if (!userData.username) {
						failCount++
						continue
					}

					await request({
						method: 'get',
						url: 'http://127.0.0.1:8080/registerCommit',
						params: userData
					})
					successCount++
				} catch (err) {
					failCount++
					console.error('导入用户失败:', err)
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

			for (const user of data) {
				try {
					const userData = {
						username: user.username,
						password: user.password || '123456',
						email: user.email,
						phone: user.phone,
						realName: user.realName,
						gender: user.gender || 2,
						status: user.status || 1
					}

					if (!userData.username) {
						failCount++
						continue
					}

					await request({
						method: 'get',
						url: 'http://127.0.0.1:8080/registerCommit',
						params: userData
					})
					successCount++
				} catch (err) {
					failCount++
					console.error('导入用户失败:', err)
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

	function addUser() {
		isAdd.value = true
		dialogVisible.value = true
		// 重置表单
		Object.keys(form).forEach(key => {
			form[key] = key === 'status' ? 1 : '' // 状态默认设为启用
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
		form.status = row.status !== undefined ? row.status : 1
	}

	// 保存用户信息
	function updateUser() {
		if (!form.username) {
			ElMessage.warning('请输入用户名')
			return
		}

		if (isAdd.value) {
			// 新增用户（无需密码验证，后端自动生成）
			request({
				method: 'get',
				url: 'http://127.0.0.1:8080/registerCommit',
				params: form
			}).then(res => {
				const generatedPwd = res.data.data?.generatedPassword || (form.username + '123456')
				ElMessage.success(`添加成功，初始密码：${generatedPwd}`)
				dialogVisible.value = false
				getData()
			}).catch(err => {
				ElMessage.error('添加失败')
				console.error(err)
			})
		} else {
			// 编辑用户，先更新基本信息，再更新状态
			const userFormData = { ...form }
			delete userFormData.status // 移除状态字段，因为updateUser接口不支持

			request({
				method: 'get',
				url: 'http://127.0.0.1:8080/updateUser',
				params: userFormData
			}).then(res => {
				// 如果状态发生变化，单独更新状态
				if (form.status !== undefined) {
					return request({
						method: 'get',
						url: 'http://127.0.0.1:8080/updateUserStatus',
						params: {
							id: form.id,
							status: form.status === 1 ? '启用' : '禁用'
						}
					})
				}
				return Promise.resolve()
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

	// 上传成功回调
	function handleSuccess(response, file, filelist) {
		console.log(response)
		form.avatar = response.data
		ElMessage.success('上传成功')
	}
	
	// 搜索功能
	// 多条件搜索表单
	const searchForm = reactive({
		username: '',
		realName: '',
		email: '',
		phone: '',
		status: null
	})

	// 多条件搜索
	function searchUser() {
		// 检查是否有搜索条件
		const hasCondition =
			searchForm.username ||
			searchForm.realName ||
			searchForm.email ||
			searchForm.phone ||
			searchForm.status !== null

		// 如果没有任何搜索条件，加载所有数据
		if (!hasCondition) {
			getData()
			return
		}

		loading.value = true

		// 获取全部数据后在前端进行多条件过滤
		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/userInfoList'
		}).then(res => {
			let filteredList = res.data.data || []

			// 前端多条件过滤（所有条件都是AND关系）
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

			userInfoList.value = filteredList
			total.value = filteredList.length
		}).catch(err => {
			ElMessage.error('搜索失败')
			console.error(err)
		}).finally(() => {
			loading.value = false
		})
	}

	function resetSearch() {
		searchForm.username = ''
		searchForm.realName = ''
		searchForm.email = ''
		searchForm.phone = ''
		searchForm.status = null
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

	// 批量操作相关方法
	function handleSelectionChange(val) {
		multipleSelection.value = val
	}

	function clearSelection() {
		if (userTable.value) {
			userTable.value.clearSelection()
		}
		multipleSelection.value = []
	}

	function batchChangeStatus() {
		if (multipleSelection.value.length === 0) {
			ElMessage.warning('请先选择用户')
			return
		}
		batchStatusDialogVisible.value = true
	}

	function confirmBatchChangeStatus() {
		if (!selectedStatus.value) {
			ElMessage.warning('请选择状态')
			return
		}

		const userIds = multipleSelection.value.map(user => user.id).join(',')

		request({
			method: 'get',
			url: 'http://127.0.0.1:8080/batchUpdateUserStatus',
			params: {
				ids: userIds,
				status: selectedStatus.value
			}
		}).then(res => {
			// 检查后端返回的状态码
			if (res.data && res.data.code === 0) {
				ElMessage.success(res.data.msg || '批量修改状态成功')
				batchStatusDialogVisible.value = false
				clearSelection()
				getData()
			} else {
				// 后端返回了错误状态
				ElMessage.error(res.data?.msg || '批量修改状态失败')
			}
		}).catch(err => {
			// 网络错误或其他异常
			ElMessage.error('批量修改状态失败：' + (err.message || '网络错误'))
			console.error(err)
		})
	}

	// 批量删除用户
	function batchDelete() {
		if (multipleSelection.value.length === 0) {
			ElMessage.warning('请先选择要删除的用户')
			return
		}

		ElMessageBox.confirm(
			`确定要删除选中的 ${multipleSelection.value.length} 个用户吗？此操作不可恢复！`,
			'批量删除确认',
			{
				confirmButtonText: '确定删除',
				cancelButtonText: '取消',
				type: 'warning',
				dangerouslyUseHTMLString: true
			}
		).then(() => {
			const deletePromises = multipleSelection.value.map(user => {
				return request({
					method: 'get',
					url: 'http://127.0.0.1:8080/deleteUserById',
					params: { id: user.id }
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

	// 重置单个用户密码
	function resetPassword(user) {
		resetPasswordForm.userId = user.id
		resetPasswordForm.username = user.username
		resetPasswordForm.newPassword = user.username + '123456'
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

	// 批量重置密码
	function batchResetPassword() {
		if (multipleSelection.value.length === 0) {
			ElMessage.warning('请先选择用户')
			return
		}

		ElMessageBox.confirm(
			`确定要将选中的 ${multipleSelection.value.length} 个用户的密码重置为"用户名+123456"格式吗？`,
			'批量重置密码',
			{
				confirmButtonText: '确定',
				cancelButtonText: '取消',
				type: 'warning'
			}
		).then(() => {
			// 为每个用户生成不同的密码（用户名+123456）
			const resetPromises = multipleSelection.value.map(user => {
				const newPassword = user.username + '123456'
				return request({
					method: 'get',
					url: 'http://127.0.0.1:8080/user/resetPassword',
					params: {
						id: user.id,
						newPassword: newPassword
					}
				})
			})

			Promise.all(resetPromises)
				.then(() => {
					ElMessage.success(`成功重置 ${multipleSelection.value.length} 个用户的密码为"用户名+123456"格式`)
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
  white-space: nowrap;
  color: #606266;
  font-size: 14px;
}

.filter-actions {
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

.password-tip {
  margin-top: 5px;
  font-size: 12px;
  color: #909399;
  line-height: 1.5;
}

.gender-group {
  display: flex;
  gap: 20px;
  margin-top: 5px;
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

/* 状态标签样式优化 */
.el-tag {
  font-weight: 500;
  border-radius: 4px;
  padding: 4px 12px;
}

/* 表格选择框样式优化 */
.el-table .el-table-column--selection .cell {
  padding-left: 8px;
  padding-right: 8px;
}


/* 固定列样式 */
.el-table__fixed-right {
  height: 100% !important;
  box-shadow: -5px 0 10px rgba(0, 0, 0, 0.1);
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

	/* 移动端确保操作栏可见 */
	.el-table__fixed-right {
		position: sticky !important;
		right: 0;
		z-index: 10;
	}

	.edit-btn, .delete-btn, .detail-btn {
		flex: 1;
		min-width: 60px;
		padding: 5px 8px;
		font-size: 12px;
	}
}
</style>