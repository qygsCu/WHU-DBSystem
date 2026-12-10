-- PostgreSQL 16 · 用 8 条原始业务查询构造临时视图，并对结果行数与关键值断言。
-- 期望值来自固定种子数据（README 第 6 节）。

-- Q01：单表条件（WHERE、ORDER BY）
CREATE TEMP VIEW q01 AS
SELECT student_id, student_name, gender, major_id, enrollment_year
FROM student
WHERE college_id = 'C03' AND status = 'ENROLLED'
ORDER BY enrollment_year, student_id;

-- Q02：单表条件
CREATE TEMP VIEW q02 AS
SELECT course_id, course_name, credits, hours
FROM course
WHERE status = 'ACTIVE' AND has_experiment = TRUE
ORDER BY credits DESC, course_id;

-- Q03：多表 INNER JOIN
CREATE TEMP VIEW q03 AS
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

-- Q04：多表 LEFT JOIN
CREATE TEMP VIEW q04 AS
SELECT tc.class_id, s.student_id, s.student_name, g.original_score, g.final_score
FROM teaching_class tc
INNER JOIN enrollment e ON e.class_id = tc.class_id AND e.status = 'SELECTED'
INNER JOIN student s ON s.student_id = e.student_id
LEFT JOIN grade g ON g.enrollment_id = e.enrollment_id AND g.publish_status = 'PUBLISHED'
WHERE tc.class_id IN (1001, 1011, 1012)
ORDER BY tc.class_id, s.student_id;

-- Q05：分组统计
CREATE TEMP VIEW q05 AS
SELECT tc.class_id, tc.course_id, tc.capacity, COUNT(e.enrollment_id) AS selected_count
FROM teaching_class tc
INNER JOIN enrollment e ON e.class_id = tc.class_id AND e.status = 'SELECTED'
WHERE tc.semester_id = 9
GROUP BY tc.class_id, tc.course_id, tc.capacity
HAVING COUNT(e.enrollment_id) >= 2
ORDER BY selected_count DESC, tc.class_id;

-- Q06：IN 子查询
CREATE TEMP VIEW q06 AS
SELECT tc.class_id, tc.course_id, tc.capacity
FROM teaching_class tc
WHERE tc.semester_id = 9 AND tc.class_id IN (
    SELECT ts.class_id
    FROM teaching_session ts
    INNER JOIN session_teacher st ON st.session_id = ts.session_id
    WHERE st.teacher_id = 'T002'
)
ORDER BY tc.class_id;

-- Q07：EXISTS 子查询
CREATE TEMP VIEW q07 AS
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

-- Q08：复杂业务查询（CTE + 聚合）
CREATE TEMP VIEW q08 AS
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

-- ============================================================
-- 断言
-- ============================================================
DO $$
DECLARE v_n BIGINT;
BEGIN
    -- 行数断言
    IF (SELECT count(*) FROM q01) <> 3 THEN RAISE EXCEPTION 'Q01 期望 3 行，实际 % 行', (SELECT count(*) FROM q01); END IF;
    IF (SELECT count(*) FROM q02) <> 6 THEN RAISE EXCEPTION 'Q02 期望 6 行'; END IF;
    IF (SELECT count(*) FROM q03) <> 2 THEN RAISE EXCEPTION 'Q03 期望 2 行'; END IF;
    IF (SELECT count(*) FROM q04) <> 5 THEN RAISE EXCEPTION 'Q04 期望 5 行'; END IF;
    IF (SELECT count(*) FROM q05) <> 11 THEN RAISE EXCEPTION 'Q05 期望 11 行'; END IF;
    IF (SELECT count(*) FROM q06) <> 2 THEN RAISE EXCEPTION 'Q06 期望 2 行'; END IF;
    IF (SELECT count(*) FROM q07) <> 2 THEN RAISE EXCEPTION 'Q07 期望 2 行'; END IF;
    IF (SELECT count(*) FROM q08) <> 12 THEN RAISE EXCEPTION 'Q08 期望 12 行'; END IF;

    -- 关键值断言
    IF NOT EXISTS (SELECT 1 FROM q01 WHERE student_id='S003' AND major_id IS NULL)
        THEN RAISE EXCEPTION 'Q01 应包含未分专业的 S003'; END IF;
    IF (SELECT final_score FROM q04 WHERE student_id='S002') IS DISTINCT FROM 60
        THEN RAISE EXCEPTION 'Q04 中 S002 最终成绩应为 60（补考通过记 60）'; END IF;
    IF (SELECT count(*) FROM q04 WHERE final_score IS NULL) <> 2
        THEN RAISE EXCEPTION 'Q04 应有 2 行显示 NULL 成绩（S022、S023）'; END IF;
    IF (SELECT count(*) FROM q06 WHERE class_id IN (1001,1002)) <> 2
        THEN RAISE EXCEPTION 'Q06 应包含 1001、1002'; END IF;
    IF (SELECT count(*) FROM q07 WHERE student_id IN ('S003','S004')) <> 2
        THEN RAISE EXCEPTION 'Q07 应包含 S003、S004'; END IF;
    IF (SELECT average_score FROM q08 WHERE course_id='CR01') IS DISTINCT FROM 72.00
        THEN RAISE EXCEPTION 'Q08 CR01 平均分应为 72.00'; END IF;
    IF (SELECT pass_rate_pct FROM q08 WHERE course_id='CR01') IS DISTINCT FROM 100.00
        THEN RAISE EXCEPTION 'Q08 CR01 及格率应为 100.00'; END IF;
    IF (SELECT exemption_count FROM q08 WHERE course_id='CR01') <> 10
        THEN RAISE EXCEPTION 'Q08 CR01 免修人数应为 10'; END IF;

    RAISE NOTICE 'validate_queries: 8 条查询行数与关键值断言全部通过';
END $$;
