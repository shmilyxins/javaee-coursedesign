<script setup>
import Top from './components/Top.vue'
import Bottom from './components/Bottom.vue'
import Left from './components/Left.vue'
import Right from './components/Right.vue'
import { ref, onMounted, computed } from 'vue'
import { useRouter, useRoute } from 'vue-router'

const router = useRouter()
const route = useRoute()

// 控制移动端侧边栏显示
const isLeftShow = ref(true)

// 检测是否是考试页面或考试结果页面 - 实现全屏专注模式
const isExamPage = computed(() => {
  // 检查路由路径是否包含考试相关路径
  // 包括：正式考试(/user/exam/)、模拟考试(/user/practiceExam/)、考试结果(/user/examResult/)
  return route.path.startsWith('/user/exam/') ||
         route.path.startsWith('/user/practiceExam/') ||
         route.path.startsWith('/user/examResult/')
})

// 路由守卫 - 检查用户是否已登录
router.beforeEach((to, from, next) => {
  console.log('路由守卫:', to.path, from.path);
  
  // 不需要登录的页面
  const noAuthPages = ['/login']
  
  // 检查是否需要登录
  const needAuth = !noAuthPages.includes(to.path)
  
  // 检查是否已登录
  const isLoggedIn = localStorage.getItem('username')
  const userRole = localStorage.getItem('userRole')
  
  console.log('登录状态:', isLoggedIn, '用户角色:', userRole);
  
  if (needAuth && !isLoggedIn) {
    // 未登录且需要登录权限，跳转到登录页
    console.log('未登录，跳转到登录页');
    next('/login')
  } else if (needAuth && isLoggedIn) {
    // 已登录，检查是否有权限访问当前页面
    console.log('已登录用户尝试访问:', to.path, '用户角色:', userRole);
    
    // 检查是否是管理员试图访问管理端页面
    if (to.path.startsWith('/admin')) {
      if (userRole === '0') {
        // 管理员访问管理端页面，允许访问
        console.log('管理员访问管理端页面，允许访问');
        next()
      } else {
        // 非管理员访问管理端页面，跳转到用户端首页
        console.log('非管理员访问管理端页面，跳转到用户端首页');
        next('/user/userDashboard')
      }
    } 
    // 检查是否是普通用户试图访问用户端页面
    else if (to.path.startsWith('/user')) {
      if (userRole !== '0') {
        // 普通用户访问用户端页面，允许访问
        console.log('普通用户访问用户端页面，允许访问');
        next()
      } else {
        // 管理员访问用户端页面，跳转到管理端首页
        console.log('管理员访问用户端页面，跳转到管理端首页');
        next('/admin/adminDashboard')
      }
    }
    // 访问不需要权限的页面
    else {
      console.log('允许访问（无需认证）');
      next()
    }
  } else {
    // 已登录或不需要登录权限，允许访问
    console.log('允许访问（无需认证）');
    next()
  }
})

onMounted(() => {
  console.log('App.vue已挂载，当前路由:', route.path);
})

// 监听路由变化
router.afterEach((to, from) => {
  console.log('路由变化完成:', from.path, '->', to.path);
});
</script>

<template>
  <div class="app-container">
    <!-- 考试页面全屏模式 - 不显示任何导航栏 -->
    <div v-if="isExamPage" class="exam-fullscreen">
      <router-view />
    </div>

    <!-- 普通页面模式 - 显示完整布局 -->
    <template v-else>
      <!-- 顶部导航栏 - 固定在顶部 -->
      <Top class="top-bar" v-if="$route.path !== '/login'" />

      <!-- 中间内容区 - 自适应填充剩余空间 -->
      <div class="main-content" v-if="$route.path !== '/login'">
        <!-- 移动端侧边栏切换按钮 -->
        <el-button
          icon="Menu"
          class="toggle-btn"
          @click="isLeftShow = !isLeftShow"
        ></el-button>

        <!-- 左侧边栏 - 响应式显示 -->
        <div class="left-container" :class="{ 'left-hide': !isLeftShow }">
          <Left />
        </div>

        <!-- 主内容区域 - 自适应宽度，支持滚动 -->
        <div class="router-container">
          <router-view />
        </div>
      </div>

      <!-- 登录页面不需要显示顶部和侧边栏 -->
      <div v-else class="login-wrapper">
        <router-view />
      </div>

      <!-- 底部信息栏 -->
      <Bottom class="bottom-bar" v-if="$route.path !== '/login'" />
    </template>
  </div>
</template>

<style scoped>
/* 基础布局 - 占满整个视口 */
.app-container {
  display: flex;
  flex-direction: column;
  min-height: 100vh;
  margin: 0;
  padding: 0;
  font-family: 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
}

/* 考试页面全屏模式 - 完全隐藏所有导航元素 */
.exam-fullscreen {
  width: 100vw;
  height: 100vh;
  overflow: hidden;
  margin: 0;
  padding: 0;
}

/* 顶部导航栏 */
.top-bar {
  width: 100%;
  position: sticky;
  top: 0;
  z-index: 1000;
  flex-shrink: 0;
}

/* 中间内容区 - 填充剩余高度 */
.main-content {
  display: flex;
  min-height: calc(100vh - 60px - 48px); /* 最小高度为视口减去顶部和底部 */
  position: relative;
}

/* 登录页面容器 */
.login-wrapper {
  flex: 1;
}

/* 移动端侧边栏切换按钮 */
.toggle-btn {
  position: absolute;
  left: 10px;
  top: 10px;
  z-index: 90;
  background-color: #165DFF;
  color: white;
  display: none; /* 默认隐藏，移动端显示 */
}

/* 左侧边栏容器 */
.left-container {
  width: 220px; /* 固定宽度 */
  background: transparent; /* 背景由伪元素提供 */
  transition: all 0.3s ease; /* 平滑切换动画 */
  z-index: 80;
  display: flex;
  flex-direction: column;
  flex-shrink: 0; /* 防止被压缩 */
  position: relative;
  align-self: stretch; /* 拉伸到父容器高度 */
}

/* 使用伪元素创建延伸到底部的背景 */
.left-container::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  bottom: 0;
  background: linear-gradient(180deg, #1a1f35 0%, #2d3748 100%);
  box-shadow: 2px 0 10px rgba(0, 0, 0, 0.05);
  z-index: -1;
  min-height: inherit; /* 继承父元素的 min-height */
}

/* 侧边栏隐藏状态（移动端） */
.left-hide {
  margin-left: -220px; /* 隐藏到视图外 */
}

/* 主内容路由容器 */
.router-container {
  flex: 1;
  width: 100%;
  padding: 20px; /* 内部间距，避免内容贴边 */
  background-color: #F8FAFC; /* 浅灰背景，提升内容可读性 */
}

/* 底部信息栏 */
.bottom-bar {
  width: 100%;
  z-index: 100;
  flex-shrink: 0; /* 防止被压缩 */
}

/* 响应式适配 - 平板及以下设备 */
@media (max-width: 992px) {
  .toggle-btn {
    display: block; /* 显示切换按钮 */
  }
  
  .left-container {
    position: absolute; /* 绝对定位，避免挤压主内容 */
    height: 100%;
  }
  
  .router-container {
    padding: 15px;
  }
}

/* 移动端适配 */
@media (max-width: 576px) {
  .left-container {
    width: 180px; /* 缩小侧边栏宽度 */
  }
  
  .router-container {
    padding: 10px;
  }
}
</style>