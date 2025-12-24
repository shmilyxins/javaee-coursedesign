<template>
  <div class="top-container">
    <div class="logo-section">
      <h1 class="system-title">中医药知识测试系统</h1>
    </div>

    <div class="right-section" v-if="isLoggedIn">
      <!-- 通知图标 -->
      <el-dropdown @command="handleNotificationCommand" @visible-change="handleNotificationVisibleChange" trigger="click">
        <div class="notification-icon">
          <el-badge :value="unreadCount" :hidden="unreadCount === 0" :max="99">
            <el-icon :size="24"><Bell /></el-icon>
          </el-badge>
        </div>

        <template #dropdown>
          <el-dropdown-menu class="notification-dropdown">
            <div class="notification-header">
              <span class="notification-title">通知中心 ({{ notifications.length }})</span>
              <el-link type="primary" @click="markAllAsRead" v-if="unreadCount > 0">
                全部已读
              </el-link>
            </div>
            <el-divider />
            <div class="notification-list" v-if="notifications.length > 0">
              <div
                v-for="notification in notifications"
                :key="notification.id"
                class="notification-item"
                :class="{ 'unread': notification.isRead === 0 }"
                @click="handleNotificationClick(notification)"
              >
                <div class="notification-content">
                  <div class="notification-type-icon" :class="getNotificationTypeClass(notification.type)">
                    <el-icon><component :is="getNotificationIcon(notification.type)" /></el-icon>
                  </div>
                  <div class="notification-text">
                    <div class="notification-title-text">{{ notification.title }}</div>
                    <div class="notification-desc">{{ notification.content }}</div>
                    <div class="notification-time">{{ formatTime(notification.createTime) }}</div>
                  </div>
                </div>
                <div v-if="notification.isRead === 0" class="unread-dot"></div>
              </div>
            </div>
            <div v-else class="notification-empty">
              <el-empty description="暂无通知" :image-size="60" />
            </div>
            <el-divider />
            <div class="notification-footer" v-if="notifications.length > 0">
              <el-link type="danger" @click="clearAllNotifications">清除全部</el-link>
            </div>
          </el-dropdown-menu>
        </template>
      </el-dropdown>

      <!-- 用户信息 -->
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
import { ArrowDown, User, SwitchButton, Bell, Document, ChatLineRound, Trophy } from '@element-plus/icons-vue'
import { ElMessageBox, ElMessage, ElNotification } from 'element-plus'
import request from '../api/request.js'

const router = useRouter()
const isLoggedIn = ref(false)
const username = ref('')
const userRole = ref('')
const userAvatar = ref('')

// WebSocket 相关
let websocket = null
let heartbeatTimer = null
const notifications = ref([])
const unreadCount = ref(0)

// 通知存储键名
const NOTIFICATIONS_KEY = 'notifications'
const UNREAD_COUNT_KEY = 'notificationUnreadCount'

// 从 localStorage 加载通知
const loadNotifications = () => {
  try {
    const stored = localStorage.getItem(NOTIFICATIONS_KEY)
    const storedUnread = localStorage.getItem(UNREAD_COUNT_KEY)
    if (stored) {
      const parsed = JSON.parse(stored)
      // 将日期字符串转换回 Date 对象
      notifications.value = parsed.map(n => ({
        ...n,
        createTime: new Date(n.createTime)
      }))
    }
    if (storedUnread) {
      unreadCount.value = parseInt(storedUnread) || 0
    }
  } catch (err) {
    console.error('加载通知失败:', err)
  }
}

// 保存通知到 localStorage
const saveNotifications = () => {
  try {
    localStorage.setItem(NOTIFICATIONS_KEY, JSON.stringify(notifications.value))
    localStorage.setItem(UNREAD_COUNT_KEY, unreadCount.value.toString())
  } catch (err) {
    console.error('保存通知失败:', err)
  }
}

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
const logout = async () => {
  try {
    // 弹出确认框
    await ElMessageBox.confirm(
      '确定要退出登录吗？',
      '退出确认',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )

    // 关闭 WebSocket 连接
    closeWebSocket()

    // 清除本地存储的用户信息和通知
    localStorage.removeItem('username')
    localStorage.removeItem('userRole')
    localStorage.removeItem('userAvatar')
    localStorage.removeItem(NOTIFICATIONS_KEY)
    localStorage.removeItem(UNREAD_COUNT_KEY)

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
    ElMessage.info('已取消退出登录')
  }
}

// 建立 WebSocket 连接
const connectWebSocket = () => {
  const userId = localStorage.getItem('userId')
  const userRole = localStorage.getItem('userRole')

  if (!userId || !userRole) {
    console.log('WebSocket 连接跳过：缺少 userId 或 userRole')
    return
  }

  // 构建 WebSocket URL - 使用后端服务器地址
  // 开发环境：连接到 127.0.0.1:8080
  // 生产环境：使用当前域名
  const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:'
  const backendHost = window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1'
    ? '127.0.0.1:8080'
    : window.location.host
  const wsUrl = `${protocol}//${backendHost}/ws/notification?userId=${userId}&role=${userRole}`

  console.log('正在建立 WebSocket 连接:', wsUrl)

  try {
    websocket = new WebSocket(wsUrl)

    // 连接成功
    websocket.onopen = () => {
      console.log('WebSocket 连接成功')
    }

    // 接收消息
    websocket.onmessage = (event) => {
      try {
        const data = JSON.parse(event.data)
        console.log('收到 WebSocket 消息:', data)

        // 处理不同类型的消息
        if (data.type === 'connected') {
          console.log('WebSocket 连接确认:', data.data)
        } else if (data.type === 'pong') {
          // 心跳响应
          console.log('收到心跳响应')
        } else if (data.type === 'exam' || data.type === 'system') {
          // 通知消息
          handleNotificationMessage(data)
        }
      } catch (err) {
        console.error('解析 WebSocket 消息失败:', err)
      }
    }

    // 连接关闭
    websocket.onclose = (event) => {
      console.log('WebSocket 连接关闭:', event.code, event.reason)
      // 3秒后尝试重连
      if (localStorage.getItem('userId')) {
        setTimeout(() => {
          console.log('尝试重新连接 WebSocket...')
          connectWebSocket()
        }, 3000)
      }
    }

    // 连接错误
    websocket.onerror = (error) => {
      console.error('WebSocket 连接错误:', error)
    }

    // 启动心跳（每30秒发送一次 ping）
    startHeartbeat()
  } catch (error) {
    console.error('创建 WebSocket 失败:', error)
  }
}

// 处理通知消息
const handleNotificationMessage = (data) => {
  // 显示通知弹窗
  ElNotification({
    title: data.title,
    message: data.content,
    type: data.type === 'exam' ? 'success' : 'warning',
    duration: 5000,
    position: 'top-right'
  })

  // 添加到通知列表（最新的在最前面）
  notifications.value.unshift({
    id: Date.now(),
    title: data.title,
    content: data.content,
    type: data.type,
    isRead: 0,
    createTime: new Date(data.timestamp)
  })

  // 更新未读数量
  unreadCount.value++

  // 保存到 localStorage
  saveNotifications()
}

// 启动心跳
const startHeartbeat = () => {
  if (heartbeatTimer) {
    clearInterval(heartbeatTimer)
  }

  heartbeatTimer = setInterval(() => {
    if (websocket && websocket.readyState === WebSocket.OPEN) {
      websocket.send('ping')
    }
  }, 30000) // 每30秒发送一次心跳
}

// 关闭 WebSocket 连接
const closeWebSocket = () => {
  if (heartbeatTimer) {
    clearInterval(heartbeatTimer)
    heartbeatTimer = null
  }

  if (websocket) {
    websocket.close()
    websocket = null
  }
}

// 通知下拉框显示/隐藏事件
const handleNotificationVisibleChange = (visible) => {
  if (visible) {
    // 清空未读数量（因为通知是临时的，点击查看后就视为已读）
    unreadCount.value = 0
    saveNotifications()
  }
}

// 处理通知点击事件
const handleNotificationClick = (notification) => {
  notification.isRead = 1
  unreadCount.value = Math.max(0, unreadCount.value - 1)
  saveNotifications()
}

// 全部标记为已读
const markAllAsRead = () => {
  unreadCount.value = 0
  saveNotifications()
  ElMessage.success('已全部标记为已读')
}

// 清除全部通知
const clearAllNotifications = () => {
  ElMessageBox.confirm(
    '确定要清除所有通知吗？此操作不可恢复。',
    '清除确认',
    {
      confirmButtonText: '确定',
      cancelButtonText: '取消',
      type: 'warning'
    }
  ).then(() => {
    notifications.value = []
    unreadCount.value = 0
    saveNotifications()
    ElMessage.success('已清除所有通知')
  }).catch(() => {
    ElMessage.info('已取消清除')
  })
}

// 获取通知图标
const getNotificationIcon = (type) => {
  const iconMap = {
    'exam': Trophy,
    'system': ChatLineRound,
    'score': Document
  }
  return iconMap[type] || ChatLineRound
}

// 获取通知类型样式类
const getNotificationTypeClass = (type) => {
  const classMap = {
    'exam': 'notification-exam',
    'system': 'notification-system',
    'score': 'notification-score'
  }
  return classMap[type] || 'notification-system'
}

// 格式化时间
const formatTime = (time) => {
  if (!time) return ''
  const date = new Date(time)
  const now = new Date()
  const diff = now - date

  // 小于1分钟
  if (diff < 60000) {
    return '刚刚'
  }
  // 小于1小时
  if (diff < 3600000) {
    return Math.floor(diff / 60000) + '分钟前'
  }
  // 小于1天
  if (diff < 86400000) {
    return Math.floor(diff / 3600000) + '小时前'
  }
  // 小于7天
  if (diff < 604800000) {
    return Math.floor(diff / 86400000) + '天前'
  }
  // 其他情况显示日期
  return date.toLocaleDateString('zh-CN')
}

// 更新 onMounted
onMounted(() => {
  // 检查用户是否已登录
  refreshUserInfo()

  // 加载保存的通知
  loadNotifications()

  // 监听头像更新事件
  window.addEventListener('userAvatarUpdated', refreshUserInfo)

  // 如果已登录，建立 WebSocket 连接
  if (localStorage.getItem('userId')) {
    connectWebSocket()
  }
})

// 更新 onUnmounted
onUnmounted(() => {
  window.removeEventListener('userAvatarUpdated', refreshUserInfo)
  // 关闭 WebSocket 连接
  closeWebSocket()
})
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

/* 通知相关样式 */
.right-section {
  display: flex;
  align-items: center;
  gap: 20px;
  margin-right: 30px;
}

.notification-icon {
  cursor: pointer;
  padding: 8px;
  border-radius: 50%;
  transition: background-color 0.3s;
  color: white;
}

.notification-icon:hover {
  background-color: rgba(255, 255, 255, 0.1);
}

.notification-dropdown {
  width: 380px;
  max-height: 500px;
}

.notification-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 10px 16px;
}

.notification-title {
  font-weight: 600;
  font-size: 16px;
  color: #303133;
}

.notification-list {
  max-height: 400px;
  overflow-y: auto;
}

.notification-item {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  padding: 12px 16px;
  cursor: pointer;
  transition: background-color 0.2s;
  position: relative;
}

.notification-item:hover {
  background-color: #f5f7fa;
}

.notification-item.unread {
  background-color: #ecf5ff;
}

.notification-item.unread:hover {
  background-color: #e1f0ff;
}

.notification-content {
  display: flex;
  gap: 12px;
  flex: 1;
}

.notification-type-icon {
  width: 36px;
  height: 36px;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.notification-exam {
  background-color: #fef0f0;
  color: #f56c6c;
}

.notification-system {
  background-color: #e1f3f8;
  color: #409eff;
}

.notification-score {
  background-color: #f0f9ff;
  color: #67c23a;
}

.notification-text {
  flex: 1;
}

.notification-title-text {
  font-weight: 500;
  font-size: 14px;
  color: #303133;
  margin-bottom: 4px;
}

.notification-desc {
  font-size: 13px;
  color: #606266;
  line-height: 1.4;
  margin-bottom: 4px;
  display: -webkit-box;
  -webkit-line-clamp: 2;
  -webkit-box-orient: vertical;
  overflow: hidden;
}

.notification-time {
  font-size: 12px;
  color: #909399;
}

.unread-dot {
  width: 8px;
  height: 8px;
  border-radius: 50%;
  background-color: #f56c6c;
  margin-top: 6px;
  flex-shrink: 0;
}

.notification-empty {
  padding: 20px;
  text-align: center;
}

.notification-footer {
  padding: 10px 16px;
  text-align: center;
}
</style>