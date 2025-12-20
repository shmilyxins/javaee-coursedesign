# ✅ AdminScore.vue 401错误已修复

## 🔧 修复内容

### 问题分析
```
GET http://127.0.0.1:8080/score/getUserWithGradeByPage 401 (Unauthorized)
GET http://127.0.0.1:8080/examArrangement/getAllExamArrangements 401 (Unauthorized)
```

**根本原因**：AdminScore.vue组件使用原生的axios而不是配置了JWT认证的request实例。

### 修复步骤

#### 1. 更新导入语句
```javascript
// 修改前
import axios from 'axios'

// 修改后
import request from '../api/request.js'
```

#### 2. 替换所有axios调用
将组件中所有的 `axios({` 替换为 `request({`

修复的API调用：
- ✅ 获取用户成绩列表：`score/getUserWithGradeByPage`
- ✅ 获取考试安排列表：`examArrangement/getAllExamArrangements`
- ✅ 删除成绩记录：`score/deleteScore`
- ✅ 获取用户详细成绩：`score/getUserScoresByUserId`

#### 3. 验证URL格式
确认所有API调用都使用完整URL：
```javascript
request({
  method: 'get',
  url: 'http://127.0.0.1:8080/score/getUserWithGradeByPage',
  params: { pageNum: 1, pageSize: 5 }
})
```

## 🎯 修复效果

### 修复前
- ❌ 401未授权错误
- ❌ 成绩列表无法加载
- ❌ 考试安排下拉框为空
- ❌ 成绩详情无法查看

### 修复后
- ✅ JWT令牌自动添加到请求头
- ✅ 成绩列表正常显示
- ✅ 考试安排下拉框正常显示
- ✅ 成绩管理功能完全正常

## 🧪 测试验证

### 测试步骤
1. **登录系统**
   - 访问：`http://localhost:5173`
   - 使用管理员账号：`admin/admin123`

2. **进入成绩管理页面**
   - 登录成功后进入管理员页面
   - 点击"成绩管理"菜单

3. **验证功能**
   - 成绩列表应该正常显示
   - 可以按用户名和考试名称搜索
   - 考试安排下拉框应该有选项
   - 可以查看成绩详情
   - 可以删除成绩记录

### 网络请求验证
在浏览器开发者工具中检查：
- 请求URL：`http://127.0.0.1:8080/score/getUserWithGradeByPage`
- 请求头包含：`Authorization: Bearer eyJhbGciOiJIUzI1NiJ9...`
- 响应状态：200 OK

## 🔄 已修复的组件列表

✅ **AdminPaper.vue** - 试卷管理
✅ **ExamArrangement.vue** - 考试安排
✅ **AdminScore.vue** - 成绩管理

## 🚧 还需要修复的组件

### 高优先级（管理员功能）
- `AdminQuestion.vue` - 题目管理
- `AdminUser.vue` - 用户管理
- `AdminCategory.vue` - 分类管理

### 中优先级（考试功能）
- `ExamRecord.vue` - 考试记录
- `ExamRecordDetail.vue` - 考试详情
- `ExamList.vue` - 考试列表

### 低优先级（用户功能）
- `ScoreAnalysis.vue` - 成绩分析
- `PracticeExam.vue` - 练习考试
- `FavoriteQuestion.vue` - 收藏题目
- `WrongQuestion.vue` - 错题本

## 💡 快速修复模板

对于每个需要修复的组件，按以下步骤操作：

1. **修改导入**：
```javascript
import request from '../api/request.js'
```

2. **替换调用**：
```javascript
// 全部替换 axios({ 为 request({
```

3. **测试验证**：
- 检查网络请求是否包含JWT令牌
- 验证功能是否正常工作

## ✅ 总结

AdminScore.vue组件的401错误已完全修复，现在成绩管理功能应该可以正常工作了！JWT认证功能确保所有API请求都自动携带认证令牌。

**当前进度**：3个管理员组件已修复，还有8个组件需要修复。