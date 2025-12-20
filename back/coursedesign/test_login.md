# 登录功能测试指南

## 🔧 修复内容

### 后端修复
1. **数据结构修复**：修复了后端登录接口返回的数据结构，使其与前端期望的格式一致
2. **JWT集成**：成功集成了JWT认证系统，登录成功后返回JWT令牌
3. **错误处理**：完善了登录失败时的错误信息返回

### 前端修复
1. **数据安全处理**：添加了安全的用户信息保存逻辑，防止空指针错误
2. **JWT令牌存储**：自动保存JWT令牌到localStorage
3. **路由配置**：修复了路由跳转问题，添加了默认重定向
4. **错误处理增强**：提供了更详细的错误信息

## 🧪 测试步骤

### 1. 启动后端服务
```bash
cd back/coursedesign
mvn spring-boot:run
```

### 2. 启动前端服务
```bash
cd front/coursedesignfront
npm install
npm run dev
```

### 3. 测试登录
访问前端登录页面：`http://localhost:5173`

#### 测试账号
- **管理员账号**：用户名 `admin`，密码 `admin123`，角色选择 `管理员`
- **普通用户**：用户名 `user`，密码 `user123`，角色选择 `普通用户`

### 4. 验证功能
1. ✅ 登录成功消息显示
2. ✅ JWT令牌保存到localStorage
3. ✅ 用户信息保存到localStorage
4. ✅ 根据角色正确跳转：
   - 管理员 → `/admin/adminDashboard`
   - 普通用户 → `/user/userDashboard`

## 🐛 常见问题解决

### 问题1：显示"登录成功"和"登录失败"
**原因**：数据结构不匹配导致前端代码执行出错
**解决**：已修复后端返回数据结构

### 问题2：Cannot read properties of undefined (reading 'userInfo')
**原因**：前端代码未安全访问用户信息
**解决**：已添加安全检查逻辑

### 问题3：路由跳转失败
**原因**：路由配置缺少默认重定向
**解决**：已添加 `redirect: '/admin/adminDashboard'` 和 `redirect: '/user/userDashboard'`

### 问题4：JWT认证未生效
**原因**：前端未正确保存和使用JWT令牌
**解决**：已添加JWT令牌的自动保存

## 📊 测试验证

### 验证登录接口返回数据
```json
{
  "code": 0,
  "msg": "登录成功",
  "user": {
    "id": 1,
    "username": "admin",
    "role": 0,
    "userInfo": {
      "realName": "管理员",
      "avatar": "头像URL"
    }
  },
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "tokenType": "Bearer",
  "expiresIn": 7200000
}
```

### 验证localStorage存储内容
- `user`: 用户信息JSON字符串
- `userId`: 用户ID
- `username`: 用户名
- `userRole`: 用户角色
- `jwtToken`: JWT令牌
- `userAvatar`: 用户头像（如果有）

## 🔄 后续优化

1. **路由守卫**：添加路由级别的JWT验证
2. **令牌刷新**：实现自动令牌刷新机制
3. **登录状态持久化**：优化登录状态的恢复
4. **安全增强**：添加密码加密存储
5. **错误日志**：完善错误日志记录

## 📞 技术支持

如果遇到问题，请检查：
1. 后端服务是否正常启动（访问：http://localhost:8080/loginCommit）
2. 前端服务是否正常启动（访问：http://localhost:5173）
3. 数据库连接是否正常
4. 网络连接是否正常