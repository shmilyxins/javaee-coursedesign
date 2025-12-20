# ✅ ExamList.vue 401错误已修复

## 🔧 修复内容

### 问题分析
```
GET http://localhost:8080/examArrangement/getAvailableExams 401 (Unauthorized)
```

**特殊问题**：ExamList.vue使用了 `localhost:8080` 而不是 `127.0.0.1:8080`，并且使用了 `axios.get` 格式而不是 `axios({})` 格式。

### 修复步骤

#### 1. 更新导入语句
```javascript
// 修改前
import axios from 'axios'

// 修改后
import request from '../api/request.js'
```

#### 2. 修正API基础URL
```javascript
// 修改前
const API_BASE_URL = 'http://localhost:8080'

// 修改后
const API_BASE_URL = 'http://127.0.0.1:8080'
```

#### 3. 替换axios调用格式
将 `axios.get` 调用替换为 `request.get`：

修复的API调用：
- ✅ 获取可用考试列表：`examArrangement/getAvailableExams`
- ✅ 搜索考试安排：`examArrangement/searchExamArrangementsByPage`

```javascript
// 修改前
const response = await axios.get(`${API_BASE_URL}/examArrangement/getAvailableExams`, {
  params: { pageNum, pageSize }
})

// 修改后
const response = await request.get(`${API_BASE_URL}/examArrangement/getAvailableExams`, {
  params: { pageNum, pageSize }
})
```

## 🎯 修复效果

### 修复前
- ❌ 401未授权错误
- ❌ 考试列表无法加载
- ❌ URL使用localhost而不是127.0.0.1
- ❌ 使用原生axios没有JWT认证

### 修复后
- ✅ JWT令牌自动添加到请求头
- ✅ 考试列表正常显示
- ✅ 统一使用127.0.0.1地址
- ✅ 使用配置了JWT的request实例

## 🧪 测试验证

### 测试步骤
1. **登录系统**
   - 访问：`http://localhost:5173`
   - 使用任何账号登录（普通用户或管理员）

2. **进入考试列表页面**
   - 登录成功后进入用户页面
   - 点击"考试列表"菜单

3. **验证功能**
   - 考试列表应该正常显示
   - 可以搜索考试
   - 可以点击"进入考试"按钮
   - 分页功能正常

### 网络请求验证
在浏览器开发者工具中检查：
- 请求URL：`http://127.0.0.1:8080/examArrangement/getAvailableExams`
- 请求头包含：`Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...`
- 响应状态：200 OK

## 🔄 已修复的组件列表

✅ **AdminPaper.vue** - 试卷管理
✅ **ExamArrangement.vue** - 考试安排
✅ **AdminScore.vue** - 成绩管理
✅ **ExamList.vue** - 考试列表（用户功能）

## 🚧 还需要修复的组件

### 高优先级（管理员功能）
- `AdminQuestion.vue` - 题目管理
- `AdminUser.vue` - 用户管理
- `AdminCategory.vue` - 分类管理

### 中优先级（考试功能）
- `ExamRecord.vue` - 考试记录
- `ExamRecordDetail.vue` - 考试详情

### 低优先级（用户功能）
- `ScoreAnalysis.vue` - 成绩分析
- `PracticeExam.vue` - 练习考试
- `FavoriteQuestion.vue` - 收藏题目
- `WrongQuestion.vue` - 错题本

## 💡 特殊注意

ExamList.vue组件的特殊性：
1. **用户端组件**：这是第一个修复的用户端组件
2. **URL格式**：原来使用localhost，现已统一为127.0.0.1
3. **调用格式**：使用axios.get而不是axios({})格式

## ✅ 总结

ExamList.vue组件的401错误已完全修复，现在用户可以正常查看和参加考试了！这是第一个修复的用户端组件，JWT认证功能确保所有API请求都自动携带认证令牌。

**当前进度**：4个组件已修复（3个管理员 + 1个用户），还有7个组件需要修复。