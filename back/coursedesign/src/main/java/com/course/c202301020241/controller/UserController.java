package com.course.c202301020241.controller;

import com.course.c202301020241.model.User;
import com.course.c202301020241.model.UserInfo;
import com.course.c202301020241.service.OperationLogService;
import com.course.c202301020241.service.UserService;
import com.course.c202301020241.utils.JwtUtils;
import com.course.c202301020241.utils.Result;
import com.github.pagehelper.PageInfo;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.CrossOrigin;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.util.List;
import java.util.UUID;
import java.util.HashMap;
import java.util.Map;

@CrossOrigin
@RestController
@RequestMapping("/")
public class UserController {
    @Autowired
    private UserService userService;

    @Autowired
    private OperationLogService operationLogService;

    @Autowired
    private JwtUtils jwtUtils;

    /**
     * 从请求中提取JWT token
     * @param request HTTP请求对象
     * @return JWT token字符串，如果不存在返回null
     */
    private String extractToken(HttpServletRequest request) {
        if (request == null) {
            return null;
        }
        String authHeader = request.getHeader("Authorization");
        if (authHeader != null && authHeader.startsWith("Bearer ")) {
            return authHeader.substring(7); // 去掉 "Bearer " 前缀
        }
        return null;
    }

    @RequestMapping("/userInfoList")
    public Result userInfoList(){
        List<User> userList = userService.findAllUserWithInfo();
        return Result.ok().put("data", userList);
    }
    
    @RequestMapping("/getAllUserWithExamRecords")
    public Result getAllUserWithExamRecords(Integer pageSize, Integer pageNum){
        // 如果没有传递分页参数，返回所有数据
        if (pageSize == null || pageNum == null) {
            List<User> userList = userService.findAllUserWithExamRecords();
            return Result.ok().put("users", userList);
        }

        // 获取所有用户数据
        List<User> allUsers = userService.findAllUserWithExamRecords();
        int total = allUsers.size();

        // 计算起始位置
        int start = (pageNum - 1) * pageSize;
        int end = Math.min(start + pageSize, total);

        // 手动分页
        List<User> pageUsers = allUsers.subList(start, end);

        // 构建分页结果
        Map<String, Object> pageData = new HashMap<>();
        pageData.put("list", pageUsers);
        pageData.put("total", total);

        return Result.ok().put("users", pageData);
    }
    
    @RequestMapping("/user/searchUserWithExamRecords")
    public Result searchUserWithExamRecords(String keyword){
        List<User> userList = userService.searchUserWithExamRecords(keyword);
        return Result.ok().put("users", userList);
    }

    @RequestMapping("/userListByPage")
    public Result personListByPage(int pageNum, int pageSize){
        PageInfo<User> personList = userService.getAllUserByPage(pageNum, pageSize);

        return Result.ok().put("data", personList);
    }

    @RequestMapping("/deleteUserById")
    public Result deleteUserById(int id, HttpServletRequest request){
        // 获取当前操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        User user = userService.findUserById(id);
        String targetUsername = user != null ? user.getUsername() : null;

        int result = userService.deleteUserAndUserInfo(id);
        if (result > 0) {
            // 记录日志：操作者为当前登录用户，被操作者为被删除的用户
            operationLogService.logSuccess(operatorUserId, operatorUsername, "DELETE", "用户", "删除用户", id, targetUsername);
            return Result.ok("删除成功");
        }
        operationLogService.logFailure(operatorUserId, operatorUsername, "DELETE", "用户", "删除用户失败，ID: " + id);
        return Result.error("删除失败");
    }

    @RequestMapping("/updateUser")
    public Result updateUser(int id, String username, String password, String email, String phone, String realName,String avatar,int gender, HttpServletRequest request){
        // 获取当前操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        User user = userService.findUserById(id);
        String targetUsername = user != null ? user.getUsername() : username;

        user.setUsername(username);
        user.setPassword(password);
        user.setEmail(email);
        user.setPhone(phone);
        UserInfo userInfo = new UserInfo();
        userInfo.setUserId(id);
        userInfo.setRealName(realName);
        userInfo.setAvatar(avatar);
        userInfo.setGender(gender);
        user.setUserInfo(userInfo);
        int result = userService.updateUser(user);
        if (result > 0) {
            // 记录日志：操作者为当前登录用户，被操作者为被修改的用户
            operationLogService.logSuccess(operatorUserId, operatorUsername, "UPDATE", "用户", "修改用户信息", id, targetUsername);
            return Result.ok("修改成功");
        }
        operationLogService.logFailure(operatorUserId, operatorUsername, "UPDATE", "用户", "修改用户信息失败");
        return Result.error("修改失败");
    }

    @RequestMapping("/uploadCommit")
    public Result uploadCommit(MultipartFile file){
        File file1 = new File("d:/upload/");
        if (!file1.exists()) {
            file1.mkdirs();
        }
        String fileName = UUID.randomUUID().toString() + file.getOriginalFilename();
        try {
            file.transferTo(new File(file1, fileName));
            return Result.ok("上传成功").put("data", fileName);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("上传失败");
        }
    }
    
    @RequestMapping("/findUserById")
    public Result findUserById(int id){
        User user = userService.findUserById(id);
        if (user == null) {
            return Result.ok().put("data", null);
        }
        return Result.ok().put("data", user);
    }
    
    @RequestMapping("/searchUser")
    public Result searchUser(String keyword){
        List<User> userList = userService.searchUserByKey(keyword);
        return Result.ok().put("data", userList);
    }

    /**
     * 获取用户详细信息，包含完整的userInfo关联数据
     */
    @RequestMapping("/getUserDetail")
    public Result getUserDetail(Integer userId){
        try {
            User user = userService.findUserWithCompleteInfo(userId);
            if (user != null) {
                return Result.ok("获取用户详情成功").put("data", user);
            } else {
                return Result.error("用户不存在");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取用户详情失败");
        }
    }

    /**
     * 批量修改用户状态
     */
    @RequestMapping("/batchUpdateUserStatus")
    public Result batchUpdateUserStatus(String ids, String status) {
        try {
            // 参数验证
            if (ids == null || ids.trim().isEmpty()) {
                return Result.error("用户ID列表不能为空");
            }
            if (status == null || status.trim().isEmpty()) {
                return Result.error("状态值不能为空");
            }

            // 解析ID列表
            String[] idArray = ids.split(",");
            List<Integer> idList = new java.util.ArrayList<>();
            for (String idStr : idArray) {
                try {
                    idList.add(Integer.parseInt(idStr.trim()));
                } catch (NumberFormatException e) {
                    return Result.error("无效的用户ID: " + idStr);
                }
            }

            if (idList.isEmpty()) {
                return Result.error("没有有效的用户ID");
            }

            // 转换状态字符串为数字
            int statusValue = "启用".equals(status) ? 1 : 0;

            int result = userService.batchUpdateUserStatus(idList, statusValue);
            if (result > 0) {
                return Result.ok("成功修改 " + result + " 个用户的状态");
            } else {
                return Result.error("批量修改状态失败，未找到匹配的用户");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("批量修改状态失败：" + e.getMessage());
        }
    }

    /**
     * 修改单个用户状态
     */
    @RequestMapping("/updateUserStatus")
    public Result updateUserStatus(Integer id, String status) {
        try {
            // 转换状态字符串为数字
            int statusValue = "启用".equals(status) ? 1 : 0;

            int result = userService.updateUserStatus(id, statusValue);
            if (result > 0) {
                return Result.ok("状态修改成功");
            } else {
                return Result.error("状态修改失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("状态修改失败：" + e.getMessage());
        }
    }

    /**
     * 分页获取管理员列表
     */
    @RequestMapping("/user/getAdminsByPage")
    public Result getAdminsByPage(Integer pageNum, Integer pageSize) {
        try {
            if (pageNum == null || pageNum <= 0) {
                pageNum = 1;
            }
            if (pageSize == null || pageSize <= 0) {
                pageSize = 10;
            }

            Map<String, Object> result = userService.getAdminsByPage(pageNum, pageSize);
            return Result.ok().put("data", result);
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("获取管理员列表失败：" + e.getMessage());
        }
    }

    /**
     * 添加管理员
     */
    @RequestMapping("/user/addAdmin")
    public Result addAdmin(@RequestBody Map<String, Object> params, HttpServletRequest request) {
        // 获取当前操作者信息
        String operatorUsername = "未知用户";
        Integer operatorUserId = null;
        try {
            String token = extractToken(request);
            if (token != null) {
                operatorUsername = jwtUtils.getUsernameFromToken(token);
                operatorUserId = jwtUtils.getUserIdFromToken(token);
            }
        } catch (Exception e) {
            System.err.println("获取操作者信息失败: " + e.getMessage());
        }

        String username = (String) params.get("username");
        try {
            String password = (String) params.get("password");
            String email = (String) params.get("email");
            String phone = (String) params.get("phone");
            Integer role = (Integer) params.get("role");
            String realName = (String) params.get("realName");
            Integer gender = (Integer) params.get("gender");
            String avatar = (String) params.get("avatar");

            // 参数验证
            if (username == null || username.trim().isEmpty()) {
                return Result.error("用户名不能为空");
            }
            if (password == null || password.trim().isEmpty()) {
                return Result.error("密码不能为空");
            }
            if (email == null || email.trim().isEmpty()) {
                return Result.error("邮箱不能为空");
            }
            if (phone == null || phone.trim().isEmpty()) {
                return Result.error("手机号不能为空");
            }

            // 创建管理员用户对象
            User admin = new User();
            admin.setUsername(username.trim());
            admin.setPassword(password.trim());
            admin.setEmail(email.trim());
            admin.setPhone(phone.trim());
            admin.setRole(role != null ? role : 0); // 默认为管理员角色

            // 如果有用户详细信息，创建UserInfo对象
            if (realName != null || gender != null || avatar != null) {
                UserInfo userInfo = new UserInfo();
                userInfo.setRealName(realName);
                userInfo.setGender(gender != null ? gender : 0);
                userInfo.setAvatar(avatar);
                admin.setUserInfo(userInfo);
            }

            // 调用服务层添加管理员
            int result = userService.addAdmin(admin);
            if (result > 0) {
                // 记录日志：操作者为当前登录用户，被操作者为新添加的管理员
                operationLogService.logSuccess(operatorUserId, operatorUsername, "ADD", "用户", "添加管理员", admin.getId(), admin.getUsername());
                return Result.ok("添加管理员成功").put("data", admin.getId());
            } else {
                operationLogService.logFailure(operatorUserId, operatorUsername, "ADD", "用户", "添加管理员失败");
                return Result.error("添加管理员失败");
            }
        } catch (RuntimeException e) {
            operationLogService.logFailure(operatorUserId, operatorUsername, "ADD", "用户", "添加管理员失败：" + e.getMessage());
            return Result.error(e.getMessage());
        } catch (Exception e) {
            e.printStackTrace();
            operationLogService.logFailure(operatorUserId, operatorUsername, "ADD", "用户", "添加管理员失败：" + e.getMessage());
            return Result.error("添加管理员失败：" + e.getMessage());
        }
    }

    /**
     * 删除用户（用于管理员管理）
     */
    @RequestMapping("/user/deleteUser")
    public Result deleteUser(Integer id) {
        try {
            int result = userService.deleteUserAndUserInfo(id);
            if (result > 0) {
                return Result.ok("删除成功");
            } else {
                return Result.error("删除失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("删除失败：" + e.getMessage());
        }
    }

    /**
     * 更新用户详细信息（真实姓名、性别、头像）
     */
    @RequestMapping("/updateUserInfo")
    public Result updateUserInfo(@RequestBody Map<String, Object> params) {
        try {
            Integer userId = (Integer) params.get("userId");
            String realName = (String) params.get("realName");
            Integer gender = (Integer) params.get("gender");
            String avatar = (String) params.get("avatar");

            if (userId == null) {
                return Result.error("用户ID不能为空");
            }

            // 检查用户信息是否存在
            User user = userService.findUserById(userId);
            if (user == null) {
                return Result.error("用户不存在");
            }

            // 创建或更新UserInfo
            UserInfo userInfo = new UserInfo();
            userInfo.setUserId(userId);
            userInfo.setRealName(realName != null ? realName : "");
            userInfo.setGender(gender != null ? gender : 2);
            userInfo.setAvatar(avatar != null ? avatar : "");

            int result = userService.updateUserInfo(userInfo);
            if (result > 0) {
                return Result.ok("更新用户信息成功");
            } else {
                return Result.error("更新用户信息失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            return Result.error("更新用户信息失败：" + e.getMessage());
        }
    }
}