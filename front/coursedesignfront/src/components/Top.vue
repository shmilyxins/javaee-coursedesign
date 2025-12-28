<template>
  <div class="top-container">
    <!-- 左侧 Logo 和标题 -->
    <div class="logo-section">
      <div class="logo-wrapper">
        <el-icon class="logo-icon" :size="32"><Briefcase /></el-icon>
        <div class="title-group">
          <h1 class="system-title">中医药知识测试系统</h1>
          <p class="system-subtitle">Traditional Chinese Medicine Knowledge Test</p>
        </div>
      </div>
    </div>

    <!-- 右侧功能区 -->
    <div class="right-section" v-if="isLoggedIn">
      <!-- 搜索框 -->
      <div class="search-box">
        <el-input
          v-model="searchText"
          placeholder="搜索功能..."
          :prefix-icon="Search"
          class="search-input"
          clearable
        />
      </div>

      <!-- 通知图标 -->
      <el-dropdown @command="handleNotificationCommand" @visible-change="handleNotificationVisibleChange" trigger="click">
        <div class="notification-icon">
          <el-badge :value="unreadCount" :hidden="unreadCount === 0" :max="99">
            <el-icon :size="22"><Bell /></el-icon>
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
            <div class="notification-footer">
              <el-button
                type="danger"
                size="small"
                @click="clearAllNotifications"
                :disabled="notifications.length === 0"
              >
                清除全部
              </el-button>
            </div>
          </el-dropdown-menu>
        </template>
      </el-dropdown>

      <!-- 用户信息 -->
      <el-dropdown @command="handleUserCommand">
        <div class="user-dropdown">
          <el-avatar :size="40" :src="'http://127.0.0.1:8080/' + userAvatar" class="user-avatar">
            <el-icon><UserFilled /></el-icon>
          </el-avatar>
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
import { ArrowDown, User, UserFilled, SwitchButton, Bell, Document, ChatLineRound, Trophy, Search, Briefcase } from '@element-plus/icons-vue'
import { ElMessageBox, ElMessage, ElNotification } from 'element-plus'

const router = useRouter()
const isLoggedIn = ref(false)
const username = ref('')
const userRole = ref('')
const userAvatar = ref('')
const searchText = ref('')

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
    await ElMessageBox.confirm(
      '确定要退出登录吗？',
      '退出确认',
      {
        confirmButtonText: '确定',
        cancelButtonText: '取消',
        type: 'warning'
      }
    )

    closeWebSocket()

    localStorage.removeItem('username')
    localStorage.removeItem('userRole')
    localStorage.removeItem('userAvatar')
    localStorage.removeItem(NOTIFICATIONS_KEY)
    localStorage.removeItem(UNREAD_COUNT_KEY)

    isLoggedIn.value = false
    username.value = ''
    userRole.value = ''
    userAvatar.value = ''

    router.push('/login')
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
    return
  }

  const protocol = window.location.protocol === 'https:' ? 'wss:' : 'ws:'
  const backendHost = window.location.hostname === 'localhost' || window.location.hostname === '127.0.0.1'
    ? '127.0.0.1:8080'
    : window.location.host
  const wsUrl = `${protocol}//${backendHost}/ws/notification?userId=${userId}&role=${userRole}`

  try {
    websocket = new WebSocket(wsUrl)

    websocket.onopen = () => {
      console.log('WebSocket 连接成功')
    }

    websocket.onmessage = (event) => {
      try {
        const data = JSON.parse(event.data)
        if (data.type === 'connected') {
          console.log('WebSocket 连接确认:', data.data)
        } else if (data.type === 'pong') {
          console.log('收到心跳响应')
        } else if (data.type === 'exam' || data.type === 'system') {
          handleNotificationMessage(data)
        }
      } catch (err) {
        console.error('解析 WebSocket 消息失败:', err)
      }
    }

    websocket.onclose = (event) => {
      console.log('WebSocket 连接关闭:', event.code, event.reason)
      if (localStorage.getItem('userId')) {
        setTimeout(() => {
          connectWebSocket()
        }, 3000)
      }
    }

    websocket.onerror = (error) => {
      console.error('WebSocket 连接错误:', error)
    }

    startHeartbeat()
  } catch (error) {
    console.error('创建 WebSocket 失败:', error)
  }
}

// 处理通知消息
const handleNotificationMessage = (data) => {
  ElNotification({
    title: data.title,
    message: data.content,
    type: data.type === 'exam' ? 'success' : 'warning',
    duration: 5000,
    position: 'top-right'
  })

  notifications.value.unshift({
    id: Date.now(),
    title: data.title,
    content: data.content,
    type: data.type,
    isRead: 0,
    createTime: new Date(data.timestamp)
  })

  unreadCount.value++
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
  }, 30000)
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

  if (diff < 60000) {
    return '刚刚'
  }
  if (diff < 3600000) {
    return Math.floor(diff / 60000) + '分钟前'
  }
  if (diff < 86400000) {
    return Math.floor(diff / 3600000) + '小时前'
  }
  if (diff < 604800000) {
    return Math.floor(diff / 86400000) + '天前'
  }
  return date.toLocaleDateString('zh-CN')
}

onMounted(() => {
  refreshUserInfo()
  loadNotifications()
  window.addEventListener('userAvatarUpdated', refreshUserInfo)

  if (localStorage.getItem('userId')) {
    connectWebSocket()
  }
})

onUnmounted(() => {
  window.removeEventListener('userAvatarUpdated', refreshUserInfo)
  closeWebSocket()
})
</script>

<style scoped>
/* 顶部容器 */
.top-container {
  background: linear-gradient(135deg, #22c55e 0%, #16a34a 50%, #15803d 100%);
  padding: 0 24px;
  height: 70px;
  display: flex;
  justify-content: space-between;
  align-items: center;
  box-shadow: 0 4px 20px rgba(34, 197, 94, 0.3);
  position: relative;
  z-index: 100;
}

/* 顶部装饰渐变线 */
.top-container::after {
  content: '';
  position: absolute;
  bottom: 0;
  left: 0;
  right: 0;
  height: 3px;
  background: linear-gradient(90deg, #4ade80 0%, #2dd4bf 50%, #f472b6 100%);
}

/* Logo 区域 */
.logo-section {
  display: flex;
  align-items: center;
}

.logo-wrapper {
  display: flex;
  align-items: center;
  gap: 14px;
}

.logo-icon {
  color: #ffffff;
  filter: drop-shadow(0 2px 8px rgba(255, 255, 255, 0.4));
  animation: float 3s ease-in-out infinite;
}

@keyframes float {
  0%, 100% { transform: translateY(0); }
  50% { transform: translateY(-4px); }
}

.title-group {
  display: flex;
  flex-direction: column;
}

.system-title {
  color: white;
  margin: 0;
  font-size: 1.3rem;
  font-weight: 700;
  letter-spacing: 1px;
  text-shadow: 0 2px 10px rgba(0, 0, 0, 0.2);
}

.system-subtitle {
  color: rgba(255, 255, 255, 0.75);
  margin: 0;
  font-size: 0.65rem;
  font-weight: 400;
  letter-spacing: 0.5px;
  text-transform: uppercase;
}

/* 右侧功能区 */
.right-section {
  display: flex;
  align-items: center;
  gap: 20px;
  margin-right: 20px;
}

/* 搜索框 */
.search-box {
  margin-right: 8px;
}

.search-input {
  width: 200px;
}

.search-input :deep(.el-input__wrapper) {
  background: rgba(255, 255, 255, 0.15);
  border: 1px solid rgba(255, 255, 255, 0.2);
  border-radius: 20px;
  box-shadow: none;
  transition: all 0.3s;
}

.search-input :deep(.el-input__wrapper:hover) {
  background: rgba(255, 255, 255, 0.2);
  border-color: rgba(255, 255, 255, 0.3);
}

.search-input :deep(.el-input__wrapper.is-focus) {
  background: rgba(255, 255, 255, 0.25);
  border-color: rgba(255, 255, 255, 0.4);
}

.search-input :deep(.el-input__inner) {
  color: white;
  font-size: 13px;
}

.search-input :deep(.el-input__inner::placeholder) {
  color: rgba(255, 255, 255, 0.6);
}

.search-input :deep(.el-input__prefix) {
  color: rgba(255, 255, 255, 0.7);
}

/* 通知图标 */
.notification-icon {
  cursor: pointer;
  padding: 10px;
  border-radius: 50%;
  transition: all 0.3s;
  color: white;
  background: rgba(255, 255, 255, 0.1);
}

.notification-icon:hover {
  background: rgba(255, 255, 255, 0.2);
  transform: scale(1.05);
}

/* 用户下拉框 */
.user-dropdown {
  display: flex;
  align-items: center;
  cursor: pointer;
  padding: 6px 14px 6px 6px;
  border-radius: 24px;
  background: rgba(255, 255, 255, 0.12);
  backdrop-filter: blur(10px);
  transition: all 0.3s;
  border: 1px solid rgba(255, 255, 255, 0.15);
}

.user-dropdown:hover {
  background: rgba(255, 255, 255, 0.2);
  border-color: rgba(255, 255, 255, 0.25);
  transform: translateY(-2px);
  box-shadow: 0 4px 15px rgba(0, 0, 0, 0.15);
}

.user-avatar {
  margin-right: 12px;
  background: linear-gradient(135deg, #60a5fa, #3b82f6);
  border: 2px solid rgba(255, 255, 255, 0.3);
}

.user-details {
  display: flex;
  flex-direction: column;
  margin-right: 8px;
}

.username {
  color: white;
  font-weight: 600;
  font-size: 14px;
  margin-bottom: 2px;
}

.role-tag {
  padding: 2px 8px;
  border-radius: 10px;
  font-size: 10px;
  font-weight: 600;
  align-self: flex-start;
  text-transform: uppercase;
  letter-spacing: 0.5px;
}

.admin-role {
  background: linear-gradient(135deg, #f472b6, #ec4899);
  color: white;
}

.user-role {
  background: linear-gradient(135deg, #34d399, #10b981);
  color: white;
}

.arrow-down {
  color: white;
  font-size: 14px;
  opacity: 0.8;
}

/* 通知下拉框 */
.notification-dropdown {
  width: 380px;
  max-height: 500px;
  border-radius: 8px;
  padding: 0;
  overflow: visible;
  display: flex;
  flex-direction: column;
}

.notification-header {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 12px 16px;
  border-bottom: 1px solid #ebeef5;
  flex-shrink: 0;
}

.notification-title {
  font-weight: 500;
  font-size: 14px;
  color: #303133;
}

.notification-list {
  max-height: 350px;
  overflow-y: auto;
  padding: 8px 12px;
  flex-shrink: 0;
}

.notification-item {
  display: flex;
  justify-content: space-between;
  align-items: flex-start;
  padding: 12px;
  cursor: pointer;
  transition: background-color 0.2s;
  border-radius: 4px;
  position: relative;
  margin-bottom: 4px;
}

.notification-item:hover {
  background: #f5f7fa;
}

.notification-item.unread {
  background: #ecf5ff;
}

.notification-item.unread:hover {
  background: #d9ecff;
}

.notification-content {
  display: flex;
  gap: 14px;
  flex: 1;
}

.notification-type-icon {
  width: 32px;
  height: 32px;
  border-radius: 6px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
  font-size: 16px;
}

.notification-exam {
  background: #fef0c7;
  color: #d97706;
}

.notification-system {
  background: #c6e2ff;
  color: #409eff;
}

.notification-score {
  background: #c6f6d5;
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
  font-size: 12px;
  color: #606266;
  line-height: 1.5;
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
  background: #f56c6c;
  margin-top: 6px;
  flex-shrink: 0;
}

.notification-empty {
  padding: 20px;
  text-align: center;
}

.notification-footer {
  padding: 8px 16px;
  text-align: center;
  border-top: 1px solid #ebeef5;
  flex-shrink: 0;
}

.notification-dropdown :deep(.el-divider) {
  flex-shrink: 0;
  margin: 0;
}

.notification-footer :deep(.el-button--danger) {
  border: none;
  background: transparent;
  color: #909399;
  font-weight: normal;
  font-size: 13px;
  padding: 8px 12px;
}

.notification-footer :deep(.el-button--danger:hover:not(:disabled)) {
  color: #f56c6c;
  background: #fef0f0;
}

.notification-footer :deep(.el-button.is-disabled) {
  color: #c0c4cc;
  cursor: not-allowed;
}

.notification-footer :deep(.el-button.is-disabled:hover) {
  color: #c0c4cc;
  background: transparent;
}

/* 滚动条样式 */
.notification-list::-webkit-scrollbar {
  width: 6px;
}

.notification-list::-webkit-scrollbar-track {
  background: transparent;
}

.notification-list::-webkit-scrollbar-thumb {
  background: rgba(0, 0, 0, 0.15);
  border-radius: 3px;
}

.notification-list::-webkit-scrollbar-thumb:hover {
  background: rgba(0, 0, 0, 0.25);
}

/* 响应式 */
@media (max-width: 768px) {
  .search-box {
    display: none;
  }

  .system-title {
    font-size: 1.1rem;
  }

  .system-subtitle {
    display: none;
  }

  .notification-dropdown {
    width: 320px;
  }
}
</style>
