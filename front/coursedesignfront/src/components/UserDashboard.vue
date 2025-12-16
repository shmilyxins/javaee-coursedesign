<template>
  <div class="user-dashboard-container">
    <el-card class="welcome-card">
      <div class="welcome-content">
        <h2>欢迎使用在线考试系统</h2>
        <p>在这里您可以进行模拟考试、查看错题、收藏题目等操作。</p>
        <div class="user-info">
          <el-avatar :src="userAvatar" size="large"></el-avatar>
          <div class="user-details">
            <p>用户名: {{ username }}</p>
            <p>角色: {{ userRole }}</p>
          </div>
        </div>
      </div>
    </el-card>
    
    <div class="features-grid">
      <el-card class="feature-card" @click="goTo('/user/userExam')">
        <el-icon class="feature-icon"><Reading /></el-icon>
        <h3>在线考试</h3>
        <p>参加正式考试或模拟考试</p>
      </el-card>
      
      <el-card class="feature-card" @click="goTo('/user/practiceExam')">
        <el-icon class="feature-icon"><Document /></el-icon>
        <h3>章节练习</h3>
        <p>按章节进行题目练习</p>
      </el-card>
      
      <el-card class="feature-card" @click="goTo('/user/wrongQuestion')">
        <el-icon class="feature-icon"><Document /></el-icon>
        <h3>错题本</h3>
        <p>查看和复习错题</p>
      </el-card>
      
      <el-card class="feature-card" @click="goTo('/user/question/favorite')">
        <el-icon class="feature-icon"><Star /></el-icon>
        <h3>我的收藏</h3>
        <p>查看收藏的题目</p>
      </el-card>
      
      <el-card class="feature-card" @click="goTo('/user/question/discussion')">
        <el-icon class="feature-icon"><ChatDotRound /></el-icon>
        <h3>试题讨论</h3>
        <p>参与题目讨论和交流</p>
      </el-card>
    </div>
    
    <el-card class="learning-tips">
      <h3>学习建议</h3>
      <ul>
        <li>每天坚持练习，保持学习连续性</li>
        <li>重点关注错题本中的题目，查漏补缺</li>
        <li>利用收藏功能整理重要知识点</li>
        <li>积极参与试题讨论，与他人交流学习心得</li>
      </ul>
    </el-card>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import { useRouter } from 'vue-router'
import { Reading, Document, Star, ChatDotRound } from '@element-plus/icons-vue'

// 添加name属性用于调试
const name = 'UserDashboard'

const router = useRouter()
const username = ref('')
const userRole = ref('')
const userAvatar = ref('https://picsum.photos/200')

onMounted(() => {
  username.value = localStorage.getItem('username') || '用户'
  userRole.value = '普通用户'
  console.log('UserDashboard组件已挂载');
})

const goTo = async (path) => {
  console.log('导航到:', path);
  try {
    await router.push(path);
  } catch (err) {
    console.error('路由跳转错误:', err);
    if (err.name !== 'NavigationDuplicated') {
      console.error('路由跳转失败:', err);
    }
  }
}
</script>

<style scoped>
.user-dashboard-container {
  padding: 20px;
  background-color: #f5f7fa;
  min-height: 100vh;
}

.welcome-card {
  margin-bottom: 30px;
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
}

.welcome-content h2 {
  color: #333;
  margin-bottom: 10px;
}

.welcome-content p {
  color: #666;
  margin-bottom: 20px;
}

.user-info {
  display: flex;
  align-items: center;
  gap: 20px;
}

.user-details p {
  margin: 5px 0;
  color: #333;
}

.features-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: 20px;
  margin-bottom: 30px;
}

.feature-card {
  text-align: center;
  cursor: pointer;
  transition: all 0.3s ease;
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
}

.feature-card:hover {
  transform: translateY(-5px);
  box-shadow: 0 6px 16px rgba(0, 0, 0, 0.15);
}

.feature-icon {
  font-size: 48px;
  color: #409eff;
  margin-bottom: 15px;
}

.feature-card h3 {
  margin: 0 0 10px 0;
  color: #333;
}

.feature-card p {
  margin: 0;
  color: #666;
}

.learning-tips {
  box-shadow: 0 2px 12px 0 rgba(0, 0, 0, 0.1);
  border-radius: 8px;
}

.learning-tips h3 {
  margin: 0 0 20px 0;
  color: #333;
}

.learning-tips ul {
  padding-left: 20px;
}

.learning-tips li {
  margin-bottom: 10px;
  color: #666;
}
</style>