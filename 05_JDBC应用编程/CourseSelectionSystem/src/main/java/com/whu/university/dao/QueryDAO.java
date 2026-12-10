package com.whu.university.dao;

import com.whu.university.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 业务查询（多表查询）数据访问对象。
 * 对应任务书要求：至少 2 条多表查询，此处提供 3 条（课表、班级名单+成绩、课程统计）。
 * 返回已格式化好的字符串列表，便于命令行直接打印。
 */
public class QueryDAO {

    /**
     * 多表查询 1：某学生某学期的课表（INNER JOIN 5 张表）。
     */
    public List<String> studentTimetable(String studentId, long semesterId) throws SQLException {
        String sql = """
                SELECT c.course_name, tc.class_id, ts.weekday, ts.start_section, ts.end_section,
                       ts.start_week, ts.end_week, r.building, r.room_number
                FROM enrollment e
                INNER JOIN teaching_class tc ON tc.class_id = e.class_id
                INNER JOIN course c ON c.course_id = tc.course_id
                INNER JOIN teaching_session ts ON ts.class_id = tc.class_id
                INNER JOIN classroom r ON r.classroom_id = ts.classroom_id
                WHERE e.student_id = ? AND tc.semester_id = ? AND e.status = 'SELECTED'
                ORDER BY ts.weekday, ts.start_section, tc.class_id
                """;
        List<String> rows = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ps.setLong(2, semesterId);
            try (ResultSet rs = ps.executeQuery()) {
                rows.add(String.format("%-10s %-10s %-6s %-8s %-10s %-8s %-10s %-8s",
                        "课程名", "教学班", "星期", "起始节", "结束节", "起始周", "结束周", "教室"));
                while (rs.next()) {
                    String room = rs.getString("building") + "-" + rs.getString("room_number");
                    rows.add(String.format("%-10s %-10d %-6d %-8d %-10d %-8d %-10d %-8s",
                            rs.getString("course_name"), rs.getLong("class_id"),
                            rs.getInt("weekday"), rs.getInt("start_section"), rs.getInt("end_section"),
                            rs.getInt("start_week"), rs.getInt("end_week"), room));
                }
            }
        }
        return rows;
    }

    /**
     * 多表查询 2：教学班有效选课名单与已发布成绩（LEFT JOIN 保留无成绩/未发布的学生）。
     */
    public List<String> classRoster(long classId) throws SQLException {
        String sql = """
                SELECT s.student_id, s.student_name, g.original_score, g.final_score
                FROM teaching_class tc
                INNER JOIN enrollment e ON e.class_id = tc.class_id AND e.status = 'SELECTED'
                INNER JOIN student s ON s.student_id = e.student_id
                LEFT JOIN grade g ON g.enrollment_id = e.enrollment_id AND g.publish_status = 'PUBLISHED'
                WHERE tc.class_id = ?
                ORDER BY s.student_id
                """;
        List<String> rows = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, classId);
            try (ResultSet rs = ps.executeQuery()) {
                rows.add(String.format("%-10s %-10s %-14s %-12s", "学号", "姓名", "平时总评", "最终成绩"));
                while (rs.next()) {
                    String original = rs.getBigDecimal("original_score") == null ? "NULL" : rs.getBigDecimal("original_score").toPlainString();
                    String finalScore = rs.getObject("final_score") == null ? "NULL" : rs.getInt("final_score") + "";
                    rows.add(String.format("%-10s %-10s %-14s %-12s",
                            rs.getString("student_id"), rs.getString("student_name"), original, finalScore));
                }
            }
        }
        return rows;
    }

    /**
     * 多表查询 3：按开课学院、课程统计选课人数、出分人数、平均分、及格率与免修人数（CTE + 聚合）。
     */
    public List<String> courseStatistics(long semesterId) throws SQLException {
        String sql = """
                WITH class_counts AS (
                    SELECT course_id, COUNT(*) AS class_count
                    FROM teaching_class
                    WHERE semester_id = ? AND status IN ('PUBLISHED','CLOSED')
                    GROUP BY course_id
                ), score_stats AS (
                    SELECT tc.course_id,
                           COUNT(e.enrollment_id) AS selected_count,
                           COUNT(g.final_score) AS graded_count,
                           ROUND(AVG(g.final_score), 2) AS average_score,
                           ROUND(100.0 * SUM(CASE WHEN g.final_score >= 60 THEN 1 ELSE 0 END)
                                        / NULLIF(COUNT(g.final_score), 0), 2) AS pass_rate_pct
                    FROM teaching_class tc
                    LEFT JOIN enrollment e ON e.class_id = tc.class_id AND e.status = 'SELECTED'
                    LEFT JOIN grade g ON g.enrollment_id = e.enrollment_id AND g.publish_status = 'PUBLISHED'
                    WHERE tc.semester_id = ? AND tc.status IN ('PUBLISHED','CLOSED')
                    GROUP BY tc.course_id
                ), exemption_stats AS (
                    SELECT course_id, COUNT(DISTINCT student_id) AS exemption_count
                    FROM exemption WHERE semester_id = ? GROUP BY course_id
                )
                SELECT co.college_name, c.course_id, c.course_name,
                       COALESCE(cc.class_count, 0) AS class_count,
                       COALESCE(ss.selected_count, 0) AS selected_count,
                       COALESCE(ss.graded_count, 0) AS graded_count,
                       ss.average_score, ss.pass_rate_pct,
                       COALESCE(es.exemption_count, 0) AS exemption_count
                FROM course c
                INNER JOIN college co ON co.college_id = c.college_id
                LEFT JOIN class_counts cc ON cc.course_id = c.course_id
                LEFT JOIN score_stats ss ON ss.course_id = c.course_id
                LEFT JOIN exemption_stats es ON es.course_id = c.course_id
                WHERE cc.course_id IS NOT NULL OR es.course_id IS NOT NULL
                ORDER BY c.course_id
                """;
        List<String> rows = new ArrayList<>();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, semesterId);
            ps.setLong(2, semesterId);
            ps.setLong(3, semesterId);
            try (ResultSet rs = ps.executeQuery()) {
                rows.add(String.format("%-16s %-8s %-12s %-8s %-10s %-8s %-10s %-10s %-6s",
                        "学院", "课程号", "课程名", "班级数", "选课人数", "出分人数", "平均分", "及格率%", "免修"));
                while (rs.next()) {
                    String avg = rs.getBigDecimal("average_score") == null ? "NULL" : rs.getBigDecimal("average_score").toPlainString();
                    String pass = rs.getBigDecimal("pass_rate_pct") == null ? "NULL" : rs.getBigDecimal("pass_rate_pct").toPlainString();
                    rows.add(String.format("%-16s %-8s %-12s %-8d %-10d %-8d %-10s %-10s %-6d",
                            rs.getString("college_name"), rs.getString("course_id"),
                            rs.getString("course_name"), rs.getInt("class_count"),
                            rs.getInt("selected_count"), rs.getInt("graded_count"),
                            avg, pass, rs.getInt("exemption_count")));
                }
            }
        }
        return rows;
    }
}
