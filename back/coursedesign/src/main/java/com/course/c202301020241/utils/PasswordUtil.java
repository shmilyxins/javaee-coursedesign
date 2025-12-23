package com.course.c202301020241.utils;

import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/**
 * 密码加密工具类
 * 使用BCrypt算法进行密码加密和验证
 *
 * BCrypt特点：
 * 1. 自适应哈希函数，可通过调整强度参数增加计算成本
 * 2. 每次加密都会生成随机盐值，相同密码每次加密结果不同
 * 3. 内置盐值管理，无需额外存储
 * 4. 抗彩虹表攻击
 */
public class PasswordUtil {

    // BCrypt密码编码器，强度设置为10（默认值，范围4-31，值越大计算越慢）
    private static final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(10);

    /**
     * 私有构造函数，防止实例化
     */
    private PasswordUtil() {
    }

    /**
     * 加密明文密码
     *
     * @param rawPassword 明文密码
     * @return 加密后的密文密码（包含盐值）
     * @throws IllegalArgumentException 如果密码为空
     */
    public static String encode(String rawPassword) {
        if (rawPassword == null || rawPassword.isEmpty()) {
            throw new IllegalArgumentException("密码不能为空");
        }
        return encoder.encode(rawPassword);
    }

    /**
     * 验证明文密码与密文密码是否匹配
     *
     * @param rawPassword     明文密码（用户输入的密码）
     * @param encodedPassword 密文密码（数据库中存储的密码）
     * @return true-密码匹配，false-密码不匹配
     */
    public static boolean matches(String rawPassword, String encodedPassword) {
        if (rawPassword == null || encodedPassword == null) {
            return false;
        }
        return encoder.matches(rawPassword, encodedPassword);
    }

    /**
     * 验证密文密码是否为有效的BCrypt哈希
     *
     * @param encodedPassword 密文密码
     * @return true-有效的BCrypt哈希，false-无效
     */
    public static boolean isValidBCryptHash(String encodedPassword) {
        if (encodedPassword == null || encodedPassword.isEmpty()) {
            return false;
        }
        // BCrypt哈希以$2a$、$2b$、$2y$开头
        return encodedPassword.matches("^\\$2[aby]\\$\\d{2}\\$.{53}$");
    }

    /**
     * 生成指定强度的BCrypt编码器
     * 注意：强度越高，加密/验证时间越长
     *
     * @param strength 强度参数，范围4-31，推荐10-12
     * @return BCryptPasswordEncoder实例
     */
    public static BCryptPasswordEncoder getEncoder(int strength) {
        if (strength < 4 || strength > 31) {
            throw new IllegalArgumentException("强度参数必须在4-31之间");
        }
        return new BCryptPasswordEncoder(strength);
    }

    /**
     * 获取默认的BCrypt编码器
     *
     * @return BCryptPasswordEncoder实例
     */
    public static BCryptPasswordEncoder getEncoder() {
        return encoder;
    }
}
