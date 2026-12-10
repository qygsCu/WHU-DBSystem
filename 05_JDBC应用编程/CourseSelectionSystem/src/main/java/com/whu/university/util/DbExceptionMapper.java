package com.whu.university.util;

import java.sql.SQLException;

/**
 * 将 JDBC 抛出的 {@link SQLException} 映射为面向用户的中文提示。
 * 依据 PostgreSQL 的 SQLSTATE 区分唯一约束、外键、CHECK、非空等常见完整性错误。
 */
public final class DbExceptionMapper {

    private DbExceptionMapper() {
    }

    /** 返回适合直接打印给用户的友好信息。 */
    public static String friendlyMessage(SQLException e) {
        String state = e.getSQLState();
        if (state == null) {
            return "数据库访问异常：" + e.getMessage();
        }
        return switch (state) {
            case "23505" -> "唯一性约束冲突：" + friendlyConstraint(e) + "，数据已存在，不能重复插入。";
            case "23503" -> "外键约束冲突：引用的关联记录不存在，或存在关联数据导致无法删除。";
            case "23502" -> "非空约束冲突：存在必填字段未填写。";
            case "23514" -> "CHECK 约束冲突：字段取值不符合业务规则。";
            case "08001", "08006", "08004" -> "数据库连接失败，请确认 PostgreSQL 服务已启动、连接参数正确。";
            case "28P01" -> "数据库认证失败：用户名或密码错误。";
            case "3D000" -> "目标数据库不存在，请先执行 create_database.sql 创建 university_teaching 库。";
            case "40001" -> "事务冲突（串行化失败），请重试。";
            default -> "数据库错误 [SQLSTATE " + state + "]：" + e.getMessage();
        };
    }

    /** 从约束名中提取更易读的说明。 */
    private static String friendlyConstraint(SQLException e) {
        String msg = e.getMessage() == null ? "" : e.getMessage();
        // PostgreSQL 唯一冲突消息形如：duplicate key value violates unique constraint "xxx"
        int idx = msg.indexOf("constraint \"");
        if (idx >= 0) {
            int start = idx + "constraint \"".length();
            int end = msg.indexOf('"', start);
            if (end > start) {
                return msg.substring(start, end);
            }
        }
        return "字段";
    }
}
