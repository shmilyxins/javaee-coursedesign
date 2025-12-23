<template>
  <div class="user-profile-container">
    <el-card class="profile-card">
      <template #header>
        <div class="card-header">
          <div class="header-left">
            <el-button @click="goBack" :icon="ArrowLeft" circle class="back-btn" />
            <div class="header-title">
              <el-icon><User /></el-icon>
              <span>个人资料</span>
            </div>
          </div>
        </div>
      </template>

      <div class="profile-content">
        <!-- 头像区域 -->
        <div class="avatar-section">
          <el-avatar :size="120" :src="avatarUrl" class="profile-avatar">
            <el-icon><UserFilled /></el-icon>
          </el-avatar>
          <el-upload
            class="avatar-uploader"
            :action="uploadUrl"
            :show-file-list="false"
            :on-success="handleAvatarSuccess"
            :before-upload="beforeAvatarUpload"
            :headers="uploadHeaders"
            name="file"
          >
            <el-button type="primary" size="small" class="upload-btn">
              <el-icon><Upload /></el-icon>
              更换头像
            </el-button>
          </el-upload>
        </div>

        <!-- 基本信息表单 -->
        <el-form
          ref="profileFormRef"
          :model="profileForm"
          :rules="profileRules"
          label-width="100px"
          class="profile-form"
        >
          <el-form-item label="用户名">
            <el-input v-model="profileForm.username" disabled />
          </el-form-item>

          <el-form-item label="真实姓名" prop="realName">
            <el-input v-model="profileForm.realName" placeholder="请输入真实姓名" />
          </el-form-item>

          <el-form-item label="邮箱" prop="email">
            <el-input v-model="profileForm.email" placeholder="请输入邮箱" />
          </el-form-item>

          <el-form-item label="手机号" prop="phone">
            <el-input v-model="profileForm.phone" placeholder="请输入手机号" />
          </el-form-item>

          <el-form-item label="性别">
            <el-radio-group v-model="profileForm.gender">
              <el-radio :label="0">保密</el-radio>
              <el-radio :label="1">男</el-radio>
              <el-radio :label="2">女</el-radio>
            </el-radio-group>
          </el-form-item>

          <el-form-item>
            <el-button type="primary" @click="handleSaveProfile" :loading="saving">
              <el-icon><Check /></el-icon>
              保存信息
            </el-button>
            <el-button @click="handleReset">
              <el-icon><RefreshLeft /></el-icon>
              重置
            </el-button>
          </el-form-item>
        </el-form>
      </div>
    </el-card>

    <!-- 修改密码卡片 -->
    <el-card class="password-card">
      <template #header>
        <div class="card-header">
          <el-icon><Lock /></el-icon>
          <span>修改密码</span>
        </div>
      </template>

      <el-form
        ref="passwordFormRef"
        :model="passwordForm"
        :rules="passwordRules"
        label-width="100px"
        class="password-form"
      >
        <el-form-item label="当前密码" prop="oldPassword">
          <el-input
            v-model="passwordForm.oldPassword"
            type="password"
            placeholder="请输入当前密码"
            show-password
          />
        </el-form-item>

        <el-form-item label="新密码" prop="newPassword">
          <el-input
            v-model="passwordForm.newPassword"
            type="password"
            placeholder="请输入新密码（6-20位）"
            show-password
          />
        </el-form-item>

        <el-form-item label="确认密码" prop="confirmPassword">
          <el-input
            v-model="passwordForm.confirmPassword"
            type="password"
            placeholder="请再次输入新密码"
            show-password
          />
        </el-form-item>

        <el-form-item>
          <el-button type="primary" @click="handleChangePassword" :loading="changingPassword">
            <el-icon><Check /></el-icon>
            修改密码
          </el-button>
          <el-button @click="handleResetPassword">
            <el-icon><RefreshLeft /></el-icon>
            重置
          </el-button>
        </el-form-item>
      </el-form>
    </el-card>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { ElMessage } from 'element-plus'
import {
  User, UserFilled, Upload, Check, RefreshLeft, Lock, ArrowLeft
} from '@element-plus/icons-vue'
import request from '../api/request'

const router = useRouter()

// 返回上一页
const goBack = () => {
  router.back()
}

const uploadUrl = ref('http://127.0.0.1:8080/uploadCommit')

// 表单引用
const profileFormRef = ref(null)
const passwordFormRef = ref(null)

// 加载状态
const saving = ref(false)
const changingPassword = ref(false)

// 个人信息表单
const profileForm = ref({
  id: null,
  username: '',
  realName: '',
  email: '',
  phone: '',
  gender: 0,
  avatar: ''
})

// 密码表单
const passwordForm = ref({
  oldPassword: '',
  newPassword: '',
  confirmPassword: ''
})

// 头像URL
const avatarUrl = computed(() => {
  if (profileForm.value.avatar) {
    return profileForm.value.avatar.startsWith('http')
      ? profileForm.value.avatar
      : `http://127.0.0.1:8080/${profileForm.value.avatar}`
  }
  return ''
})

// 上传组件的请求头（包含JWT令牌）
const uploadHeaders = computed(() => {
  const token = localStorage.getItem('jwtToken')
  return token ? { Authorization: `Bearer ${token}` } : {}
})

// 个人信息表单验证规则
const profileRules = {
  email: [
    { type: 'email', message: '请输入正确的邮箱格式', trigger: 'blur' }
  ],
  phone: [
    { pattern: /^1[3-9]\d{9}$/, message: '请输入正确的手机号格式', trigger: 'blur' }
  ]
}

// 密码表单验证规则
const validateConfirmPassword = (rule, value, callback) => {
  if (value === '') {
    callback(new Error('请再次输入新密码'))
  } else if (value !== passwordForm.value.newPassword) {
    callback(new Error('两次输入的密码不一致'))
  } else {
    callback()
  }
}

const passwordRules = {
  oldPassword: [
    { required: true, message: '请输入当前密码', trigger: 'blur' }
  ],
  newPassword: [
    { required: true, message: '请输入新密码', trigger: 'blur' },
    { min: 6, max: 20, message: '密码长度应为6-20位', trigger: 'blur' }
  ],
  confirmPassword: [
    { required: true, validator: validateConfirmPassword, trigger: 'blur' }
  ]
}

// 加载用户信息
const loadUserInfo = async () => {
  try {
    const userId = localStorage.getItem('userId')
    if (!userId) {
      ElMessage.error('未找到用户信息')
      return
    }

    const response = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/getUserDetail',
      params: { userId }
    })

    if (response.data && response.data.code === 0 && response.data.data) {
      const user = response.data.data
      profileForm.value = {
        id: user.id,
        username: user.username || '',
        realName: user.userInfo?.realName || '',
        email: user.email || '',
        phone: user.phone || '',
        gender: user.userInfo?.gender || 0,
        avatar: user.userInfo?.avatar || ''
      }
    } else {
      ElMessage.error('获取用户信息失败')
    }
  } catch (error) {
    console.error('加载用户信息失败:', error)
    ElMessage.error('加载用户信息失败')
  }
}

// 保存个人信息
const handleSaveProfile = async () => {
  try {
    await profileFormRef.value.validate()
    saving.value = true

    const response = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/updateUser',
      params: {
        id: profileForm.value.id,
        username: profileForm.value.username,
        password: '', // 不修改密码
        email: profileForm.value.email,
        phone: profileForm.value.phone,
        realName: profileForm.value.realName,
        avatar: profileForm.value.avatar,
        gender: profileForm.value.gender
      }
    })

    // 检查响应状态（成功时code为0，或没有code表示成功）
    if (response.data && (response.data.code === 0 || response.data.code === undefined)) {
      ElMessage.success('个人信息保存成功')

      // 更新本地存储的头像
      if (profileForm.value.avatar) {
        localStorage.setItem('userAvatar', profileForm.value.avatar)
        // 发送自定义事件，通知Top.vue更新头像
        window.dispatchEvent(new Event('userAvatarUpdated'))
      }
    } else {
      ElMessage.error(response.data?.msg || '保存失败')
    }
  } catch (error) {
    if (error !== false) { // 排除表单验证失败
      console.error('保存个人信息失败:', error)
      ElMessage.error('保存个人信息失败')
    }
  } finally {
    saving.value = false
  }
}

// 重置个人信息表单
const handleReset = () => {
  loadUserInfo()
}

// 头像上传成功回调
const handleAvatarSuccess = (response) => {
  console.log('头像上传响应:', response)
  // 后端返回 code: 0 表示成功
  if (response.code === 0 || response.code === undefined) {
    profileForm.value.avatar = response.data
    ElMessage.success('头像上传成功，请点击"保存信息"按钮保存')
  } else {
    ElMessage.error(response.msg || '头像上传失败')
  }
}

// 头像上传前验证
const beforeAvatarUpload = (file) => {
  const isJPG = file.type === 'image/jpeg' || file.type === 'image/png' || file.type === 'image/jpg'
  const isLt2M = file.size / 1024 / 1024 < 2

  if (!isJPG) {
    ElMessage.error('头像图片只能是 JPG/PNG 格式!')
    return false
  }
  if (!isLt2M) {
    ElMessage.error('头像图片大小不能超过 2MB!')
    return false
  }
  return true
}

// 修改密码
const handleChangePassword = async () => {
  try {
    await passwordFormRef.value.validate()
    changingPassword.value = true

    // 第一步：验证当前密码是否正确
    const verifyResponse = await request({
      method: 'post',
      url: 'http://127.0.0.1:8080/loginCommit',
      params: {
        username: profileForm.value.username,
        password: passwordForm.value.oldPassword,
        role: localStorage.getItem('userRole')
      },
      headers: {
        'Content-Type': 'application/x-www-form-urlencoded'
      }
    })

    console.log('密码验证响应:', verifyResponse.data)

    // 检查密码验证是否成功
    if (!verifyResponse.data || (verifyResponse.data.code !== 0 && verifyResponse.data.code !== undefined)) {
      ElMessage.error('当前密码错误，请重新输入')
      passwordFormRef.value.validateField('oldPassword')
      changingPassword.value = false
      return
    }

    // 第二步：密码验证通过，修改密码
    const response = await request({
      method: 'get',
      url: 'http://127.0.0.1:8080/updateUser',
      params: {
        id: profileForm.value.id,
        username: profileForm.value.username,
        password: passwordForm.value.newPassword,
        email: profileForm.value.email,
        phone: profileForm.value.phone,
        realName: profileForm.value.realName,
        avatar: profileForm.value.avatar,
        gender: profileForm.value.gender
      }
    })

    console.log('修改密码响应:', response.data)

    // 检查响应状态（成功时code为0，或没有code表示成功）
    if (response.data && (response.data.code === 0 || response.data.code === undefined)) {
      ElMessage.success('密码修改成功，请重新登录')
      // 清空密码表单
      handleResetPassword()

      // 延迟后退出登录
      setTimeout(() => {
        // 清除所有本地存储
        localStorage.clear()
        // 跳转到登录页
        window.location.href = '#/login'
        // 刷新页面
        window.location.reload()
      }, 1500)
    } else {
      ElMessage.error(response.data?.msg || '密码修改失败')
    }
  } catch (error) {
    if (error !== false) { // 排除表单验证失败
      console.error('修改密码失败:', error)
      // 检查是否是密码验证失败的错误
      if (error.response && error.response.status === 401) {
        ElMessage.error('当前密码错误，请重新输入')
        passwordFormRef.value.validateField('oldPassword')
      } else {
        ElMessage.error('修改密码失败')
      }
    }
  } finally {
    changingPassword.value = false
  }
}

// 重置密码表单
const handleResetPassword = () => {
  passwordForm.value = {
    oldPassword: '',
    newPassword: '',
    confirmPassword: ''
  }
  passwordFormRef.value?.clearValidate()
}

onMounted(() => {
  loadUserInfo()
})
</script>

<style scoped>
.user-profile-container {
  padding: 20px;
  max-width: 800px;
  margin: 0 auto;
}

.profile-card,
.password-card {
  margin-bottom: 20px;
  border-radius: 8px;
  box-shadow: 0 2px 12px rgba(0, 0, 0, 0.1);
}

.card-header {
  display: flex;
  align-items: center;
}

.header-left {
  display: flex;
  align-items: center;
  gap: 12px;
}

.back-btn {
  border: none;
  background: transparent;
  color: #606266;
  transition: all 0.3s;
}

.back-btn:hover {
  background-color: #f5f7fa;
  color: #409eff;
}

.header-title {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 16px;
  font-weight: 600;
}

.profile-content {
  display: flex;
  gap: 30px;
}

.avatar-section {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 15px;
  padding-right: 30px;
  border-right: 1px solid #ebeef5;
}

.profile-avatar {
  border: 3px solid #409eff;
  background-color: #f0f9ff;
}

.upload-btn {
  width: 100px;
}

.profile-form {
  flex: 1;
}

.password-form {
  max-width: 500px;
}
</style>
