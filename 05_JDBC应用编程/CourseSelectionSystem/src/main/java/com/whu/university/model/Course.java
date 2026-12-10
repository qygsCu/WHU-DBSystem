package com.whu.university.model;

import java.math.BigDecimal;

/** 课程实体，对应 course 表。 */
public class Course {
    private String courseId;
    private String courseName;
    private String collegeId;
    private BigDecimal credits;
    private int hours;
    private String courseType;
    private boolean hasExperiment;
    private String status;

    public Course() {
    }

    public Course(String courseId, String courseName, String collegeId, BigDecimal credits,
                  int hours, String courseType, boolean hasExperiment, String status) {
        this.courseId = courseId;
        this.courseName = courseName;
        this.collegeId = collegeId;
        this.credits = credits;
        this.hours = hours;
        this.courseType = courseType;
        this.hasExperiment = hasExperiment;
        this.status = status;
    }

    public String getCourseId() { return courseId; }
    public void setCourseId(String courseId) { this.courseId = courseId; }

    public String getCourseName() { return courseName; }
    public void setCourseName(String courseName) { this.courseName = courseName; }

    public String getCollegeId() { return collegeId; }
    public void setCollegeId(String collegeId) { this.collegeId = collegeId; }

    public BigDecimal getCredits() { return credits; }
    public void setCredits(BigDecimal credits) { this.credits = credits; }

    public int getHours() { return hours; }
    public void setHours(int hours) { this.hours = hours; }

    public String getCourseType() { return courseType; }
    public void setCourseType(String courseType) { this.courseType = courseType; }

    public boolean isHasExperiment() { return hasExperiment; }
    public void setHasExperiment(boolean hasExperiment) { this.hasExperiment = hasExperiment; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    @Override
    public String toString() {
        return String.format("课程号=%s 课程名=%s 学院=%s 学分=%s 学时=%d 类别=%s 有实验=%s 状态=%s",
                courseId, courseName, collegeId, credits, hours, courseType,
                hasExperiment ? "是" : "否", status);
    }
}
