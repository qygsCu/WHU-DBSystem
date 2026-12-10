package com.whu.university.dao;

import com.whu.university.model.Course;
import com.whu.university.util.DBUtil;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/** 课程数据访问对象（DAO），提供课程的增删改查。 */
public class CourseDAO {

    public int insert(Course c) throws SQLException {
        String sql = "INSERT INTO course (course_id, course_name, college_id, credits, hours, course_type, has_experiment, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, c.getCourseId());
            ps.setString(2, c.getCourseName());
            ps.setString(3, c.getCollegeId());
            ps.setBigDecimal(4, c.getCredits());
            ps.setInt(5, c.getHours());
            ps.setString(6, c.getCourseType());
            ps.setBoolean(7, c.isHasExperiment());
            ps.setString(8, c.getStatus());
            return ps.executeUpdate();
        }
    }

    public Course findById(String courseId) throws SQLException {
        String sql = "SELECT course_id, course_name, college_id, credits, hours, course_type, has_experiment, status "
                + "FROM course WHERE course_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, courseId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return map(rs);
                }
                return null;
            }
        }
    }

    public List<Course> findAll() throws SQLException {
        String sql = "SELECT course_id, course_name, college_id, credits, hours, course_type, has_experiment, status "
                + "FROM course ORDER BY course_id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            List<Course> list = new ArrayList<>();
            while (rs.next()) {
                list.add(map(rs));
            }
            return list;
        }
    }

    public int update(Course c) throws SQLException {
        String sql = "UPDATE course SET course_name = ?, college_id = ?, credits = ?, hours = ?, "
                + "course_type = ?, has_experiment = ?, status = ? WHERE course_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, c.getCourseName());
            ps.setString(2, c.getCollegeId());
            ps.setBigDecimal(3, c.getCredits());
            ps.setInt(4, c.getHours());
            ps.setString(5, c.getCourseType());
            ps.setBoolean(6, c.isHasExperiment());
            ps.setString(7, c.getStatus());
            ps.setString(8, c.getCourseId());
            return ps.executeUpdate();
        }
    }

    public int delete(String courseId) throws SQLException {
        String sql = "DELETE FROM course WHERE course_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, courseId);
            return ps.executeUpdate();
        }
    }

    private Course map(ResultSet rs) throws SQLException {
        Course c = new Course();
        c.setCourseId(rs.getString("course_id"));
        c.setCourseName(rs.getString("course_name"));
        c.setCollegeId(rs.getString("college_id"));
        BigDecimal credits = rs.getBigDecimal("credits");
        c.setCredits(credits);
        c.setHours(rs.getInt("hours"));
        c.setCourseType(rs.getString("course_type"));
        c.setHasExperiment(rs.getBoolean("has_experiment"));
        c.setStatus(rs.getString("status"));
        return c;
    }
}
