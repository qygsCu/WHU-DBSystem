package com.whu.university.dao;

import com.whu.university.model.Student;
import com.whu.university.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 学生数据访问对象（DAO），演示核心实体的完整增删改查。
 * 所有方法均使用 PreparedStatement 防止 SQL 注入。
 */
public class StudentDAO {

    /** 新增学生。 */
    public int insert(Student s) throws SQLException {
        String sql = "INSERT INTO student (student_id, student_name, gender, college_id, major_id, enrollment_year, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, s.getStudentId());
            ps.setString(2, s.getStudentName());
            ps.setString(3, s.getGender());
            ps.setString(4, s.getCollegeId());
            ps.setString(5, s.getMajorId());
            ps.setInt(6, s.getEnrollmentYear());
            ps.setString(7, s.getStatus());
            return ps.executeUpdate();
        }
    }

    /** 按学号查询。 */
    public Student findById(String studentId) throws SQLException {
        String sql = "SELECT student_id, student_name, gender, college_id, major_id, enrollment_year, status "
                + "FROM student WHERE student_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return map(rs);
                }
                return null;
            }
        }
    }

    /** 查询全部学生。 */
    public List<Student> findAll() throws SQLException {
        String sql = "SELECT student_id, student_name, gender, college_id, major_id, enrollment_year, status "
                + "FROM student ORDER BY student_id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            List<Student> list = new ArrayList<>();
            while (rs.next()) {
                list.add(map(rs));
            }
            return list;
        }
    }

    /** 按学院查询（演示带条件的单表查询）。 */
    public List<Student> findByCollege(String collegeId) throws SQLException {
        String sql = "SELECT student_id, student_name, gender, college_id, major_id, enrollment_year, status "
                + "FROM student WHERE college_id = ? ORDER BY enrollment_year, student_id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, collegeId);
            try (ResultSet rs = ps.executeQuery()) {
                List<Student> list = new ArrayList<>();
                while (rs.next()) {
                    list.add(map(rs));
                }
                return list;
            }
        }
    }

    /** 修改学生信息，返回受影响行数。 */
    public int update(Student s) throws SQLException {
        String sql = "UPDATE student SET student_name = ?, gender = ?, college_id = ?, major_id = ?, "
                + "enrollment_year = ?, status = ? WHERE student_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, s.getStudentName());
            ps.setString(2, s.getGender());
            ps.setString(3, s.getCollegeId());
            ps.setString(4, s.getMajorId());
            ps.setInt(5, s.getEnrollmentYear());
            ps.setString(6, s.getStatus());
            ps.setString(7, s.getStudentId());
            return ps.executeUpdate();
        }
    }

    /** 删除学生，返回受影响行数（存在选课等关联记录时会被外键约束拒绝）。 */
    public int delete(String studentId) throws SQLException {
        String sql = "DELETE FROM student WHERE student_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, studentId);
            return ps.executeUpdate();
        }
    }

    private Student map(ResultSet rs) throws SQLException {
        Student s = new Student();
        s.setStudentId(rs.getString("student_id"));
        s.setStudentName(rs.getString("student_name"));
        s.setGender(rs.getString("gender"));
        s.setCollegeId(rs.getString("college_id"));
        s.setMajorId(rs.getString("major_id"));
        s.setEnrollmentYear(rs.getInt("enrollment_year"));
        s.setStatus(rs.getString("status"));
        return s;
    }
}
