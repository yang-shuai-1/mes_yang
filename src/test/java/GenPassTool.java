import org.apache.shiro.crypto.hash.Md5Hash;

public class GenPassTool {
    public static void main(String[] args) {
        System.out.println("=== MES Password Verification ===");
        
        // admin验证
        String adminDb = "9d7281eeaebded0b091340cfa658a7e8";
        String adminCalc = new Md5Hash("adminNGY", "admin", 3).toHex();
        System.out.printf("admin: calc=%-32s db=%-32s match=%s%n", adminCalc, adminDb, adminCalc.equals(adminDb));
        
        // 如果不匹配, 说明admin的真实密码不是adminNGY
        if (!adminCalc.equals(adminDb)) {
            // 尝试其他常见密码
            String[] tries = {"admin", "123456", "admin123", "ngy", "password"};
            for (String p : tries) {
                String h = new Md5Hash(p, "admin", 3).toHex();
                if (h.equals(adminDb)) {
                    System.out.println("  -> admin真实密码是: " + p);
                    break;
                }
            }
        }
        
        System.out.println();
        System.out.println("=== 6个PDF用户验证 ===");
        String[] users = {"user101","user201","user301","user302","user401","user501"};
        String[] dbHash = {
            "597d69aebc236e6d611febddabc87a15",
            "7efd309f4a3983f08fdcd4d3801a34c6",
            "0bcd678e06587897a18dd7e2e496bbf5",
            "93ecd025c07fcc4791e63aabe52793e6",
            "3fe266dd83e0af7aeab5e6fdb9349501",
            "d1da9cebd268ee464c800afb074d4ed3"
        };
        
        boolean allMatch = true;
        for (int i = 0; i < users.length; i++) {
            String calc = new Md5Hash("123456", users[i], 3).toHex();
            boolean ok = calc.equals(dbHash[i]);
            if (!ok) allMatch = false;
            System.out.printf("%s: calc=%-32s db=%-32s %s%n", 
                users[i], calc, dbHash[i], ok ? "OK" : "FAIL");
        }
        
        System.out.println();
        if (allMatch) {
            System.out.println("所有用户密码正确, 均为: 123456");
        } else {
            System.out.println("存在不匹配! 以下是正确的密码哈希:");
            for (String u : users) {
                System.out.println(u + ": " + new Md5Hash("123456", u, 3).toHex());
            }
        }
        System.out.println();
        System.out.println("加密方式: Shiro " + Md5Hash.ALGORITHM_NAME);
        System.out.println("公式: new Md5Hash('123456', username, 3).toHex()");
    }
}
