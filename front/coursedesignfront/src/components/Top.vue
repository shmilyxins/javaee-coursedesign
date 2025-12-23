<template>
  <div class="top-container">
    <div class="logo-section">
      <h1 class="system-title">中医药知识测试系统</h1>
    </div>
    
    <div class="user-info" v-if="isLoggedIn">
      <el-dropdown @command="handleUserCommand">
        <div class="user-dropdown">
          <el-avatar :size="36" :src="'http://127.0.0.1:8080/' + userAvatar" class="user-avatar" />
          <div class="user-details">
            <div class="username">{{ username }}</div>
            <div class="role-tag" :class="userRoleClass">{{ userRoleText }}</div>
          </div>
          <el-icon class="arrow-down"><ArrowDown /></el-icon>
        </div>
        
        <template #dropdown>
          <el-dropdown-menu>
            <el-dropdown-item command="profile">
              <el-icon><User /></el-icon>
              个人资料
            </el-dropdown-item>
            <el-dropdown-item divided command="logout">
              <el-icon><SwitchButton /></el-icon>
              退出登录
            </el-dropdown-item>
          </el-dropdown-menu>
        </template>
      </el-dropdown>
    </div>
  </div>
</template>

<script setup>
import { ref, computed, onMounted, onUnmounted } from 'vue'
import { useRouter } from 'vue-router'
import { ArrowDown, User, SwitchButton } from '@element-plus/icons-vue'
import { ElMessageBox, ElMessage } from 'element-plus'

const router = useRouter()
const isLoggedIn = ref(false)
const username = ref('')
const userRole = ref('')
const userAvatar = ref('')

// 计算用户角色文本
const userRoleText = computed(() => {
  return userRole.value === '0' ? '管理员' : '普通用户'
})

// 计算用户角色样式类
const userRoleClass = computed(() => {
  return userRole.value === '0' ? 'admin-role' : 'user-role'
})

// 刷新用户信息的方法
const refreshUserInfo = () => {
  const storedUsername = localStorage.getItem('username')
  const storedUserRole = localStorage.getItem('userRole')
  const storedUserAvatar = localStorage.getItem('userAvatar')

  if (storedUsername && storedUserRole) {
    isLoggedIn.value = true
    username.value = storedUsername
    userRole.value = storedUserRole
    userAvatar.value = storedUserAvatar
  }
}

onMounted(() => {
  // 检查用户是否已登录
  refreshUserInfo()

  // 监听头像更新事件
  window.addEventListener('userAvatarUpdated', refreshUserInfo)
})

// 组件卸载时移除事件监听
onUnmounted(() => {
  window.removeEventListener('userAvatarUpdated', refreshUserInfo)
})

// 处理用户下拉菜单命令
const handleUserCommand = (command) => {
  switch (command) {
    case 'profile':
      // 跳转到个人资料页面
      if (userRole.value === '0') {
        router.push('/admin/userProfile')
      } else {
        router.push('/user/userProfile')
      }
      break
    case 'logout':
      logout()
      break
  }
}

// 退出登录功能
// 退出登录功能
const logout = async () => {
  try {
    // 弹出确认框
    await ElMessageBox.confirm(
      '确定要退出登录吗？',
      '退出确认',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning' // 警告类型，会显示黄色感叹号图标
      }
    )

    // 如果用户点击了“确定”，则执行以下退出逻辑
    // 清除本地存储的用户信息
    localStorage.removeItem('username')
    localStorage.removeItem('userRole')
    localStorage.removeItem('userAvatar')
    
    // 重置用户信息
    isLoggedIn.value = false
    username.value = ''
    userRole.value = ''
    userAvatar.value = ''
    
    // 跳转到登录页面
    router.push('/login')

    // 给出成功提示
    ElMessage.success('已成功退出登录')
  } catch (error) {
    // 如果用户点击了“取消”或者关闭了对话框，会进入这里
    // 可以给出一个取消操作的提示，也可以什么都不做
    ElMessage.info('已取消退出登录')
  }
}
</script>

<style scoped>
.top-container {
  background: linear-gradient(90deg, #2c3e50, #34495e);
  padding: 0 20px;
  height: 60px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
}

.logo-section {
  display: flex;
  align-items: center;
}

.system-title {
  color: white;
  margin: 0;
  font-size: 1.5rem;
  font-weight: 600;
  letter-spacing: 1px;
}

.user-info {
  display: flex;
  align-items: center;
  margin-right: 30px; 
}

.user-dropdown {
  display: flex;
  align-items: center;
  cursor: pointer;
  padding: 5px 10px;
  border-radius: 20px;
  transition: background-color 0.3s;
}

.user-dropdown:hover {
  background-color: rgba(255, 255, 255, 0.1);
}

.user-avatar {
  margin-right: 10px;
}

.user-details {
  display: flex;
  flex-direction: column;
  margin-right: 8px;
}

.username {
  color: white;
  font-weight: 500;
  font-size: 14px;
  margin-bottom: 2px;
}

.role-tag {
  padding: 2px 6px;
  border-radius: 10px;
  font-size: 10px;
  font-weight: 500;
  align-self: flex-start;
}

.admin-role {
  background-color: #f56c6c;
  color: white;
}

.user-role {
  background-color: #409eff;
  color: white;
}

.arrow-down {
  color: white;
  font-size: 14px;
}

.logout-btn {
  height: 36px;
  padding: 0 15px;
}
</style>