package com.whu.university;

import com.whu.university.dao.CourseDAO;
import com.whu.university.dao.QueryDAO;
import com.whu.university.dao.StudentDAO;
import com.whu.university.dao.TeacherDAO;
import com.whu.university.model.Course;
import com.whu.university.model.Student;
import com.whu.university.model.Teacher;
import com.whu.university.service.EnrollmentException;
import com.whu.university.service.EnrollmentService;
import com.whu.university.util.ConsoleInput;
import com.whu.university.util.DbExceptionMapper;

import java.io.BufferedReader;
import java.io.EOFException;
import java.io.IOException;
import java.io.InputStreamReader;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.sql.SQLException;
import java.util.List;

/**
 * 高校教学管理系统 · JDBC 命令行程序入口。
 *
 * <p>用法：</p>
 * <pre>
 *   # 交互式菜单
 *   java -Dfile.encoding=UTF-8 -jar university-jdbc.jar
 *   # 自动演示（用于截图与回归，非交互）
 *   java -Dfile.encoding=UTF-8 -jar university-jdbc.jar demo
 * </pre>
 */
public class Main {

    private static final long SEMESTER_9 = 9L;   // 任务四固定种子数据的当前学期
    private static final long SEMESTER_11 = 11L; // 任务五演示学期（选课窗口开放）
    private static final long OPERATOR = 5301L;  // 演示操作者：academic_admin 账号 user_id

    private final StudentDAO studentDAO = new StudentDAO();
    private final CourseDAO courseDAO = new CourseDAO();
    private final TeacherDAO teacherDAO = new TeacherDAO();
    private final QueryDAO queryDAO = new QueryDAO();
    private final EnrollmentService enrollmentService = new EnrollmentService();

    public static void main(String[] args) {
        Main app = new Main();
        if (args.length > 0 && "demo".equalsIgnoreCase(args[0])) {
            app.runDemo();
        } else {
            app.runMenu();
        }
    }

    // ------------------------------------------------------------------
    // 交互式菜单
    // ------------------------------------------------------------------
    private void runMenu() {
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8))) {
            ConsoleInput in = new ConsoleInput(reader);
            while (true) {
                printMenu();
                switch (in.readLine("请输入选项：")) {
                    case "0" -> {
                        System.out.println("已退出。");
                        return;
                    }
                    case "1" -> studentCrud(in);
                    case "2" -> courseCrud(in);
                    case "3" -> listTeachers();
                    case "4" -> multiTableQueries(in);
                    case "5" -> doEnroll(in);
                    case "6" -> doDrop(in);
                    case "7" -> exceptionDemo();
                    default -> System.out.println("无效选项，请重新输入。");
                }
            }
        } catch (EOFException e) {
            System.out.println("\n输入已结束，已退出。");
        } catch (IOException e) {
            System.err.println("读取输入失败：" + e.getMessage());
        }
    }

    private void printMenu() {
        System.out.println();
        System.out.println("============ 高校教学管理系统（JDBC） ============");
        System.out.println(" 1. 学生管理（增删改查）");
        System.out.println(" 2. 课程管理（增删改查）");
        System.out.println(" 3. 教师查询");
        System.out.println(" 4. 多表查询（课表 / 班级名单 / 课程统计）");
        System.out.println(" 5. 事务：选课");
        System.out.println(" 6. 事务：退课");
        System.out.println(" 7. 异常处理演示");
        System.out.println(" 0. 退出");
        System.out.println("===============================================");
    }

    private void studentCrud(ConsoleInput in) throws IOException {
        while (true) {
            printCrudMenu("学生");
            String choice = in.readLine("请选择操作：");
            try {
                switch (choice) {
                    case "0" -> { return; }
                    case "1" -> {
                        String id = in.readRequired("学号：", 20);
                        reportChange("新增", "学生", studentDAO.insert(readStudent(in, id)));
                    }
                    case "2" -> {
                        String id = in.readRequired("学号：", 20);
                        Student student = studentDAO.findById(id);
                        System.out.println(student == null ? "未找到学生，学号=" + id : student);
                    }
                    case "3" -> printRecords(studentDAO.findAll());
                    case "4" -> {
                        String id = in.readRequired("要修改的学号：", 20);
                        Student student = studentDAO.findById(id);
                        if (student == null) {
                            System.out.println("未找到学生，学号=" + id);
                        } else {
                            System.out.println("当前信息：" + student);
                            System.out.println("请输入修改后的完整信息（学号保持不变）：");
                            reportChange("修改", "学生", studentDAO.update(readStudent(in, id)));
                        }
                    }
                    case "5" -> {
                        String id = in.readRequired("要删除的学号：", 20);
                        reportChange("删除", "学生", studentDAO.delete(id));
                    }
                    default -> System.out.println("无效选项，请重新输入。");
                }
            } catch (SQLException e) {
                System.out.println("[失败] " + DbExceptionMapper.friendlyMessage(e));
            }
        }
    }

    private Student readStudent(ConsoleInput in, String id) throws IOException {
        String name = in.readRequired("姓名：", 50);
        String gender = in.readChoice("性别(MALE/FEMALE/OTHER/UNKNOWN)：",
                "MALE", "FEMALE", "OTHER", "UNKNOWN");
        String college = in.readRequired("学院编号(如 C01)：", 20);
        String major = in.readOptional("专业编号(可空)：", 20);
        int year = in.readInt("入学年份：", 1900, 9999);
        String status = in.readChoice("状态(ENROLLED/SUSPENDED/GRADUATED/WITHDRAWN)：",
                "ENROLLED", "SUSPENDED", "GRADUATED", "WITHDRAWN");
        return new Student(id, name, gender, college, major, year, status);
    }

    private void courseCrud(ConsoleInput in) throws IOException {
        while (true) {
            printCrudMenu("课程");
            String choice = in.readLine("请选择操作：");
            try {
                switch (choice) {
                    case "0" -> { return; }
                    case "1" -> {
                        String id = in.readRequired("课程号：", 20);
                        reportChange("新增", "课程", courseDAO.insert(readCourse(in, id)));
                    }
                    case "2" -> {
                        String id = in.readRequired("课程号：", 20);
                        Course course = courseDAO.findById(id);
                        System.out.println(course == null ? "未找到课程，课程号=" + id : course);
                    }
                    case "3" -> printRecords(courseDAO.findAll());
                    case "4" -> {
                        String id = in.readRequired("要修改的课程号：", 20);
                        Course course = courseDAO.findById(id);
                        if (course == null) {
                            System.out.println("未找到课程，课程号=" + id);
                        } else {
                            System.out.println("当前信息：" + course);
                            System.out.println("请输入修改后的完整信息（课程号保持不变）：");
                            reportChange("修改", "课程", courseDAO.update(readCourse(in, id)));
                        }
                    }
                    case "5" -> {
                        String id = in.readRequired("要删除的课程号：", 20);
                        reportChange("删除", "课程", courseDAO.delete(id));
                    }
                    default -> System.out.println("无效选项，请重新输入。");
                }
            } catch (SQLException e) {
                System.out.println("[失败] " + DbExceptionMapper.friendlyMessage(e));
            }
        }
    }

    private Course readCourse(ConsoleInput in, String id) throws IOException {
        String name = in.readRequired("课程名：", 100);
        String college = in.readRequired("学院编号：", 20);
        BigDecimal credits = in.readDecimal("学分：", BigDecimal.ZERO, new BigDecimal("999.99"), 2);
        int hours = in.readInt("学时：", 1, Integer.MAX_VALUE);
        String type = in.readChoice("类别(REQUIRED/ELECTIVE)：", "REQUIRED", "ELECTIVE");
        boolean exp = in.readBoolean("是否有实验(true/false)：");
        String status = in.readChoice("状态(ACTIVE/INACTIVE)：", "ACTIVE", "INACTIVE");
        return new Course(id, name, college, credits, hours, type, exp, status);
    }

    private void printCrudMenu(String entity) {
        System.out.println("\n--- " + entity + "管理 ---");
        System.out.println(" 1. 新增  2. 按编号查询  3. 查询列表  4. 修改  5. 删除  0. 返回");
    }

    private void reportChange(String operation, String entity, int rows) {
        if (rows == 0) {
            System.out.println("未找到对应" + entity + "记录，" + operation + "未执行。");
        } else {
            System.out.println(operation + entity + "成功，影响行数=" + rows);
        }
    }

    private void printRecords(List<?> records) {
        if (records.isEmpty()) {
            System.out.println("暂无记录。");
        } else {
            records.forEach(System.out::println);
        }
    }

    private void listTeachers() {
        System.out.println("--- 教师列表 ---");
        try {
            for (Teacher t : teacherDAO.findAll()) {
                System.out.println(t);
            }
        } catch (SQLException e) {
            System.out.println("[失败] " + DbExceptionMapper.friendlyMessage(e));
        }
    }

    private void multiTableQueries(ConsoleInput in) throws IOException {
        System.out.println("--- 多表查询 ---");
        System.out.println(" 1. 学生课表  2. 班级名单与成绩  3. 课程统计");
        String choice = in.readLine("选择：");
        try {
            switch (choice) {
                case "1" -> {
                    String sid = in.readRequired("学号：", 20);
                    printList(queryDAO.studentTimetable(sid, SEMESTER_9));
                }
                case "2" -> {
                    long cid = in.readLong("教学班号：", 1, Long.MAX_VALUE);
                    printList(queryDAO.classRoster(cid));
                }
                case "3" -> printList(queryDAO.courseStatistics(SEMESTER_9));
                default -> System.out.println("无效选择。");
            }
        } catch (SQLException e) {
            System.out.println("[失败] " + DbExceptionMapper.friendlyMessage(e));
        }
    }

    private void doEnroll(ConsoleInput in) throws IOException {
        String sid = in.readRequired("学号：", 20);
        long cid = in.readLong("教学班号：", 1, Long.MAX_VALUE);
        enroll(sid, cid);
    }

    private void doDrop(ConsoleInput in) throws IOException {
        String sid = in.readRequired("学号：", 20);
        long cid = in.readLong("教学班号：", 1, Long.MAX_VALUE);
        drop(sid, cid);
    }

    private void enroll(String sid, long cid) {
        try {
            enrollmentService.enroll(sid, cid, OPERATOR);
            System.out.println("[成功] 学生 " + sid + " 选课 教学班 " + cid + " 提交成功（事务已提交）。");
        } catch (EnrollmentException e) {
            System.out.println("[拒绝] " + e.getMessage() + "（事务已回滚）");
        } catch (SQLException e) {
            System.out.println("[失败] " + DbExceptionMapper.friendlyMessage(e) + "（事务已回滚）");
        }
    }

    private void drop(String sid, long cid) {
        try {
            enrollmentService.drop(sid, cid, OPERATOR);
            System.out.println("[成功] 学生 " + sid + " 退课 教学班 " + cid + " 提交成功（事务已提交）。");
        } catch (EnrollmentException e) {
            System.out.println("[拒绝] " + e.getMessage() + "（事务已回滚）");
        } catch (SQLException e) {
            System.out.println("[失败] " + DbExceptionMapper.friendlyMessage(e) + "（事务已回滚）");
        }
    }

    private void exceptionDemo() {
        System.out.println("--- 异常处理演示 ---");
        System.out.println("1) 插入重复学号 S001（唯一约束）：");
        try {
            studentDAO.insert(new Student("S001", "重复", "MALE", "C01", "M01", 2026, "ENROLLED"));
        } catch (SQLException e) {
            System.out.println("    [已捕获] " + DbExceptionMapper.friendlyMessage(e));
        }
        System.out.println("2) 删除存在选课记录的学生 S001（外键约束）：");
        try {
            studentDAO.delete("S001");
        } catch (SQLException e) {
            System.out.println("    [已捕获] " + DbExceptionMapper.friendlyMessage(e));
        }
    }

    // ------------------------------------------------------------------
    // 自动演示（非交互，用于截图与回归）
    // ------------------------------------------------------------------
    private void runDemo() {
        try {
            demoStudentCrud();
            demoQueries();
            demoEnrollTransaction();
            demoExceptionHandling();
            System.out.println();
            System.out.println("==== 演示结束 ====");
        } catch (Exception e) {
            System.err.println("演示过程中发生未预期异常：" + e);
            e.printStackTrace();
        }
    }

    private void demoStudentCrud() throws SQLException {
        header("1. 核心实体 CRUD —— 学生");
        // 新增
        Student s = new Student("S901", "演示学生", "FEMALE", "C01", "M11", 2026, "ENROLLED");
        System.out.println("[新增] 插入学生 S901，影响行数=" + studentDAO.insert(s));
        // 查询
        System.out.println("[查询] " + studentDAO.findById("S901"));
        // 修改
        s.setStudentName("演示学生（已改名）");
        s.setMajorId("M01");
        System.out.println("[修改] 更新 S901，影响行数=" + studentDAO.update(s));
        System.out.println("[查询] " + studentDAO.findById("S901"));
        // 查询列表（C01 学院）
        System.out.println("[查询] C01 学院学生数=" + studentDAO.findByCollege("C01").size());
        // 删除
        System.out.println("[删除] 删除 S901，影响行数=" + studentDAO.delete("S901"));
        System.out.println("[查询] 删除后按学号查询 S901 => " + studentDAO.findById("S901"));
    }

    private void demoQueries() throws SQLException {
        header("2. 多表查询");
        System.out.println("【多表查询 1】学生 S001 当前学期(9)课表：");
        printList(queryDAO.studentTimetable("S001", SEMESTER_9));
        System.out.println();
        System.out.println("【多表查询 2】教学班 1001 有效名单与已发布成绩：");
        printList(queryDAO.classRoster(1001L));
        System.out.println();
        System.out.println("【多表查询 3】当前学期(9)按课程统计（含免修）：");
        printList(queryDAO.courseStatistics(SEMESTER_9));
    }

    private void demoEnrollTransaction() {
        header("3. 事务业务 —— 选课 / 退课");

        System.out.println("【成功】S003 选课 1015（CR01，演示学期11，窗口开放）：");
        enroll("S003", 1015L);

        System.out.println();
        System.out.println("【拒绝】S003 再次选课 1015（重复选课，触发事务回滚）：");
        enroll("S003", 1015L);

        System.out.println();
        System.out.println("【拒绝】S003 选课 1001（学期9 选课窗口已关闭）：");
        enroll("S003", 1001L);

        System.out.println();
        System.out.println("【拒绝】S003 选课 1014（教学班状态为 DRAFT 未发布）：");
        enroll("S003", 1014L);

        System.out.println();
        System.out.println("【容量】1016 容量为 2，依次选入 S005、S006 成功，S007 触发容量已满回滚：");
        enroll("S005", 1016L);
        enroll("S006", 1016L);
        enroll("S007", 1016L);

        System.out.println();
        System.out.println("【退课成功】S003 退课 1015：");
        drop("S003", 1015L);
        System.out.println();
        System.out.println("【退课拒绝】S003 再次退课 1015（无有效选课）：");
        drop("S003", 1015L);

        System.out.println();
        System.out.println("【退课拒绝】S001 退课 1001（已有正式成绩，禁止退课）：");
        drop("S001", 1001L);

        // 清理演示产生的 1016 选课，恢复演示前状态
        System.out.println();
        System.out.println("【清理】退掉演示新增的 S005、S006 对 1016 的选课：");
        drop("S005", 1016L);
        drop("S006", 1016L);
    }

    private void demoExceptionHandling() {
        header("4. 异常处理");
        exceptionDemo();
    }

    // ------------------------------------------------------------------
    // 工具方法
    // ------------------------------------------------------------------
    private static void header(String title) {
        System.out.println();
        System.out.println("================ " + title + " ================");
    }

    private static void printList(List<String> rows) {
        for (String r : rows) {
            System.out.println(r);
        }
    }
}
