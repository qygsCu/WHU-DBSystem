package com.whu.university.model;

/** 教师实体，对应 teacher 表。 */
public class Teacher {
    private String teacherId;
    private String teacherName;
    private String collegeId;
    private String title;
    private String status;

    public Teacher() {
    }

    public Teacher(String teacherId, String teacherName, String collegeId, String title, String status) {
        this.teacherId = teacherId;
        this.teacherName = teacherName;
        this.collegeId = collegeId;
        this.title = title;
        this.status = status;
    }

    public String getTeacherId() { return teacherId; }
    public void setTeacherId(String teacherId) { this.teacherId = teacherId; }

    public String getTeacherName() { return teacherName; }
    public void setTeacherName(String teacherName) { this.teacherName = teacherName; }

    public String getCollegeId() { return collegeId; }
    public void setCollegeId(String collegeId) { this.collegeId = collegeId; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    @Override
    public String toString() {
        return String.format("教师号=%s 姓名=%s 学院=%s 职称=%s 状态=%s",
                teacherId, teacherName, collegeId, title, status);
    }
}
