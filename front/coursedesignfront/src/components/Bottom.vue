<template>
  <div class="bottom-container">
    <div class="bottom-content">
      <!-- 左侧链接区 -->
      <div class="footer-links">
        <a href="#" class="footer-link" @click.prevent>
          <el-icon><InfoFilled /></el-icon>
          <span>关于系统</span>
        </a>
        <a href="#" class="footer-link" @click.prevent>
          <el-icon><Phone /></el-icon>
          <span>联系我们</span>
        </a>
        <a href="#" class="footer-link" @click.prevent>
          <el-icon><Document /></el-icon>
          <span>使用帮助</span>
        </a>
      </div>

      <!-- 中间版权信息 -->
      <div class="footer-info">
        <p class="copyright">
          &copy; {{ currentYear }} 中医药知识测试系统 | Traditional Chinese Medicine Knowledge Test
        </p>
        <p class="version">版本 v2.0.0 | 基于 Vue 3 + Spring Boot 构建</p>
      </div>

      <!-- 右侧社交图标 -->
      <div class="footer-social">
        <el-tooltip content="技术支持" placement="top">
          <a href="#" class="social-icon" @click.prevent>
            <el-icon :size="18"><ChatDotRound /></el-icon>
          </a>
        </el-tooltip>
        <el-tooltip content="反馈建议" placement="top">
          <a href="#" class="social-icon" @click.prevent>
            <el-icon :size="18"><EditPen /></el-icon>
          </a>
        </el-tooltip>
        <el-tooltip content="问题报告" placement="top">
          <a href="#" class="social-icon" @click.prevent>
            <el-icon :size="18"><Warning /></el-icon>
          </a>
        </el-tooltip>
      </div>
    </div>

    <!-- 装饰性渐变线 -->
    <div class="footer-line"></div>
  </div>
</template>

<script setup>
import { ref } from 'vue'
import { InfoFilled, Phone, Document, ChatDotRound, EditPen, Warning } from '@element-plus/icons-vue'

const currentYear = ref(new Date().getFullYear())
</script>

<style scoped>
/* 底部容器 */
.bottom-container {
  background: linear-gradient(135deg, #1e293b 0%, #0f172a 100%);
  padding: 0;
  position: relative;
  z-index: 50;
  box-shadow: 0 -4px 20px rgba(0, 0, 0, 0.1);
}

/* 底部内容区 */
.bottom-content {
  display: flex;
  justify-content: space-between;
  align-items: center;
  padding: 18px 30px;
  min-height: 70px;
  max-width: 100%;
}

/* 左侧链接区 */
.footer-links {
  display: flex;
  gap: 24px;
  align-items: center;
}

.footer-link {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #94a3b8;
  text-decoration: none;
  font-size: 13px;
  transition: all 0.3s;
  padding: 6px 12px;
  border-radius: 8px;
}

.footer-link:hover {
  color: #60a5fa;
  background: rgba(96, 165, 250, 0.1);
  transform: translateY(-2px);
}

.footer-link .el-icon {
  font-size: 16px;
}

/* 中间版权信息 */
.footer-info {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 4px;
}

.copyright {
  color: #cbd5e1;
  font-size: 13px;
  margin: 0;
  font-weight: 500;
  letter-spacing: 0.3px;
}

.version {
  color: #64748b;
  font-size: 11px;
  margin: 0;
  font-weight: 400;
}

/* 右侧社交图标 */
.footer-social {
  display: flex;
  gap: 12px;
  align-items: center;
}

.social-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  width: 36px;
  height: 36px;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.05);
  color: #94a3b8;
  text-decoration: none;
  transition: all 0.3s;
  border: 1px solid rgba(255, 255, 255, 0.1);
}

.social-icon:hover {
  background: linear-gradient(135deg, #3b82f6, #1d4ed8);
  color: white;
  border-color: transparent;
  transform: translateY(-3px) scale(1.1);
  box-shadow: 0 4px 15px rgba(59, 130, 246, 0.4);
}

/* 装饰性渐变线 */
.footer-line {
  height: 3px;
  background: linear-gradient(90deg,
    transparent 0%,
    #3b82f6 20%,
    #8b5cf6 50%,
    #ec4899 80%,
    transparent 100%
  );
  position: relative;
  overflow: hidden;
}

.footer-line::after {
  content: '';
  position: absolute;
  top: 0;
  left: -100%;
  width: 100%;
  height: 100%;
  background: linear-gradient(90deg,
    transparent,
    rgba(255, 255, 255, 0.4),
    transparent
  );
  animation: shimmer 3s infinite;
}

@keyframes shimmer {
  0% {
    left: -100%;
  }
  100% {
    left: 200%;
  }
}

/* 响应式设计 */
@media (max-width: 992px) {
  .bottom-content {
    flex-direction: column;
    gap: 16px;
    padding: 16px 20px;
    text-align: center;
  }

  .footer-links {
    flex-wrap: wrap;
    justify-content: center;
    gap: 12px;
  }

  .footer-info {
    order: 2;
  }

  .footer-social {
    order: 3;
  }
}

@media (max-width: 576px) {
  .footer-links {
    gap: 8px;
  }

  .footer-link {
    font-size: 12px;
    padding: 5px 8px;
  }

  .copyright {
    font-size: 11px;
  }

  .version {
    font-size: 10px;
  }

  .social-icon {
    width: 32px;
    height: 32px;
  }
}
</style>
