package com.course.c202301020241.utils;

import io.jsonwebtoken.*;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

/**
 * JWT工具类（适配JJWT 0.11.5+版本）
 * 提供JWT令牌的生成、验证、解析等功能
 */
@Component
public class JwtUtils {

    // 从配置文件注入密钥（新版要求密钥长度至少32位）
    @Value("${jwt.secret:defaultSecret1234567890abcdef1234567890abcdef}")
    private String secret;

    // 从配置文件注入过期时间（毫秒），默认12小时
    @Value("${jwt.expiration:43200000}")
    private long expiration;

    // 生成密钥对象（新版要求使用SecretKey而非字符串直接签名）
    private SecretKey getSecretKey() {
        // 确保secret长度足够（HS256至少需要32位），否则会抛出InvalidKeyException
        return Keys.hmacShaKeyFor(secret.getBytes());
    }

    /**
     * 生成token（新版签名方式调整）
     * @param username 用户名
     * @param userId 用户ID
     * @param role 用户角色
     * @return JWT令牌
     */
    public String generateToken(String username, Integer userId, Integer role) {
        Date issuedAt = new Date();
        Date expirationDate = new Date(issuedAt.getTime() + expiration);

        Map<String, Object> claims = new HashMap<>();
        claims.put("username", username);
        claims.put("userId", userId);
        claims.put("role", role);

        return Jwts.builder()
                .setClaims(claims)          // 注入自定义数据
                .setSubject(username)       // 设置主题
                .setIssuedAt(issuedAt)      // 签发时间
                .setExpiration(expirationDate) // 过期时间
                .signWith(getSecretKey(), SignatureAlgorithm.HS256) // 新版签名方式：传入SecretKey和算法
                .compact();
    }

    /**
     * 生成token（简化版本，只传入用户名）
     * @param username 用户名
     * @return JWT令牌
     */
    public String generateToken(String username) {
        return generateToken(username, null, null);
    }

    /**
     * 验证token并返回错误信息
     * @param token JWT令牌
     * @return 验证错误信息，null表示验证通过
     */
    public String validateToken(String token) {
        if (token == null || token.trim().isEmpty()) {
            return "token不能为空";
        }

        try {
            // 新版解析方式：使用密钥对象验证
            Jwts.parserBuilder()
                    .setSigningKey(getSecretKey()) // 设置签名密钥
                    .build()
                    .parseClaimsJws(token);
            return null; // 验证通过
        } catch (ExpiredJwtException e) {
            return "token已过期，请重新登录";
        } catch (JwtException e) {
            // 包含签名错误、格式错误等所有JWT相关异常
            return "token无效：" + e.getMessage();
        } catch (Exception e) {
            return "token验证异常：" + e.getMessage();
        }
    }

    /**
     * 从token提取用户名
     * @param token JWT令牌
     * @return 用户名，解析失败返回null
     */
    public String getUsernameFromToken(String token) {
        try {
            Claims claims = Jwts.parserBuilder()
                    .setSigningKey(getSecretKey())
                    .build()
                    .parseClaimsJws(token)
                    .getBody();
            return claims.get("username", String.class);
        } catch (Exception e) {
            return null; // 提取失败返回null
        }
    }

    /**
     * 从token提取用户ID
     * @param token JWT令牌
     * @return 用户ID，解析失败返回null
     */
    public Integer getUserIdFromToken(String token) {
        try {
            Claims claims = Jwts.parserBuilder()
                    .setSigningKey(getSecretKey())
                    .build()
                    .parseClaimsJws(token)
                    .getBody();
            return claims.get("userId", Integer.class);
        } catch (Exception e) {
            return null; // 提取失败返回null
        }
    }

    /**
     * 从token提取用户角色
     * @param token JWT令牌
     * @return 用户角色，解析失败返回null
     */
    public Integer getRoleFromToken(String token) {
        try {
            Claims claims = Jwts.parserBuilder()
                    .setSigningKey(getSecretKey())
                    .build()
                    .parseClaimsJws(token)
                    .getBody();
            return claims.get("role", Integer.class);
        } catch (Exception e) {
            return null; // 提取失败返回null
        }
    }

    /**
     * 获取token剩余过期时间（毫秒）
     * @param token JWT令牌
     * @return 剩余时间（毫秒），-1表示已过期或无效
     */
    public long getRemainingTime(String token) {
        try {
            Claims claims = Jwts.parserBuilder()
                    .setSigningKey(getSecretKey())
                    .build()
                    .parseClaimsJws(token)
                    .getBody();
            return claims.getExpiration().getTime() - System.currentTimeMillis();
        } catch (Exception e) {
            return -1; // 已过期或无效
        }
    }

    /**
     * 检查token是否即将过期（30分钟内）
     * @param token JWT令牌
     * @return true表示即将过期
     */
    public boolean isTokenExpiringSoon(String token) {
        long remainingTime = getRemainingTime(token);
        return remainingTime > 0 && remainingTime < 30 * 60 * 1000; // 30分钟
    }

    /**
     * 刷新token（生成新的token）
     * @param token 原始token
     * @return 新的JWT令牌
     */
    public String refreshToken(String token) {
        try {
            Claims claims = Jwts.parserBuilder()
                    .setSigningKey(getSecretKey())
                    .build()
                    .parseClaimsJws(token)
                    .getBody();

            String username = claims.get("username", String.class);
            Integer userId = claims.get("userId", Integer.class);
            Integer role = claims.get("role", Integer.class);

            return generateToken(username, userId, role);
        } catch (Exception e) {
            return null; // 原token无效，无法刷新
        }
    }
}
