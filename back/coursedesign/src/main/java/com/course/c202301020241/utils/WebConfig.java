package com.course.c202301020241.utils;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * Web配置类：注册拦截器、配置跨域等
 * 实现JWT认证拦截和CORS跨域配置
 */
@Configuration
public class WebConfig implements WebMvcConfigurer {

    @Autowired
    private JwtInterceptor jwtInterceptor;

    /**
     * 注册拦截器并配置拦截规则
     * 根据中医药知识测试系统的业务需求配置路径拦截
     */
    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(jwtInterceptor)
                // 需要JWT认证的路径
                .addPathPatterns(
                    // 用户相关接口
                    "/userinfobyusername",
                    "/updateUserInfo",
                    "/getUserByToken",

                    // 题库管理相关接口
                    "/question/**",
                    "/questionCategory/**",

                    // 试卷和考试相关接口
                    "/paper/**",
                    "/examArrangement/**",
                    "/examRecord/**",

                    // 成绩和统计相关接口
                    "/score/**",
                    "/statistics/**",

                    // 管理员专属接口
                    "/admin/**"
                )
                // 排除不需要JWT认证的公开接口
                .excludePathPatterns(
                    // 用户认证相关
                    "/loginCommit",
                    "/logincommit",
                    "/registerCommit",
                    "/registercommit",
                    "/registeruser",

                    // 用户仪表板相关（通过userId参数访问）
                    "/dashboard/**",

                    // 用户成绩查询（通过userId参数访问）
                    "/score/getUserScores",
                    "/score/getAllScores",

                    // 章节练习题目获取（通过userId参数访问）
                    "/getQuestionsByCondition",

                    // 公开访问接口
                    "/home/**",
                    "/public/**",
                    "/index/**",

                    // 系统健康检查和静态资源
                    "/health/**",
                    "/static/**",
                    "/css/**",
                    "/js/**",
                    "/images/**",
                    "/favicon.ico"
                );
    }

    /**
     * 配置跨域（前后端分离项目必备）
     * 支持Vue前端与Spring Boot后端的跨域通信
     */
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/**")
                // 允许的前端域名，生产环境应该配置具体域名
                .allowedOriginPatterns("*")
                // 允许的HTTP方法
                .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS", "PATCH")
                // 允许的请求头
                .allowedHeaders(
                    "Authorization",
                    "Content-Type",
                    "X-Requested-With",
                    "Accept",
                    "Origin",
                    "Access-Control-Request-Method",
                    "Access-Control-Request-Headers"
                )
                // 暴露给前端的响应头
                .exposedHeaders(
                    "Authorization",
                    "X-Token-Refresh-Needed",
                    "X-Total-Count"
                )
                // 是否允许携带凭证（cookies等）
                .allowCredentials(true)
                // 预检请求的缓存时间（秒）
                .maxAge(3600);
    }

    /**
     * 配置静态资源映射
     * 将 /upload/** URL 映射到本地文件系统 d:/upload/ 目录
     * 用于显示用户上传的头像等文件
     */
    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        // 映头像文件路径
        registry.addResourceHandler("/upload/**")
                .addResourceLocations("file:d:/upload/");

        // 可以继续添加其他静态资源映射
        // registry.addResourceHandler("/images/**")
        //         .addResourceLocations("file:d:/images/");
    }
}
