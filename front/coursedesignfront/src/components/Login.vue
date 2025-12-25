<template>
  <div class="login-container">
    <!-- 背景装饰元素 -->
    <div class="bg-decoration">
      <div class="circle circle-1"></div>
      <div class="circle circle-2"></div>
      <div class="circle circle-3"></div>
    </div>

    <div class="login-box">
      <!-- Logo和标题 -->
      <div class="login-header">
        <div class="logo-wrapper">
          <el-icon class="logo-icon" :size="48"><FirstAidKit /></el-icon>
        </div>
        <h2 class="login-title">中医药知识测试系统</h2>
        <p class="login-subtitle">Traditional Chinese Medicine Knowledge Test</p>
      </div>

      <el-form
        ref="loginFormRef"
        :model="loginForm"
        :rules="loginRules"
        class="login-form"
        @keyup.enter="handleLogin"
      >
        <el-form-item prop="username">
          <el-input
            v-model="loginForm.username"
            placeholder="请输入用户名"
            prefix-icon="User"
            clearable
            size="large"
          />
        </el-form-item>

        <el-form-item prop="password">
          <el-input
            v-model="loginForm.password"
            type="password"
            placeholder="请输入密码"
            prefix-icon="Lock"
            show-password
            size="large"
          />
        </el-form-item>

        <el-form-item prop="role">
          <el-radio-group v-model="loginForm.role" class="role-radio-group">
            <el-radio-button :label="1">
              <el-icon><User /></el-icon>
              <span>用户端</span>
            </el-radio-button>
            <el-radio-button :label="0">
              <el-icon><Monitor /></el-icon>
              <span>管理端</span>
            </el-radio-button>
          </el-radio-group>
        </el-form-item>

        <el-form-item>
          <el-button
            type="success"
            class="login-btn"
            @click="handleLogin"
            :loading="loading"
            size="large"
          >
            <template v-if="!loading">
              <el-icon class="btn-icon"><Right /></el-icon>
              <span>登录</span>
            </template>
            <template v-else>
              登录中...
            </template>
          </el-button>
        </el-form-item>

        <div class="register-link">
          <span>还没有账号？</span>
          <el-button type="text" @click="showRegister = true">
            <el-icon><UserFilled /></el-icon>
            <span>立即注册</span>
          </el-button>
        </div>
      </el-form>
    </div>

    <!-- 底部版权信息 -->
    <div class="login-footer">
      <p class="copyright">
        &copy; {{ currentYear }} 中医药知识测试系统 | Traditional Chinese Medicine Knowledge Test
      </p>
      <p class="version">版本 v2.0.0 | 基于 Vue 3 + Spring Boot 构建</p>
      <div class="footer-links">
        <a href="#" @click.prevent>
          <el-icon><InfoFilled /></el-icon>
          <span>关于系统</span>
        </a>
        <a href="#" @click.prevent>
          <el-icon><Phone /></el-icon>
          <span>联系我们</span>
        </a>
        <a href="#" @click.prevent>
          <el-icon><Document /></el-icon>
          <span>使用帮助</span>
        </a>
      </div>
    </div>

    <!-- 注册对话框 -->
    <el-dialog
      v-model="showRegister"
      title=""
      width="480px"
      :before-close="handleClose"
      class="register-dialog"
      destroy-on-close
    >
      <div class="register-header">
        <el-icon class="header-icon" :size="32"><CirclePlus /></el-icon>
        <h3>用户注册</h3>
        <p>创建您的账号开始学习</p>
      </div>

      <el-form
        ref="registerFormRef"
        :model="registerForm"
        :rules="registerRules"
        label-width="80px"
        class="register-form"
      >
        <el-form-item label="用户名" prop="username">
          <el-input
            v-model="registerForm.username"
            placeholder="请输入用户名"
            prefix-icon="User"
          />
        </el-form-item>

        <el-form-item label="密码" prop="password">
          <el-input
            v-model="registerForm.password"
            type="password"
            placeholder="请输入密码"
            show-password
            prefix-icon="Lock"
          />
        </el-form-item>

        <el-form-item label="确认密码" prop="confirmPassword">
          <el-input
            v-model="registerForm.confirmPassword"
            type="password"
            placeholder="请再次输入密码"
            show-password
            prefix-icon="Lock"
          />
        </el-form-item>

        <el-form-item label="邮箱" prop="email">
          <el-input
            v-model="registerForm.email"
            placeholder="请输入邮箱"
            prefix-icon="Message"
          />
        </el-form-item>

        <el-form-item label="手机号" prop="phone">
          <el-input
            v-model="registerForm.phone"
            placeholder="请输入手机号"
            prefix-icon="Phone"
          />
        </el-form-item>

        <el-form-item label="真实姓名" prop="realName">
          <el-input
            v-model="registerForm.realName"
            placeholder="请输入真实姓名"
            prefix-icon="Avatar"
          />
        </el-form-item>
      </el-form>

      <template #footer>
        <div class="dialog-footer">
          <el-button @click="showRegister = false" size="large">取消</el-button>
          <el-button type="success" @click="handleRegister" size="large">
            <el-icon><Check /></el-icon>
            <span>注册</span>
          </el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive, computed } from 'vue'
import axios from 'axios'
import { ElMessage } from 'element-plus'
import { useRouter } from 'vue-router'
import {
  FirstAidKit,
  User,
  Monitor,
  Right,
  UserFilled,
  CirclePlus,
  Lock,
  Message,
  Phone,
  Avatar,
  Check,
  InfoFilled,
  Document
} from '@element-plus/icons-vue'

const router = useRouter()

// 当前年份
const currentYear = computed(() => new Date().getFullYear())
const loginFormRef = ref()
const registerFormRef = ref()

// 登录表单数据
const loginForm = reactive({
  username: '',
  password: '',
  role: 1 // 默认选择用户端
})

// 注册表单数据
const registerForm = reactive({
  username: '',
  password: '',
  confirmPassword: '',
  email: '',
  phone: '',
  realName: ''
})

// 登录验证规则
const loginRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码长度至少6位', trigger: 'blur' }
  ]
}

// 注册验证规则
const registerRules = {
  username: [
    { required: true, message: '请输入用户名', trigger: 'blur' }
  ],
  password: [
    { required: true, message: '请输入密码', trigger: 'blur' },
    { min: 6, message: '密码长度至少6位', trigger: 'blur' }
  ],
  confirmPassword: [
    { required: true, message: '请确认密码', trigger: 'blur' },
    {
      validator: (rule, value, callback) => {
        if (value !== registerForm.password) {
          callback(new Error('两次输入的密码不一致'))
        } else {
          callback()
        }
      },
      trigger: 'blur'
    }
  ],
  email: [
    { type: 'email', message: '请输入正确的邮箱地址', trigger: 'blur' }
  ],
  phone: [
    { pattern: /^1[3-9]\d{9}$/, message: '请输入正确的手机号', trigger: 'blur' }
  ],
  realName: [
    { required: true, message: '请输入真实姓名', trigger: 'blur' }
  ]
}

const loading = ref(false)
const showRegister = ref(false)

// 修改 src/components/Login.vue 中的登录跳转逻辑
const handleLogin = async () => {
  if (!loginFormRef.value) return

  await loginFormRef.value.validate((valid) => {
    if (valid) {
      loading.value = true

      // 调用后端登录接口
      axios({
        method: 'get',
        url: 'http://127.0.0.1:8080/loginCommit',
        params: {
          username: loginForm.username,
          password: loginForm.password,
          role: loginForm.role
        },
        timeout: 10000 // 设置10秒超时
      }).then(res => {
        loading.value = false
        console.log('登录接口返回数据:', res.data); // 添加调试信息

        if (res.data.code === 0) {
          ElMessage.success('登录成功')

          // 安全地保存用户信息到本地存储
          try {
            // 保存用户基本信息
            const user = res.data.user;
            if (user) {
              localStorage.setItem('user', JSON.stringify(user));
              localStorage.setItem('userId', user.id || '');
              localStorage.setItem('username', loginForm.username);
              localStorage.setItem('userRole', user.role || loginForm.role.toString());

              // 保存JWT令牌
              if (res.data.token) {
                localStorage.setItem('jwtToken', res.data.token);
                console.log('JWT令牌已保存');
              }

              // 安全地处理用户头像信息
              if (user.userInfo && user.userInfo.avatar) {
                localStorage.setItem('userAvatar', user.userInfo.avatar);
                console.log('用户头像已保存:', user.userInfo.avatar);
              }
            }

            console.log('登录成功，用户角色:', loginForm.role.toString());

            // 延迟跳转，确保数据保存完成
            setTimeout(() => {
              // 根据角色跳转到不同页面
              if (loginForm.role === 0) {
                // 管理员跳转到管理端首页
                console.log('跳转到管理员页面');
                router.push('/admin').catch(err => {
                  console.error('路由跳转错误:', err);
                  // 如果管理员页面不存在，跳转到首页
                  router.push('/');
                });
              } else {
                // 普通用户跳转到用户端首页
                console.log('跳转到用户页面');
                router.push('/user').catch(err => {
                  console.error('路由跳转错误:', err);
                  // 如果用户页面不存在，跳转到首页
                  router.push('/');
                });
              }
            }, 500);

          } catch (error) {
            console.error('保存用户信息时出错:', error);
            ElMessage.error('保存用户信息失败，请重新登录');
          }
        } else {
          ElMessage.error(res.data.msg || '登录失败')
        }
      }).catch(err => {
        loading.value = false
        console.error('登录错误:', err)

        // 显示更详细的错误信息
        if (err.response) {
          // 服务器返回了错误响应
          ElMessage.error(`登录失败: ${err.response.data.message || err.response.data.msg || '服务器错误'}`)
        } else if (err.request) {
          // 请求已发出但没有收到响应
          ElMessage.error('网络连接失败，请检查网络连接或服务器是否正常运行')
        } else {
          // 请求配置错误
          ElMessage.error('登录请求失败，请检查网络连接或联系管理员')
        }
      })
    }
  })
}

// 处理注册
const handleRegister = async () => {
  if (!registerFormRef.value) return

  await registerFormRef.value.validate((valid) => {
    if (valid) {
      axios({
        method: 'get',
        url: 'http://127.0.0.1:8080/registerCommit',
        params: {
          username: registerForm.username,
          password: registerForm.password,
          email: registerForm.email,
          phone: registerForm.phone,
          realName: registerForm.realName,
          avatar: '' // 默认头像
        },
        timeout: 10000 // 设置10秒超时
      }).then(res => {
        if (res.data.code === 0) {
          ElMessage.success('注册成功')
          showRegister.value = false
          // 清空注册表单
          Object.keys(registerForm).forEach(key => {
            registerForm[key] = ''
          })
        } else {
          ElMessage.error(res.data.msg || '注册失败')
        }
      }).catch(err => {
        if (err.code === 'ECONNABORTED' || (err.message && err.message.includes('timeout'))) {
          ElMessage.error('请求超时，请检查网络连接')
        } else {
          ElMessage.error('注册失败，请检查网络连接')
        }
        console.error(err)
      })
    }
  })
}

// 关闭注册对话框
const handleClose = (done) => {
  showRegister.value = false
  done()
}
</script>

<style scoped>
/* 登录容器 */
.login-container {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 100vh;
  background: linear-gradient(135deg, #1a3d18 0%, #2d5a27 50%, #3d7a37 100%);
  position: relative;
  overflow: hidden;
}

/* 背景装饰圆圈 */
.bg-decoration {
  position: absolute;
  width: 100%;
  height: 100%;
  overflow: hidden;
  z-index: 0;
}

.circle {
  position: absolute;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.05);
  animation: float 20s infinite ease-in-out;
}

.circle-1 {
  width: 400px;
  height: 400px;
  top: -100px;
  right: -100px;
  animation-delay: 0s;
}

.circle-2 {
  width: 300px;
  height: 300px;
  bottom: -50px;
  left: -50px;
  animation-delay: 5s;
}

.circle-3 {
  width: 200px;
  height: 200px;
  top: 50%;
  left: 10%;
  animation-delay: 10s;
}

@keyframes float {
  0%, 100% {
    transform: translate(0, 0) rotate(0deg);
  }
  33% {
    transform: translate(30px, -30px) rotate(120deg);
  }
  66% {
    transform: translate(-20px, 20px) rotate(240deg);
  }
}

/* 登录框 */
.login-box {
  width: 420px;
  padding: 45px;
  background: rgba(255, 255, 255, 0.95);
  backdrop-filter: blur(20px);
  border-radius: 20px;
  box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
  position: relative;
  z-index: 1;
  animation: slideUp 0.6s ease-out;
}

@keyframes slideUp {
  from {
    opacity: 0;
    transform: translateY(30px);
  }
  to {
    opacity: 1;
    transform: translateY(0);
  }
}

/* 登录头部 */
.login-header {
  text-align: center;
  margin-bottom: 35px;
}

.logo-wrapper {
  display: inline-flex;
  justify-content: center;
  align-items: center;
  width: 80px;
  height: 80px;
  background: linear-gradient(135deg, #22c55e 0%, #16a34a 100%);
  border-radius: 50%;
  margin-bottom: 20px;
  box-shadow: 0 8px 25px rgba(34, 197, 94, 0.4);
}

.logo-icon {
  color: white;
  animation: pulse 2s ease-in-out infinite;
}

@keyframes pulse {
  0%, 100% {
    transform: scale(1);
  }
  50% {
    transform: scale(1.05);
  }
}

.login-title {
  margin: 0 0 8px 0;
  color: #1a3d18;
  font-size: 26px;
  font-weight: 700;
  letter-spacing: 1px;
}

.login-subtitle {
  margin: 0;
  color: #6b7280;
  font-size: 13px;
  font-weight: 400;
  letter-spacing: 0.5px;
}

/* 登录表单 */
.login-form {
  margin-bottom: 10px;
}

.login-form :deep(.el-input__wrapper) {
  border-radius: 12px;
  padding: 8px 15px;
  box-shadow: 0 2px 8px rgba(0, 0, 0, 0.08);
  transition: all 0.3s;
}

.login-form :deep(.el-input__wrapper:hover) {
  box-shadow: 0 4px 12px rgba(34, 197, 94, 0.15);
}

.login-form :deep(.el-input__wrapper.is-focus) {
  box-shadow: 0 4px 12px rgba(34, 197, 94, 0.25);
  border-color: #22c55e;
}

/* 角色选择按钮组 */
.role-radio-group {
  display: flex;
  width: 100%;
}

.role-radio-group :deep(.el-radio-button) {
  flex: 1;
}

.role-radio-group :deep(.el-radio-button__inner) {
  width: 100%;
  border-radius: 12px;
  padding: 12px 20px;
  border: 2px solid #e5e7eb;
  background: white;
  color: #6b7280;
  font-weight: 500;
  transition: all 0.3s;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
}

.role-radio-group :deep(.el-radio-button:first-child .el-radio-button__inner) {
  border-radius: 12px 0 0 12px;
}

.role-radio-group :deep(.el-radio-button:last-child .el-radio-button__inner) {
  border-radius: 0 12px 12px 0;
}

.role-radio-group :deep(.el-radio-button__original-radio:checked + .el-radio-button__inner) {
  background: linear-gradient(135deg, #22c55e 0%, #16a34a 100%);
  border-color: #22c55e;
  color: white;
  box-shadow: 0 4px 12px rgba(34, 197, 94, 0.3);
}

/* 登录按钮 */
.login-btn {
  width: 100%;
  height: 48px;
  font-size: 16px;
  font-weight: 600;
  border-radius: 12px;
  background: linear-gradient(135deg, #22c55e 0%, #16a34a 100%);
  border: none;
  box-shadow: 0 8px 20px rgba(34, 197, 94, 0.3);
  transition: all 0.3s;
}

.login-btn:hover {
  transform: translateY(-2px);
  box-shadow: 0 12px 28px rgba(34, 197, 94, 0.4);
}

.login-btn:active {
  transform: translateY(0);
}

.login-btn .btn-icon {
  margin-right: 8px;
}

/* 注册链接 */
.register-link {
  text-align: center;
  margin-top: 25px;
  color: #6b7280;
  font-size: 14px;
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 8px;
}

.register-link .el-button {
  color: #22c55e;
  font-weight: 600;
  padding: 8px 16px;
}

.register-link .el-button:hover {
  color: #16a34a;
  background: rgba(34, 197, 94, 0.1);
}

/* 注册对话框 */
.register-dialog :deep(.el-dialog) {
  border-radius: 20px;
  overflow: hidden;
}

.register-dialog :deep(.el-dialog__header) {
  padding: 0;
  margin: 0;
}

.register-dialog :deep(.el-dialog__body) {
  padding: 0 30px 20px;
}

.register-dialog :deep(.el-dialog__footer) {
  padding: 20px 30px 30px;
}

.register-header {
  text-align: center;
  padding: 30px 30px 20px;
  background: linear-gradient(135deg, #22c55e 0%, #16a34a 100%);
  margin: -30px -30px 30px;
  color: white;
}

.header-icon {
  color: white;
  margin-bottom: 10px;
}

.register-header h3 {
  margin: 0 0 5px 0;
  font-size: 24px;
  font-weight: 600;
}

.register-header p {
  margin: 0;
  opacity: 0.9;
  font-size: 14px;
}

.register-form :deep(.el-form-item__label) {
  font-weight: 500;
  color: #374151;
}

.register-form :deep(.el-input__wrapper) {
  border-radius: 10px;
}

.dialog-footer {
  text-align: right;
  display: flex;
  justify-content: flex-end;
  gap: 12px;
}

.dialog-footer .el-button {
  padding: 12px 28px;
  border-radius: 10px;
  font-weight: 500;
}

.dialog-footer .el-button--success {
  background: linear-gradient(135deg, #22c55e 0%, #16a34a 100%);
  border: none;
}

/* 底部版权信息 */
.login-footer {
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  text-align: center;
  padding: 25px 20px;
  z-index: 1;
  color: rgba(255, 255, 255, 0.8);
}

.copyright {
  margin: 0 0 8px 0;
  font-size: 14px;
  font-weight: 500;
  letter-spacing: 0.5px;
}

.version {
  margin: 0 0 15px 0;
  font-size: 12px;
  opacity: 0.7;
}

.footer-links {
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 25px;
}

.footer-links a {
  display: flex;
  align-items: center;
  gap: 6px;
  color: rgba(255, 255, 255, 0.8);
  text-decoration: none;
  font-size: 13px;
  transition: all 0.3s;
  padding: 6px 12px;
  border-radius: 8px;
}

.footer-links a:hover {
  color: white;
  background: rgba(255, 255, 255, 0.1);
  transform: translateY(-2px);
}

.footer-links .el-icon {
  font-size: 16px;
}

/* 响应式设计 */
@media (max-width: 768px) {
  .login-box {
    width: 90%;
    padding: 30px 20px;
  }

  .circle {
    display: none;
  }

  .login-title {
    font-size: 22px;
  }

  .role-radio-group :deep(.el-radio-button__inner) {
    padding: 10px 15px;
    font-size: 14px;
  }
}

@media (max-width: 576px) {
  .login-box {
    width: 95%;
    padding: 25px 15px;
  }

  .logo-wrapper {
    width: 60px;
    height: 60px;
  }

  .logo-icon {
    font-size: 32px !important;
  }

  .login-title {
    font-size: 20px;
  }

  .login-subtitle {
    font-size: 12px;
  }

  .register-dialog :deep(.el-dialog) {
    width: 95% !important;
  }

  .login-footer {
    padding: 20px 15px;
  }

  .copyright {
    font-size: 12px;
  }

  .version {
    font-size: 11px;
  }

  .footer-links {
    gap: 15px;
    flex-wrap: wrap;
  }

  .footer-links a {
    font-size: 12px;
    padding: 5px 10px;
  }
}
</style>
