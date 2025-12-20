import axios from 'axios'
import router from '../router/router'
import { ElMessage } from 'element-plus'

// 创建axios实例
const request = axios.create({
  timeout: 10000,
  headers: {
    'Content-Type': 'application/json'
  }
})

// 请求拦截器 - 自动添加JWT令牌
request.interceptors.request.use(
  config => {
    // 从localStorage获取JWT令牌
    const token = localStorage.getItem('jwtToken');

    if (token) {
      // 如果存在令牌，添加到请求头
      config.headers.Authorization = `Bearer ${token}`;
      console.log('添加JWT令牌到请求头:', token.substring(0, 20) + '...');
    }

    return config;
  },
  error => {
    console.error('请求拦截器错误:', error);
    return Promise.reject(error);
  }
);

// 响应拦截器 - 处理JWT令牌过期等情况
request.interceptors.response.use(
  response => {
    // 检查是否需要刷新令牌
    if (response.headers['x-token-refresh-needed'] === 'true') {
      console.log('令牌即将过期，需要刷新');
      // 这里可以实现令牌刷新逻辑
      refreshToken();
    }

    return response;
  },
  error => {
    if (error.response) {
      const { status, data } = error.response;

      if (status === 401) {
        // 未授权 - 清除本地存储的令牌并跳转到登录页
        console.error('JWT令牌无效或已过期');
        localStorage.removeItem('jwtToken');
        localStorage.removeItem('user');
        localStorage.removeItem('userId');
        localStorage.removeItem('username');
        localStorage.removeItem('userRole');

        // 如果不在登录页，跳转到登录页
        if (router.currentRoute.value.path !== '/login') {
          router.push('/login');
        }

        // 显示错误消息
        ElMessage.error('登录已过期，请重新登录');
      } else if (status === 403) {
        ElMessage.error('没有权限访问该资源');
      } else if (status === 500) {
        ElMessage.error('服务器错误，请稍后重试');
      } else {
        ElMessage.error(data.message || data.msg || '请求失败');
      }
    } else if (error.code === 'ECONNABORTED') {
      ElMessage.error('请求超时，请检查网络连接');
    } else {
      ElMessage.error('网络错误，请检查网络连接');
    }

    return Promise.reject(error);
  }
);

// 刷新令牌函数
async function refreshToken() {
  try {
    const currentToken = localStorage.getItem('jwtToken');
    if (!currentToken) return;

    const response = await request.post('http://127.0.0.1:8080/refreshToken', { token: currentToken });
    const newToken = response.data.token;

    if (newToken) {
      localStorage.setItem('jwtToken', newToken);
      console.log('JWT令牌已刷新');
    }
  } catch (error) {
    console.error('刷新令牌失败:', error);
    // 刷新失败，清除令牌并跳转到登录页
    localStorage.removeItem('jwtToken');
    router.push('/login');
  }
}

export default request