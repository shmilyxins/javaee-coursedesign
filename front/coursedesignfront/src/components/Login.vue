<template>
  <div class="login-container">
    <div class="login-box">
      <h2 class="login-title">中医药知识测试系统</h2>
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
          />
        </el-form-item>
        
        <el-form-item prop="password">
          <el-input 
            v-model="loginForm.password" 
            type="password" 
            placeholder="请输入密码" 
            prefix-icon="Lock"
            show-password
          />
        </el-form-item>
        
        <el-form-item prop="role">
          <el-radio-group v-model="loginForm.role" class="role-radio-group">
            <el-radio :label="1" border>用户端</el-radio>
            <el-radio :label="0" border>管理端</el-radio>
          </el-radio-group>
        </el-form-item>
        
        <el-form-item>
          <el-button 
            type="primary" 
            class="login-btn" 
            @click="handleLogin"
            :loading="loading"
          >
            登录
          </el-button>
        </el-form-item>
        
        <div class="register-link">
          <span>还没有账号？</span>
          <el-button type="text" @click="showRegister = true">立即注册</el-button>
        </div>
      </el-form>
    </div>
    
    <!-- 注册对话框 -->
    <el-dialog 
      v-model="showRegister" 
      title="用户注册" 
      width="400px"
      :before-close="handleClose"
    >
      <el-form 
        ref="registerFormRef" 
        :model="registerForm" 
        :rules="registerRules"
        label-width="80px"
      >
        <el-form-item label="用户名" prop="username">
          <el-input 
            v-model="registerForm.username" 
            placeholder="请输入用户名"
          />
        </el-form-item>
        
        <el-form-item label="密码" prop="password">
          <el-input 
            v-model="registerForm.password" 
            type="password" 
            placeholder="请输入密码"
            show-password
          />
        </el-form-item>
        
        <el-form-item label="确认密码" prop="confirmPassword">
          <el-input 
            v-model="registerForm.confirmPassword" 
            type="password" 
            placeholder="请再次输入密码"
            show-password
          />
        </el-form-item>
        
        <el-form-item label="邮箱" prop="email">
          <el-input 
            v-model="registerForm.email" 
            placeholder="请输入邮箱"
          />
        </el-form-item>
        
        <el-form-item label="手机号" prop="phone">
          <el-input 
            v-model="registerForm.phone" 
            placeholder="请输入手机号"
          />
        </el-form-item>
        
        <el-form-item label="真实姓名" prop="realName">
          <el-input 
            v-model="registerForm.realName" 
            placeholder="请输入真实姓名"
          />
        </el-form-item>
      </el-form>
      
      <template #footer>
        <div class="dialog-footer">
          <el-button @click="showRegister = false">取消</el-button>
          <el-button type="primary" @click="handleRegister">注册</el-button>
        </div>
      </template>
    </el-dialog>
  </div>
</template>

<script setup>
import { ref, reactive } from 'vue'
import axios from 'axios'
import { ElMessage } from 'element-plus'
import { useRouter } from 'vue-router'

const router = useRouter()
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
.login-container {
  display: flex;
  justify-content: center;
  align-items: center;
  height: 100vh;
  background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
}

.login-box {
  width: 400px;
  padding: 40px;
  background: white;
  border-radius: 10px;
  box-shadow: 0 15px 35px rgba(0, 0, 0, 0.1);
}

.login-title {
  text-align: center;
  margin-bottom: 30px;
  color: #333;
  font-size: 24px;
}

.login-form {
  margin-bottom: 20px;
}

.role-radio-group {
  display: flex;
  justify-content: space-between;
  width: 100%;
}

.login-btn {
  width: 100%;
  height: 45px;
  font-size: 16px;
}

.register-link {
  text-align: center;
  margin-top: 20px;
  color: #666;
}

.register-link span {
  margin-right: 10px;
}

.dialog-footer {
  text-align: right;
}

@media (max-width: 768px) {
  .login-box {
    width: 90%;
    padding: 20px;
  }
  
  .role-radio-group {
    flex-direction: column;
    gap: 10px;
  }
}
</style>