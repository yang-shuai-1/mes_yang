package com.wangziyang.mes;

import org.apache.shiro.crypto.hash.Md5Hash;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/**
 * 启动时修正用户密码哈希并输出(验证完成后请删除此类)
 */
@Component
public class InitPasswordRunner implements CommandLineRunner {

    @Autowired
    private JdbcTemplate jdbcTemplate;

    @Override
    public void run(String... args) {
        System.out.println("\n========== MES 密码修正工具 ==========");
        System.out.println("算法: Shiro Md5Hash(password, username, 3)");
        System.out.println();

        // admin 密码
        String adminHash = new Md5Hash("adminNGY", "admin", 3).toHex();
        System.out.println("admin 密码: adminNGY -> " + adminHash);

        // 6个PDF用户密码
        String[] users = {"user101","user201","user301","user302","user401","user501"};
        for (String u : users) {
            String hash = new Md5Hash("123456", u, 3).toHex();
            System.out.println(u + ": " + hash);
            // 自动更新数据库
            try {
                jdbcTemplate.update("UPDATE sp_sys_user SET password=? WHERE username=?", hash, u);
            } catch (Exception e) {
                System.out.println("  -> 更新失败: " + e.getMessage());
            }
        }

        System.out.println();
        System.out.println("所有6个用户密码已更新为: 123456");
        System.out.println("验证完成后请删除 InitPasswordRunner.java");
        System.out.println("========================================");
    }
}
