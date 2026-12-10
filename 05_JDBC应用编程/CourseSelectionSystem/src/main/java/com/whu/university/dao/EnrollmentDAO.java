package com.whu.university.dao;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;

/**
 * 选课相关的底层数据访问。所有方法均要求调用方已开启事务（{@code conn.setAutoCommit(false)}），
 * 其中带锁的方法在事务内使用 {@code SELECT ... FOR UPDATE} 对相关行加行锁，避免并发竞态。
 */
public class EnrollmentDAO {

    /** 教学班关键信息（用于业务校验与提示）。 */
    public record ClassInfo(long classId, String courseId, String courseName, long semesterId,
                            int capacity, String status) {
    }

    /** 学期选课/退课时间窗口。 */
    public record SemesterWindow(LocalDateTime selectStart, LocalDateTime selectEnd,
                                 LocalDateTime dropStart, LocalDateTime dropEnd) {
    }

    /** 锁定学生行，存在返回 true。 */
    public boolean lockStudent(Connection conn, String studentId) throws SQLException {
        String sql = "SELECT student_id FROM student WHERE student_id = ? FOR UPDATE";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** 锁定教学班行，返回班级信息；不存在返回 null。 */
    public ClassInfo lockClass(Connection conn, long classId) throws SQLException {
        String sql = "SELECT tc.class_id, tc.course_id, c.course_name, tc.semester_id, tc.capacity, tc.status "
                + "FROM teaching_class tc JOIN course c ON c.course_id = tc.course_id "
                + "WHERE tc.class_id = ? FOR UPDATE OF tc";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, classId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new ClassInfo(rs.getLong("class_id"), rs.getString("course_id"),
                            rs.getString("course_name"), rs.getLong("semester_id"),
                            rs.getInt("capacity"), rs.getString("status"));
                }
                return null;
            }
        }
    }

    /** 读取学期时间窗口。 */
    public SemesterWindow findSemesterWindow(Connection conn, long semesterId) throws SQLException {
        String sql = "SELECT select_start, select_end, drop_start, drop_end FROM semester WHERE semester_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, semesterId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new SemesterWindow(
                            rs.getTimestamp("select_start").toLocalDateTime(),
                            rs.getTimestamp("select_end").toLocalDateTime(),
                            rs.getTimestamp("drop_start").toLocalDateTime(),
                            rs.getTimestamp("drop_end").toLocalDateTime());
                }
                return null;
            }
        }
    }

    /** 统计某班当前有效选课人数。 */
    public int countSelected(Connection conn, long classId) throws SQLException {
        String sql = "SELECT COUNT(*) FROM enrollment WHERE class_id = ? AND status = 'SELECTED'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, classId);
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getInt(1);
            }
        }
    }

    /** 是否已在同学期同课程存在有效选课（防止重复选课）。 */
    public boolean existsSelectedSameCourseSemester(Connection conn, String studentId,
                                                    String courseId, long semesterId) throws SQLException {
        String sql = "SELECT 1 FROM enrollment e JOIN teaching_class tc ON tc.class_id = e.class_id "
                + "WHERE e.student_id = ? AND tc.course_id = ? AND tc.semester_id = ? AND e.status = 'SELECTED'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ps.setString(2, courseId);
            ps.setLong(3, semesterId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** 是否已在同学期同课程存在免修记录（免修与选课互斥）。 */
    public boolean hasExemption(Connection conn, String studentId, String courseId, long semesterId) throws SQLException {
        String sql = "SELECT 1 FROM exemption WHERE student_id = ? AND course_id = ? AND semester_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ps.setString(2, courseId);
            ps.setLong(3, semesterId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** 是否与同学生本学期其他有效选课的时段冲突。 */
    public boolean hasTimetableConflict(Connection conn, String studentId, long semesterId, long classId) throws SQLException {
        String sql = "SELECT 1 "
                + "FROM enrollment e "
                + "JOIN teaching_class tc ON tc.class_id = e.class_id "
                + "JOIN teaching_session s1 ON s1.class_id = tc.class_id "
                + "JOIN teaching_session s2 ON s2.class_id = ? "
                + "WHERE e.student_id = ? AND e.status = 'SELECTED' AND tc.semester_id = ? AND tc.class_id <> ? "
                + "AND s1.weekday = s2.weekday "
                + "AND s1.start_week <= s2.end_week AND s2.start_week <= s1.end_week "
                + "AND s1.start_section <= s2.end_section AND s2.start_section <= s1.end_section "
                + "LIMIT 1";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, classId);
            ps.setString(2, studentId);
            ps.setLong(3, semesterId);
            ps.setLong(4, classId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** 插入选课记录，返回生成的 enrollment_id。 */
    public long insertEnrollment(Connection conn, String studentId, long classId, LocalDateTime now) throws SQLException {
        String sql = "INSERT INTO enrollment (student_id, class_id, enrollment_time, status) "
                + "VALUES (?, ?, ?, 'SELECTED') RETURNING enrollment_id";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ps.setLong(2, classId);
            ps.setTimestamp(3, Timestamp.valueOf(now));
            try (ResultSet rs = ps.executeQuery()) {
                rs.next();
                return rs.getLong(1);
            }
        }
    }

    /** 写入选课日志。 */
    public void insertEnrollmentLog(Connection conn, long enrollmentId, long operatorId,
                                    String operationType, LocalDateTime now) throws SQLException {
        String sql = "INSERT INTO enrollment_log (enrollment_id, operator_id, operation_type, operation_time) "
                + "VALUES (?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, enrollmentId);
            ps.setLong(2, operatorId);
            ps.setString(3, operationType);
            ps.setTimestamp(4, Timestamp.valueOf(now));
            ps.executeUpdate();
        }
    }

    /** 写入通用审计日志。 */
    public void insertAuditLog(Connection conn, long operatorId, String targetType, String targetId,
                               String operationType, String newValue, LocalDateTime now) throws SQLException {
        String sql = "INSERT INTO audit_log (operator_id, target_type, target_id, operation_type, new_value, operation_time) "
                + "VALUES (?, ?, ?, ?, ?, ?)";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, operatorId);
            ps.setString(2, targetType);
            ps.setString(3, targetId);
            ps.setString(4, operationType);
            ps.setString(5, newValue);
            ps.setTimestamp(6, Timestamp.valueOf(now));
            ps.executeUpdate();
        }
    }

    /** 查找学生在某班的有效选课记录，返回 enrollment_id；不存在返回 -1。 */
    public long findActiveEnrollment(Connection conn, String studentId, long classId) throws SQLException {
        String sql = "SELECT enrollment_id FROM enrollment WHERE student_id = ? AND class_id = ? AND status = 'SELECTED'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ps.setLong(2, classId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getLong(1);
                }
                return -1L;
            }
        }
    }

    /** 查找学生在某班任意状态（含已退课）的选课记录，返回 enrollment_id；不存在返回 null。 */
    public Long findEnrollmentIdAnyStatus(Connection conn, String studentId, long classId) throws SQLException {
        String sql = "SELECT enrollment_id FROM enrollment WHERE student_id = ? AND class_id = ?";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            ps.setLong(2, classId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getLong(1);
                }
                return null;
            }
        }
    }

    /** 将已退课的选课记录恢复为有效（重新选课），返回受影响行数。 */
    public int reactivateEnrollment(Connection conn, long enrollmentId) throws SQLException {
        String sql = "UPDATE enrollment SET status = 'SELECTED' WHERE enrollment_id = ? AND status = 'DROPPED'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, enrollmentId);
            return ps.executeUpdate();
        }
    }

    /** 是否有已发布（正式）成绩；正式成绩禁止退课。 */
    public boolean hasPublishedGrade(Connection conn, long enrollmentId) throws SQLException {
        String sql = "SELECT 1 FROM grade WHERE enrollment_id = ? AND publish_status = 'PUBLISHED'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, enrollmentId);
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        }
    }

    /** 将选课记录标记为已退课。 */
    public int markDropped(Connection conn, long enrollmentId) throws SQLException {
        String sql = "UPDATE enrollment SET status = 'DROPPED' WHERE enrollment_id = ? AND status = 'SELECTED'";
        try (PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setLong(1, enrollmentId);
            return ps.executeUpdate();
        }
    }
}
