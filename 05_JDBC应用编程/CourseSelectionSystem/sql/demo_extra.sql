-- 任务五（JDBC）演示数据 · 与任务四固定种子数据分离。
-- 新增一个“选课窗口当前开放”的学期及两个演示教学班，用于演示事务选课/退课。
-- 不影响任务四的 281 条固定种子数据（其 8 条业务查询均过滤 semester_id = 9）。
BEGIN;

-- 2027-2028 春季学期“预选”，选课/退课窗口设置较长，覆盖演示与验收期（含 2026-12）。
INSERT INTO semester (semester_id, academic_year, term, start_date, end_date,
                      select_start, select_end, drop_start, drop_end) VALUES
    (11, '2027-2028', 2, '2028-02-15', '2028-07-01',
     '2026-12-01 08:00:00', '2028-02-20 23:59:59',
     '2026-12-01 08:00:00', '2028-02-20 23:59:59');

-- 1015：常规容量；1016：容量 2，用于演示“班容量已满”的拒绝。
INSERT INTO teaching_class (class_id, course_id, semester_id, capacity, status, usual_weight, final_weight) VALUES
    (1015, 'CR01', 11, 30, 'PUBLISHED', 0.30, 0.50),
    (1016, 'CR02', 11, 2,  'PUBLISHED', 0.30, 0.70);

INSERT INTO teaching_session (session_id, class_id, classroom_id, weekday, start_section, end_section, start_week, end_week) VALUES
    (3016, 1015, 'R003', 1, 1, 2, 1, 16),
    (3017, 1016, 'R004', 2, 1, 2, 1, 16);

INSERT INTO session_teacher (session_id, teacher_id) VALUES
    (3016, 'T001'),
    (3017, 'T002');

COMMIT;
