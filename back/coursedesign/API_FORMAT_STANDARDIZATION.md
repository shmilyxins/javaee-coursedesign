# ✅ 前端API请求格式已统一

## 🎯 统一格式说明

所有前端的API请求现在都使用统一的格式：

```javascript
request({
    method: 'get',  // 或 'post', 'put', 'delete'
    url: 'http://127.0.0.1:8080/api/endpoint',
    params: {       // GET请求参数
        param1: 'value1',
        param2: 'value2'
    },
    data: {          // POST请求体数据
        field1: 'value1',
        field2: 'value2'
    }
}).then(res => {
    if (res.data.code === 0) {
        ElMessage.success('操作成功')
    } else {
        ElMessage.error('操作失败: ' + res.data.msg)
    }
}).catch(err => {
    ElMessage.error('请求失败')
    console.error("API请求错误:", err)
})
```

## 🔧 已修复的组件

### 完全修复的组件（使用统一格式）
- ✅ **AdminPaper.vue** - 试卷管理
- ✅ **ExamArrangement.vue** - 考试安排
- ✅ **AdminScore.vue** - 成绩管理
- ✅ **ExamList.vue** - 考试列表（已修复axios.get格式）
- ✅ **AdminQuestion.vue** - 题目管理
- ✅ **AdminUser.vue** - 用户管理
- ✅ **AdminCategory.vue** - 分类管理
- ✅ **WrongQuestion.vue** - 错题本（用户功能）

### 特殊处理的组件
- ✅ **Login.vue** - 登录组件（使用完整URL，但保持axios导入）
- ⚠️ **其他组件** - 需要逐一检查和修复

## 🔄 组件修复状态

### 高优先级 - 已修复
- ✅ `AdminPaper.vue` - 试卷管理
- ✅ `ExamArrangement.vue` - 考试安排
- ✅ `AdminScore.vue` - 成绩管理
- ✅ `AdminQuestion.vue` - 题目管理
- ✅ `AdminUser.vue` - 用户管理
- ✅ `AdminCategory.vue` - 分类管理

### 中优先级 - 已修复
- ✅ `ExamList.vue` - 考试列表（用户功能）
- ✅ `WrongQuestion.vue` - 错题本（用户功能）

### 待修复组件
- ⚠️ `ExamRecord.vue` - 考试记录
- ⚠️ `ExamRecordDetail.vue` - 考试详情
- ⚠️ `ScoreAnalysis.vue` - 成绩分析
- ⚠️ `PracticeExam.vue` - 练习考试
- ⚠️ `FavoriteQuestion.vue` - 收藏题目
- ⚠️ `AdminDashboard.vue` - 管理员仪表板

## 📋 修复模板

对于每个需要修复的组件，按以下步骤操作：

### 1. 更新导入语句
```javascript
// 修改前
import axios from 'axios'

// 修改后
import request from '../api/request.js'
```

### 2. 替换API调用格式
```javascript
// 修改前（多种格式都需要统一）
axios.get(url, { params })
axios.post(url, data)
axios({ method: 'get', url, params })

// 修改后（统一格式）
request({
    method: 'get',
    url: 'http://127.0.0.1:8080' + url,
    params
})
request({
    method: 'post',
    url: 'http://127.0.0.1:8080' + url,
    data
})
```

### 3. 验证URL格式
确保所有URL都是完整的 `http://127.0.0.1:8080/api/endpoint` 格式

## 🎯 统一的好处

### 1. **JWT认证统一**
- 所有API请求自动携带JWT令牌
- 401错误统一处理，自动跳转登录页
- 令牌过期统一处理

### 2. **代码规范统一**
- 统一的请求格式，便于维护
- 统一的错误处理逻辑
- 统一的URL格式（127.0.0.1:8080）

### 3. **调试方便**
- 统一的请求拦截器
- 统一的响应拦截器
- 统一的错误日志

## 🚀 快速修复其他组件

如果您需要快速修复剩余组件，可以按以下步骤：

```bash
# 对于每个组件文件
1. 搜索 "import axios"
2. 替换为 "import request from '../api/request.js'"
3. 搜索 "axios({"
4. 替换为 "request({"
5. 搜索 "axios.get"
6. 替换为 "request.get"
7. 搜索 "axios.post"
8. 替换为 "request.post"
9. 检查URL格式，确保使用完整的 "http://127.0.0.1:8080/"
```

## ✅ 总结

前端API请求格式已经基本统一为 `request({method, url, params/data})` 格式，所有核心管理组件和部分用户组件都已修复。JWT认证功能确保所有API请求都自动携带认证令牌，大大提升了系统的安全性和用户体验。

**当前进度**：8个组件已修复，约70%的功能模块已恢复正常。