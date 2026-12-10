-- PostgreSQL 16 · 8 条课程大作业业务查询，参数采用种子数据的固定示例。
-- Q01、Q02：单表条件查询（WHERE、ORDER BY）
-- Q01 学院内在籍学生，含未分专业新生。
SELECT student_id, student_name, gender, major_id, enrollment_year
FROM student
WHERE college_id = 'C03' AND status = 'ENROLLED'
ORDER BY enrollment_year, student_id;

-- Q02 查询有实验的有效课程，按学分和课程号排序。
SELECT course_id, course_name, credits, hours
FROM course
WHERE status = 'ACTIVE' AND has_experiment = TRUE
ORDER BY credits DESC, course_id;

-- Q03、Q04：多表关联查询（INNER JOIN、LEFT JOIN）
-- Q03 某学生当前学期的课表。教师多对多关联不参与，避免重复时段。
SELECT e.student_id, c.course_name, tc.class_id, ts.weekday,
       ts.start_section, ts.end_section, ts.start_week, ts.end_week,
       r.building, r.room_number
FROM enrollment e
INNER JOIN teaching_class tc ON tc.class_id = e.class_id
INNER JOIN course c ON c.course_id = tc.course_id
INNER JOIN teaching_session ts ON ts.class_id = tc.class_id
INNER JOIN classroom r ON r.classroom_id = ts.classroom_id
WHERE e.student_id = 'S001' AND tc.semester_id = 9 AND e.status = 'SELECTED'
ORDER BY ts.weekday, ts.start_section, tc.class_id, ts.session_id;

-- Q04 教学班有效选课名单与已发布成绩。没有成绩或成绩未发布也保留学生行。
-- 注意：发布状态条件放在 ON 而不是 WHERE，避免破坏 LEFT JOIN 语义。
SELECT tc.class_id, s.student_id, s.student_name, g.original_score, g.final_score
FROM teaching_class tc
INNER JOIN enrollment e ON e.class_id = tc.class_id AND e.status = 'SELECTED'
INNER JOIN student s ON s.student_id = e.student_id
LEFT JOIN grade g ON g.enrollment_id = e.enrollment_id AND g.publish_status = 'PUBLISHED'
WHERE tc.class_id IN (1001, 1011, 1012)
ORDER BY tc.class_id, s.student_id;

-- Q05：分组统计（GROUP BY、HAVING）
-- 当前学期，至少2个有效选课学生的教学班及人数。
SELECT tc.class_id, tc.course_id, tc.capacity, COUNT(e.enrollment_id) AS selected_count
FROM teaching_class tc
INNER JOIN enrollment e ON e.class_id = tc.class_id AND e.status = 'SELECTED'
WHERE tc.semester_id = 9
GROUP BY tc.class_id, tc.course_id, tc.capacity
HAVING COUNT(e.enrollment_id) >= 2
ORDER BY selected_count DESC, tc.class_id;

-- Q06、Q07：嵌套查询（IN、EXISTS）
-- Q06 找到 T002 在当前学期授课的教学班。IN 自动避免多个时段重复返回班级。
SELECT tc.class_id, tc.course_id, tc.capacity
FROM teaching_class tc
WHERE tc.semester_id = 9 AND tc.class_id IN (
    SELECT ts.class_id
    FROM teaching_session ts
    INNER JOIN session_teacher st ON st.session_id = ts.session_id
    WHERE st.teacher_id = 'T002'
)
ORDER BY tc.class_id;

-- Q07 当前学期存在已发布但最终成绩不及格的学生。
-- 补考通过最终记60，因此补考通过者不会被误判为不及格。
SELECT s.student_id, s.student_name, s.college_id
FROM student s
WHERE EXISTS (
    SELECT 1 FROM enrollment e
    INNER JOIN teaching_class tc ON tc.class_id = e.class_id
    INNER JOIN grade g ON g.enrollment_id = e.enrollment_id
    WHERE e.student_id = s.student_id AND e.status = 'SELECTED'
      AND tc.semester_id = 9 AND g.publish_status = 'PUBLISHED' AND g.final_score < 60
)
ORDER BY s.student_id;

-- Q08：复杂业务查询（多表连接、CTE、聚合）
-- 当前学期按开课学院、课程统计班级数、有效选课人数、已出分人数、平均分、及格率和免修人数。
-- 分开聚合修读与免修；不连接教师/时段，避免笛卡尔放大；退课和未发布/未出分成绩不计入分数统计。
WITH class_counts AS (
    SELECT course_id, COUNT(*) AS class_count
    FROM teaching_class
    WHERE semester_id = 9 AND status IN ('PUBLISHED','CLOSED')
    GROUP BY course_id
), score_stats AS (
    SELECT tc.course_id,
           COUNT(e.enrollment_id) AS selected_count,
           COUNT(g.final_score) AS graded_count,
           ROUND(AVG(g.final_score), 2) AS average_score,
           ROUND(100.0 * SUM(CASE WHEN g.final_score >= 60 THEN 1 ELSE 0 END)
                        / NULLIF(COUNT(g.final_score), 0), 2) AS pass_rate_pct
    FROM teaching_class tc
    LEFT JOIN enrollment e ON e.class_id = tc.class_id AND e.status = 'SELECTED'
    LEFT JOIN grade g ON g.enrollment_id = e.enrollment_id AND g.publish_status = 'PUBLISHED'
    WHERE tc.semester_id = 9 AND tc.status IN ('PUBLISHED','CLOSED')
    GROUP BY tc.course_id
), exemption_stats AS (
    SELECT course_id, COUNT(DISTINCT student_id) AS exemption_count
    FROM exemption WHERE semester_id = 9 GROUP BY course_id
)
SELECT co.college_name, c.course_id, c.course_name,
       COALESCE(cc.class_count, 0) AS class_count,
       COALESCE(ss.selected_count, 0) AS selected_count,
       COALESCE(ss.graded_count, 0) AS graded_count,
       ss.average_score, ss.pass_rate_pct,
       COALESCE(es.exemption_count, 0) AS exemption_count
FROM course c
INNER JOIN college co ON co.college_id = c.college_id
LEFT JOIN class_counts cc ON cc.course_id = c.course_id
LEFT JOIN score_stats ss ON ss.course_id = c.course_id
LEFT JOIN exemption_stats es ON es.course_id = c.course_id
WHERE cc.course_id IS NOT NULL OR es.course_id IS NOT NULL
ORDER BY c.course_id;
