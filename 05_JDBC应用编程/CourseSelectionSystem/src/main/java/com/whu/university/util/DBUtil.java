package com.whu.university.util;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * 数据库连接管理工具。
 *
 * <p>默认连接本机 Docker 中的 PostgreSQL 16 容器（端口 5432，库 university_teaching，
 * 用户名/密码均为 postgres）。可通过 JVM 系统属性覆盖：</p>
 * <pre>
 *   -Ddb.url=jdbc:postgresql://localhost:5432/university_teaching
 *   -Ddb.user=postgres
 *   -Ddb.password=postgres
 * </pre>
 */
public final class DBUtil {

    private static final String DEFAULT_URL =
            "jdbc:postgresql://localhost:5432/university_teaching";
    private static final String DEFAULT_USER = "postgres";
    private static final String DEFAULT_PASSWORD = "postgres";

    static {
        // JDBC 4 之后驱动可自动注册，这里显式加载以保证在旧环境也可靠。
        try {
            Class.forName("org.postgresql.Driver");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError("未找到 PostgreSQL 驱动（org.postgresql:postgresql）");
        }
    }

    private DBUtil() {
    }

    /** 获取一条新连接（自动提交，隔离级别为数据库默认 READ COMMITTED）。 */
    public static Connection getConnection() throws SQLException {
        String url = System.getProperty("db.url", DEFAULT_URL);
        String user = System.getProperty("db.user", DEFAULT_USER);
        String password = System.getProperty("db.password", DEFAULT_PASSWORD);
        return DriverManager.getConnection(url, user, password);
    }

    /** 安全回滚，忽略回滚过程中可能出现的异常。 */
    public static void rollbackQuietly(Connection conn) {
        if (conn != null) {
            try {
                conn.rollback();
            } catch (SQLException ignored) {
                // 回滚失败时通常连接已不可用，交由调用方处理。
            }
        }
    }

    /** 批量关闭资源，任一资源关闭异常均被忽略。 */
    public static void close(AutoCloseable... resources) {
        for (AutoCloseable r : resources) {
            if (r != null) {
                try {
                    r.close();
                } catch (Exception ignored) {
                    // 关闭异常不影响主流程。
                }
            }
        }
    }

    /** 关闭 Statement 集合。 */
    public static void closeStatements(Iterable<? extends Statement> statements) {
        if (statements == null) {
            return;
        }
        for (Statement s : statements) {
            close(s);
        }
    }
}
