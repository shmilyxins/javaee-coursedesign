# JWT认证系统使用指南

本中医药知识测试系统已集成JWT（JSON Web Token）认证机制，实现前后端分离项目的安全身份认证。

## 📋 目录

- [JWT认证架构](#jwt认证架构)
- [核心组件](#核心组件)
- [API接口说明](#api接口说明)
- [前端集成指南](#前端集成指南)
- [配置说明](#配置说明)
- [安全注意事项](#安全注意事项)

## 🏗️ JWT认证架构

```
┌─────────────────┐    登录认证     ┌──────────────────┐
│   前端Vue应用    │ ──────────────→ │  后端Spring Boot  │
│                 │                │                  │
│ - 用户登录表单   │                │ - 验证用户凭据    │
│ - 存储JWT Token │                │ - 生成JWT令牌    │
│ - 请求拦截器     │                │ - 验证JWT令牌    │
└─────────────────┘                └──────────────────┘
         ↑                                  ↓
         │         携带JWT Token请求           │
         └────────────────────────────────────┘
```

## 🔧 核心组件

### 1. JwtUtils - JWT工具类
**位置**: `com.course.c202301020241.utils.JwtUtils`

**主要功能**:
- JWT令牌生成、验证、解析
- 支持用户名、用户ID、角色信息存储
- 令牌刷新机制
- 过期时间检查

**核心方法**:
```java
// 生成JWT令牌
String token = jwtUtils.generateToken(username, userId, role);

// 验证令牌有效性
String error = jwtUtils.validateToken(token);

// 从令牌提取用户信息
String username = jwtUtils.getUsernameFromToken(token);
Integer userId = jwtUtils.getUserIdFromToken(token);
Integer role = jwtUtils.getRoleFromToken(token);

// 刷新令牌
String newToken = jwtUtils.refreshToken(token);
```

### 2. JwtInterceptor - JWT拦截器
**位置**: `com.course.c202301020241.utils.JwtInterceptor`

**主要功能**:
- 自动拦截需要认证的API请求
- 验证JWT令牌有效性
- 提取用户信息注入到请求中
- 统一处理认证失败响应

**拦截规则**:
- **需要认证**: `/userinfobyusername`, `/question/**`, `/paper/**`, `/score/**`, `/admin/**`
- **无需认证**: `/loginCommit`, `/registerCommit`, `/home/**`, `/public/**`

### 3. WebConfig - Web配置类
**位置**: `com.course.c202301020241.utils.WebConfig`

**主要功能**:
- 注册JWT拦截器
- 配置CORS跨域策略
- 设置API路径拦截规则

## 🔌 API接口说明

### 1. 用户登录
```
POST /loginCommit
```

**请求参数**:
```json
{
  "username": "admin",
  "password": "admin123",
  "role": 1  // 可选，默认为1（普通用户）
}
```

**响应示例**:
```json
{
  "code": 0,
  "msg": "登录成功",
  "data": {
    "user": {
      "id": 1,
      "username": "admin",
      "role": 1,
      "userInfo": {
        "realName": "管理员",
        "avatar": "头像URL"
      }
    },
    "token": "eyJhbGciOiJIUzI1NiJ9...",
    "tokenType": "Bearer",
    "expiresIn": 7200000
  }
}
```

### 2. 用户注册
```
POST /registerCommit
```

**请求参数**:
```json
{
  "username": "newuser",
  "password": "password123",
  "email": "user@example.com",
  "phone": "13800138000",
  "realName": "张三",
  "avatar": "头像URL"
}
```

### 3. 刷新令牌
```
POST /refreshToken
```

**请求参数**:
```json
{
  "token": "旧的有效令牌"
}
```

### 4. 验证令牌
```
POST /validateToken
```

**请求参数**:
```json
{
  "token": "要验证的令牌"
}
```

## 🎨 前端集成指南

### 1. Axios请求拦截器配置

```javascript
// 在Vue项目的axios配置文件中
import axios from 'axios';

// 请求拦截器 - 自动添加JWT令牌
axios.interceptors.request.use(
  config => {
    const token = localStorage.getItem('jwtToken');
    if (token) {
      config.headers.Authorization = `Bearer ${token}`;
    }
    return config;
  },
  error => {
    return Promise.reject(error);
  }
);

// 响应拦截器 - 处理令牌刷新
axios.interceptors.response.use(
  response => {
    // 检查是否需要刷新令牌
    if (response.headers['x-token-refresh-needed'] === 'true') {
      // 刷新令牌逻辑
      refreshToken();
    }
    return response;
  },
  error => {
    if (error.response?.status === 401) {
      // 令牌无效，跳转到登录页
      localStorage.removeItem('jwtToken');
      router.push('/login');
    }
    return Promise.reject(error);
  }
);

// 刷新令牌函数
async function refreshToken() {
  const oldToken = localStorage.getItem('jwtToken');
  try {
    const response = await axios.post('/refreshToken', { token: oldToken });
    const newToken = response.data.data.token;
    localStorage.setItem('jwtToken', newToken);
  } catch (error) {
    console.error('刷新令牌失败:', error);
    localStorage.removeItem('jwtToken');
    router.push('/login');
  }
}
```

### 2. 登录状态管理

```javascript
// 在Vuex store中
const store = createStore({
  state: {
    user: null,
    token: localStorage.getItem('jwtToken') || null,
    isAuthenticated: false
  },

  mutations: {
    SET_USER(state, user) {
      state.user = user;
      state.isAuthenticated = !!user;
    },

    SET_TOKEN(state, token) {
      state.token = token;
      if (token) {
        localStorage.setItem('jwtToken', token);
      } else {
        localStorage.removeItem('jwtToken');
      }
    }
  },

  actions: {
    async login({ commit }, credentials) {
      try {
        const response = await axios.post('/loginCommit', credentials);
        const { user, token } = response.data.data;

        commit('SET_USER', user);
        commit('SET_TOKEN', token);

        return { success: true };
      } catch (error) {
        return {
          success: false,
          message: error.response?.data?.message || '登录失败'
        };
      }
    },

    logout({ commit }) {
      commit('SET_USER', null);
      commit('SET_TOKEN', null);
      router.push('/login');
    }
  }
});
```

### 3. 路由守卫配置

```javascript
// 在Vue Router配置中
const routes = [
  {
    path: '/login',
    name: 'Login',
    component: Login,
    meta: { requiresAuth: false }
  },
  {
    path: '/dashboard',
    name: 'Dashboard',
    component: Dashboard,
    meta: { requiresAuth: true }
  },
  {
    path: '/admin',
    name: 'Admin',
    component: AdminDashboard,
    meta: { requiresAuth: true, requiresAdmin: true }
  }
];

// 全局前置守卫
router.beforeEach((to, from, next) => {
  const isAuthenticated = store.getters.isAuthenticated;
  const userRole = store.state.user?.role;

  if (to.meta.requiresAuth && !isAuthenticated) {
    next('/login');
  } else if (to.meta.requiresAdmin && userRole !== 0) {
    next('/unauthorized');
  } else {
    next();
  }
});
```

## ⚙️ 配置说明

### JWT配置参数

在`application.yml`文件中配置JWT参数：

```yaml
jwt:
  # JWT密钥（生产环境建议从环境变量读取）
  secret: mySecretKey1234567890abcdef1234567890abcdef
  # JWT过期时间（毫秒）
  expiration: 7200000  # 2小时
  # JWT刷新阈值（毫秒）
  refresh-threshold: 1800000  # 30分钟
```

### 环境特定配置

```yaml
# 开发环境
spring:
  profiles:
    active: dev

jwt:
  secret: devSecret1234567890abcdef1234567890abcdef
  expiration: 3600000  # 1小时

# 生产环境
spring:
  profiles:
    active: prod

jwt:
  secret: ${JWT_SECRET:prodSecret1234567890abcdef1234567890abcdef}
  expiration: 14400000  # 4小时
```

## 🔒 安全注意事项

### 1. 密钥安全
- **生产环境**：使用复杂的随机密钥，建议从环境变量读取
- **定期更换**：定期更换JWT密钥，避免长期使用同一密钥
- **密钥长度**：确保密钥长度至少32位，满足HS256算法要求

### 2. 令牌存储
- **前端存储**：推荐使用`localStorage`或`sessionStorage`，避免使用`cookie`防止CSRF攻击
- **HTTPS传输**：生产环境必须使用HTTPS协议传输JWT令牌

### 3. 过期时间
- **合理设置**：根据业务需求设置合理的令牌过期时间
- **自动刷新**：实现令牌自动刷新机制，提升用户体验
- **强制过期**：提供令牌强制过期接口，应对安全风险

### 4. 权限控制
- **最小权限原则**：严格控制API访问权限
- **角色验证**：不仅验证用户身份，还要验证用户角色
- **接口保护**：重要接口添加额外的安全验证

### 5. 日志监控
- **异常监控**：监控JWT验证失败异常
- **访问日志**：记录重要接口的访问日志
- **安全审计**：定期审计JWT使用情况

## 🚀 快速开始

1. **启动后端服务**:
   ```bash
   cd back/coursedesign
   mvn spring-boot:run
   ```

2. **启动前端服务**:
   ```bash
   cd front/coursedesignfront
   npm install
   npm run dev
   ```

3. **测试登录**:
   - 访问前端登录页面
   - 使用测试账号登录：
     - 管理员：admin/admin123（角色0）
     - 普通用户：user/user123（角色1）

4. **验证JWT**:
   - 登录成功后检查浏览器存储的JWT令牌
   - 在开发者工具中查看API请求的Authorization头
   - 测试令牌过期和刷新功能

---

## 📞 技术支持

如有问题，请查看：
- 项目源码：`D:\code\coursedesign\back\coursedesign\src\main\java\com\course\c202301020241\utils\`
- 配置文件：`D:\code\coursedesign\back\coursedesign\src\main\resources\application.yml`
- 控制器示例：`D:\code\coursedesign\back\coursedesign\src\main\java\com\course\c202301020241\controller\LoginController.java`