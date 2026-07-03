import org.apache.shiro.crypto.hash.Md5Hash;

public class VerifyPass {
    public static void main(String[] args) {
        // 加密公式: new Md5Hash(明文密码, 用户名, 3).toHex()
        
        // 验证admin
        String adminHash = new Md5Hash("adminNGY", "admin", 3).toHex();
        System.out.println("admin 计算值: " + adminHash);
        System.out.println("admin 数据库: 9d7281eeaebded0b091340cfa658a7e8");
        System.out.println("匹配: " + adminHash.equals("9d7281eeaebded0b091340cfa658a7e8"));
        
        System.out.println();
        
        // 验证新建用户(密码123456)
        String[] users = {"user101","user201","user301","user302","user401","user501"};
        String[] dbHashes = {
            "597d69aebc236e6d611febddabc87a15",
            "7efd309f4a3983f08fdcd4d3801a34c6",
            "0bcd678e06587897a18dd7e2e496bbf5",
            "93ecd025c07fcc4791e63aabe52793e6",
            "3fe266dd83e0af7aeab5e6fdb9349501",
            "d1da9cebd268ee464c800afb074d4ed3"
        };
        
        for (int i = 0; i < users.length; i++) {
            String hash = new Md5Hash("123456", users[i], 3).toHex();
            boolean match = hash.equals(dbHashes[i]);
            System.out.println(users[i] + " 密码123456 → " + hash + " " + (match ? "✓" : "✗"));
        }
        
        System.out.println();
        System.out.println("加密方式: Shiro Md5Hash(明文, 用户名作为盐, 迭代3次) → 32位hex");
        System.out.println("所有用户真实密码: 123456");
    }
}
