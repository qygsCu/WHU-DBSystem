package com.whu.university.dao;

import com.whu.university.model.Teacher;
import com.whu.university.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/** 教师数据访问对象（DAO）。 */
public class TeacherDAO {

    public Teacher findById(String teacherId) throws SQLException {
        String sql = "SELECT teacher_id, teacher_name, college_id, title, status FROM teacher WHERE teacher_id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql)) {
            ps.setString(1, teacherId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return map(rs);
                }
                return null;
            }
        }
    }

    public List<Teacher> findAll() throws SQLException {
        String sql = "SELECT teacher_id, teacher_name, college_id, title, status FROM teacher ORDER BY teacher_id";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            List<Teacher> list = new ArrayList<>();
            while (rs.next()) {
                list.add(map(rs));
            }
            return list;
        }
    }

    private Teacher map(ResultSet rs) throws SQLException {
        Teacher t = new Teacher();
        t.setTeacherId(rs.getString("teacher_id"));
        t.setTeacherName(rs.getString("teacher_name"));
        t.setCollegeId(rs.getString("college_id"));
        t.setTitle(rs.getString("title"));
        t.setStatus(rs.getString("status"));
        return t;
    }
}
