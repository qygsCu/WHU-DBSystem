package com.whu.university.service;

import com.whu.university.dao.EnrollmentDAO;
import com.whu.university.util.DBUtil;

import java.sql.Connection;
import java.sql.SQLException;
import java.time.LocalDateTime;

/**
 * 选课/退课业务服务，负责事务管理与业务规则校验。
 *
 * <p>业务规则（对应课程大作业任务五“事务业务”与任务四 README 第七节）：</p>
 * <ol>
 *   <li>时间窗口：选课/退课必须在学期对应时间窗口内，否则在进入事务前拒绝。</li>
 *   <li>按固定锁顺序加锁（先学生行、再教学班行），避免死锁。</li>
 *   <li>选课校验：班级已发布、无同学期同课程重复选课、无免修冲突、未超过班容量、无课表时段冲突。</li>
 *   <li>退课校验：存在有效选课、无已发布正式成绩（正式成绩禁止退课）。</li>
 *   <li>选课/退课记录、选课日志、审计日志在同一事务内原子提交，任一步失败整体回滚。</li>
 * </ol>
 */
public class EnrollmentService {

    private final EnrollmentDAO dao = new EnrollmentDAO();

    /**
     * 学生选课（事务）。
     *
     * @param studentId 学号
     * @param classId   教学班号
     * @param operatorId 操作者 user_account.user_id（用于日志与审计）
     */
    public void enroll(String studentId, long classId, long operatorId)
            throws SQLException, EnrollmentException {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);

            // 1) 固定顺序加锁：先学生，后教学班。
            if (!dao.lockStudent(conn, studentId)) {
                throw new EnrollmentException("学生 " + studentId + " 不存在，无法选课。");
            }
            EnrollmentDAO.ClassInfo cls = dao.lockClass(conn, classId);
            if (cls == null) {
                throw new EnrollmentException("教学班 " + classId + " 不存在。");
            }

            // 2) 班级状态。
            if (!"PUBLISHED".equals(cls.status())) {
                throw new EnrollmentException("教学班 " + classId + " 状态为 " + cls.status() + "，未发布，不能选课。");
            }

            // 3) 时间窗口校验。
            EnrollmentDAO.SemesterWindow w = dao.findSemesterWindow(conn, cls.semesterId());
            if (w == null) {
                throw new EnrollmentException("教学班所属学期不存在。");
            }
            LocalDateTime now = LocalDateTime.now();
            if (now.isBefore(w.selectStart()) || now.isAfter(w.selectEnd())) {
                throw new EnrollmentException("当前不在选课时间窗口内（"
                        + w.selectStart() + " ~ " + w.selectEnd() + "）。");
            }

            // 4) 重复选课。
            if (dao.existsSelectedSameCourseSemester(conn, studentId, cls.courseId(), cls.semesterId())) {
                throw new EnrollmentException("学生 " + studentId + " 已在同学期选过课程 " + cls.courseId()
                        + "（" + cls.courseName() + "），不能重复选课。");
            }

            // 5) 免修互斥。
            if (dao.hasExemption(conn, studentId, cls.courseId(), cls.semesterId())) {
                throw new EnrollmentException("学生 " + studentId + " 已获得课程 " + cls.courseId()
                        + " 免修资格，不能同时选课。");
            }

            // 6) 班容量。
            int selected = dao.countSelected(conn, classId);
            if (selected >= cls.capacity()) {
                throw new EnrollmentException("教学班 " + classId + " 容量已满（" + selected + "/"
                        + cls.capacity() + "），无法选课。");
            }

            // 7) 课表时段冲突。
            if (dao.hasTimetableConflict(conn, studentId, cls.semesterId(), classId)) {
                throw new EnrollmentException("学生 " + studentId + " 的课表与教学班 " + classId + " 存在时段冲突。");
            }

            // 8) 写入选课记录、日志、审计，同一事务原子提交。
            //    若存在已退课的历史记录，则恢复为有效（RESELECT）；否则新增（SELECT）。
            Long existing = dao.findEnrollmentIdAnyStatus(conn, studentId, classId);
            long enrollmentId;
            String logType;
            String opType;
            if (existing != null) {
                dao.reactivateEnrollment(conn, existing);
                enrollmentId = existing;
                logType = "RESELECT";
                opType = "UPDATE";
            } else {
                enrollmentId = dao.insertEnrollment(conn, studentId, classId, now);
                logType = "SELECT";
                opType = "INSERT";
            }
            dao.insertEnrollmentLog(conn, enrollmentId, operatorId, logType, now);
            dao.insertAuditLog(conn, operatorId, "ENROLLMENT", String.valueOf(enrollmentId), opType,
                    "{\"student_id\":\"" + studentId + "\",\"class_id\":" + classId + ",\"status\":\"SELECTED\"}", now);

            conn.commit();
        } catch (SQLException e) {
            DBUtil.rollbackQuietly(conn);
            throw e;
        } catch (EnrollmentException e) {
            DBUtil.rollbackQuietly(conn);
            throw e;
        } finally {
            DBUtil.close(conn);
        }
    }

    /**
     * 学生退课（事务）。
     */
    public void drop(String studentId, long classId, long operatorId)
            throws SQLException, EnrollmentException {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            conn.setTransactionIsolation(Connection.TRANSACTION_READ_COMMITTED);

            if (!dao.lockStudent(conn, studentId)) {
                throw new EnrollmentException("学生 " + studentId + " 不存在，无法退课。");
            }
            EnrollmentDAO.ClassInfo cls = dao.lockClass(conn, classId);
            if (cls == null) {
                throw new EnrollmentException("教学班 " + classId + " 不存在。");
            }

            long enrollmentId = dao.findActiveEnrollment(conn, studentId, classId);
            if (enrollmentId < 0) {
                throw new EnrollmentException("学生 " + studentId + " 未有效选修教学班 " + classId + "，无法退课。");
            }

            if (dao.hasPublishedGrade(conn, enrollmentId)) {
                throw new EnrollmentException("该选课已有正式（已发布）成绩，禁止退课。");
            }

            EnrollmentDAO.SemesterWindow w = dao.findSemesterWindow(conn, cls.semesterId());
            if (w == null) {
                throw new EnrollmentException("教学班所属学期不存在。");
            }
            LocalDateTime now = LocalDateTime.now();
            if (now.isBefore(w.dropStart()) || now.isAfter(w.dropEnd())) {
                throw new EnrollmentException("当前不在退课时间窗口内（"
                        + w.dropStart() + " ~ " + w.dropEnd() + "）。");
            }

            dao.markDropped(conn, enrollmentId);
            dao.insertEnrollmentLog(conn, enrollmentId, operatorId, "DROP", now);
            dao.insertAuditLog(conn, operatorId, "ENROLLMENT", String.valueOf(enrollmentId), "UPDATE",
                    "{\"status\":\"DROPPED\"}", now);

            conn.commit();
        } catch (SQLException e) {
            DBUtil.rollbackQuietly(conn);
            throw e;
        } catch (EnrollmentException e) {
            DBUtil.rollbackQuietly(conn);
            throw e;
        } finally {
            DBUtil.close(conn);
        }
    }
}
