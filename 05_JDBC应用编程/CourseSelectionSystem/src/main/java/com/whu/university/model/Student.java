package com.whu.university.model;

/** 学生实体，对应 student 表。 */
public class Student {
    private String studentId;
    private String studentName;
    private String gender;
    private String collegeId;
    private String majorId;      // 可为空（未分专业新生）
    private int enrollmentYear;
    private String status;

    public Student() {
    }

    public Student(String studentId, String studentName, String gender,
                   String collegeId, String majorId, int enrollmentYear, String status) {
        this.studentId = studentId;
        this.studentName = studentName;
        this.gender = gender;
        this.collegeId = collegeId;
        this.majorId = majorId;
        this.enrollmentYear = enrollmentYear;
        this.status = status;
    }

    public String getStudentId() { return studentId; }
    public void setStudentId(String studentId) { this.studentId = studentId; }

    public String getStudentName() { return studentName; }
    public void setStudentName(String studentName) { this.studentName = studentName; }

    public String getGender() { return gender; }
    public void setGender(String gender) { this.gender = gender; }

    public String getCollegeId() { return collegeId; }
    public void setCollegeId(String collegeId) { this.collegeId = collegeId; }

    public String getMajorId() { return majorId; }
    public void setMajorId(String majorId) { this.majorId = majorId; }

    public int getEnrollmentYear() { return enrollmentYear; }
    public void setEnrollmentYear(int enrollmentYear) { this.enrollmentYear = enrollmentYear; }

    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }

    @Override
    public String toString() {
        return String.format("学号=%s 姓名=%s 性别=%s 学院=%s 专业=%s 入学年=%d 状态=%s",
                studentId, studentName, gender, collegeId,
                majorId == null ? "(未分专业)" : majorId, enrollmentYear, status);
    }
}
