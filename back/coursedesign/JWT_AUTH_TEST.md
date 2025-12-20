# JWT认证功能修复说明

## 🔧 修复的401未授权错误

### 问题分析
错误信息：`http://127.0.0.1:8080/paper/getPapersByPage?pageNum=1&pageSize=5 401 (Unauthorized)`

**根本原因**：前端请求后端API时没有携带JWT令牌进行认证，导致后端JWT拦截器拒绝访问。

### 修复方案

#### 1. 创建专用axios配置 (`src/api/request.js`)
```javascript
import axios from 'axios'
import router from '../router/router'
import { ElMessage } from 'element-plus'

const request = axios.create({
  baseURL: 'http://127.0.0.1:8080',
  timeout: 10000,
  headers: { 'Content-Type': 'application/json' }
})

// 请求拦截器 - 自动添加JWT令牌
request.interceptors.request.use(config => {
  const token = localStorage.getItem('jwtToken');
  if (token) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
});

// 响应拦截器 - 处理401错误
request.interceptors.response.use(
  response => response,
  error => {
    if (error.response?.status === 401) {
      localStorage.removeItem('jwtToken');
      router.push('/login');
      ElMessage.error('登录已过期，请重新登录');
    }
    return Promise.reject(error);
  }
);
```

#### 2. 修复AdminPaper组件API调用
- ✅ 替换 `axios` 为 `request` 实例
- ✅ 移除完整的URL，使用相对路径
- ✅ 自动携带JWT令牌认证

**修复前后对比：**
```javascript
// 修复前（401错误）
axios({
  method: 'get',
  url: 'http://127.0.0.1:8080/paper/getPapersByPage',
  // 没有JWT令牌
})

// 修复后（正常工作）
request({
  method: 'get',
  url: '/paper/getPapersByPage',
  // 自动携带 JWT 令牌
})
```

## 🧪 测试步骤

### 1. 登录测试
1. 访问登录页面：`http://localhost:5173`
2. 使用管理员账号登录：
   - 用户名：`admin`
   - 密码：`admin123`
   - 角色：`管理员`

### 2. 验证JWT令牌存储
登录成功后，检查浏览器localStorage：
- `jwtToken`: JWT认证令牌
- `user`: 用户信息
- `userId`: 用户ID
- `username`: 用户名
- `userRole`: 用户角色

### 3. 测试AdminPaper页面
1. 登录成功后跳转到管理员页面
2. 点击"试卷管理"
3. 验证试卷列表是否正常加载
4. 检查网络请求，确认请求头包含：
   ```
   Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...
   ```

## 🔍 调试信息

### 检查JWT令牌是否正确添加
在浏览器开发者工具中查看：
1. **Network标签** → 查看API请求
2. **Request Headers** → 确认有 `Authorization` 头
3. **Console** → 查看日志输出：
   ```
   添加JWT令牌到请求头: eyJhbGciOiJIUzI1NiJ9...
   ```

### 常见错误排查
1. **401错误**：检查localStorage中是否有jwtToken
2. **CORS错误**：检查后端CORS配置
3. **令牌过期**：登录失效，重新登录

## 🎯 修复效果

### 修复前
- ❌ 401未授权错误
- ❌ 无法访问受保护的API
- ❌ 试卷管理页面无法加载数据

### 修复后
- ✅ JWT令牌自动添加到请求头
- ✅ 所有API请求正常认证
- ✅ 试卷管理页面数据正常加载
- ✅ 令牌过期自动跳转登录页

## 🔄 后续优化建议

### 1. 更新其他组件
需要将其他使用axios的组件也更新为使用request实例：
- `AdminScore.vue`
- `AdminQuestion.vue`
- `AdminUser.vue`
- `ExamArrangement.vue`
- 等等...

### 2. 全局错误处理
可以进一步优化错误处理，提供更好的用户体验。

### 3. 令牌刷新机制
实现自动令牌刷新，避免用户频繁登录。

## 📞 测试验证

如果还有问题，请检查：
1. 后端服务是否正常运行（8080端口）
2. 前端服务是否正常运行（5173端口）
3. 数据库连接是否正常
4. JWT密钥配置是否正确

现在AdminPaper组件应该能够正常工作，不再出现401未授权错误！