package com.whu.university.service;

/**
 * 业务规则异常：表示选课/退课请求违反业务约束（如重复选课、容量已满、时间窗口外、存在正式成绩等）。
 * 抛出该异常时事务应回滚，数据库状态保持不变。
 */
public class EnrollmentException extends Exception {

    public EnrollmentException(String message) {
        super(message);
    }
}
