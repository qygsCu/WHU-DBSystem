-- PostgreSQL 16 · 数据校验：16 表行数 + 25 项跨表一致性检查。
-- 针对任务四固定种子数据（281 行）；不含任务五演示数据（demo_extra.sql）。
-- 任一项不符即 RAISE EXCEPTION，配合 ON_ERROR_STOP=1 可立即停止。

-- ============================================================
-- 1) 16 张表行数检查
-- ============================================================
CREATE TEMP TABLE expected_counts (tbl TEXT PRIMARY KEY, n INT);
INSERT INTO expected_counts VALUES
    ('college',10),('major',12),('student',24),('teacher',12),
    ('course',12),('semester',10),('classroom',12),('teaching_class',14),
    ('teaching_session',14),('session_teacher',15),('enrollment',25),('grade',23),
    ('exemption',10),('enrollment_log',28),('user_account',48),('audit_log',12);

DO $$
DECLARE r RECORD; c BIGINT; total BIGINT := 0;
BEGIN
    FOR r IN SELECT * FROM expected_counts LOOP
        EXECUTE format('SELECT count(*) FROM %I', r.tbl) INTO c;
        IF c <> r.n THEN
            RAISE EXCEPTION '表 % 期望 % 行，实际 % 行', r.tbl, r.n, c;
        END IF;
        total := total + c;
    END LOOP;
    IF total <> 281 THEN
        RAISE EXCEPTION '总行数期望 281，实际 %', total;
    END IF;
    RAISE NOTICE 'verify_data: 16 表行数合计 281 行，全部匹配';
END $$;

-- ============================================================
-- 2) 25 项跨表数据一致性检查（每项期望 0 违规）
-- ============================================================
DO $$
DECLARE v_fail INT := 0; v_n BIGINT;
BEGIN
    -- 1. 同学期同课程重复有效选课
    SELECT count(*) INTO v_n FROM enrollment e1
        JOIN teaching_class tc1 ON tc1.class_id = e1.class_id
        JOIN enrollment e2 ON e2.student_id = e1.student_id AND e2.enrollment_id <> e1.enrollment_id
        JOIN teaching_class tc2 ON tc2.class_id = e2.class_id
        WHERE e1.status='SELECTED' AND e2.status='SELECTED'
          AND tc1.course_id = tc2.course_id AND tc1.semester_id = tc2.semester_id;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[1] 重复有效选课 % 条', v_n; END IF;

    -- 2. 免修与有效选课互斥
    SELECT count(*) INTO v_n FROM enrollment e
        JOIN teaching_class tc ON tc.class_id = e.class_id
        JOIN exemption x ON x.student_id = e.student_id
                        AND x.course_id = tc.course_id AND x.semester_id = tc.semester_id
        WHERE e.status = 'SELECTED';
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[2] 免修与选课互斥冲突 % 条', v_n; END IF;

    -- 3. 已发布成绩必须有最终成绩
    SELECT count(*) INTO v_n FROM grade WHERE publish_status='PUBLISHED' AND final_score IS NULL;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[3] 已发布成绩缺 final_score % 条', v_n; END IF;

    -- 4. 未发布成绩不能有发布时间
    SELECT count(*) INTO v_n FROM grade WHERE publish_status='UNPUBLISHED' AND published_at IS NOT NULL;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[4] 未发布成绩有 published_at % 条', v_n; END IF;

    -- 5. 发布时间不得晚于最后更新
    SELECT count(*) INTO v_n FROM grade WHERE published_at IS NOT NULL AND published_at > updated_at;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[5] published_at > updated_at % 条', v_n; END IF;

    -- 6. 已发布/关闭的教学班必须有教学时段
    SELECT count(*) INTO v_n FROM teaching_class tc
        WHERE tc.status IN ('PUBLISHED','CLOSED')
          AND NOT EXISTS (SELECT 1 FROM teaching_session ts WHERE ts.class_id = tc.class_id);
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[6] 发布/关闭班无时段 % 个', v_n; END IF;

    -- 7. 每个时段至少一名授课教师
    SELECT count(*) INTO v_n FROM teaching_session ts
        WHERE NOT EXISTS (SELECT 1 FROM session_teacher st WHERE st.session_id = ts.session_id);
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[7] 时段无教师 % 个', v_n; END IF;

    -- 8. 同学期教室同时段重叠排课
    SELECT count(*) INTO v_n FROM teaching_session a
        JOIN teaching_class ca ON ca.class_id = a.class_id
        JOIN teaching_session b ON b.classroom_id = a.classroom_id AND b.session_id <> a.session_id
        JOIN teaching_class cb ON cb.class_id = b.class_id
        WHERE ca.semester_id = cb.semester_id
          AND a.weekday = b.weekday
          AND a.start_week <= b.end_week AND b.start_week <= a.end_week
          AND a.start_section <= b.end_section AND b.start_section <= a.end_section;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[8] 教室时段重叠 % 对', v_n; END IF;

    -- 9. 同学期教师同时段重叠授课
    SELECT count(*) INTO v_n FROM session_teacher sta
        JOIN teaching_session a ON a.session_id = sta.session_id
        JOIN teaching_class ca ON ca.class_id = a.class_id
        JOIN session_teacher stb ON stb.teacher_id = sta.teacher_id AND stb.session_id <> sta.session_id
        JOIN teaching_session b ON b.session_id = stb.session_id
        JOIN teaching_class cb ON cb.class_id = b.class_id
        WHERE ca.semester_id = cb.semester_id
          AND a.weekday = b.weekday
          AND a.start_week <= b.end_week AND b.start_week <= a.end_week
          AND a.start_section <= b.end_section AND b.start_section <= a.end_section;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[9] 教师时段重叠 % 对', v_n; END IF;

    -- 10. 教学班权重之和不得超过 1
    SELECT count(*) INTO v_n FROM teaching_class
        WHERE usual_weight IS NOT NULL AND usual_weight + final_weight > 1;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[10] 权重和>1 % 个班', v_n; END IF;

    -- 11. 选课时间不得早于学期选课开始
    SELECT count(*) INTO v_n FROM enrollment e
        JOIN teaching_class tc ON tc.class_id = e.class_id
        JOIN semester s ON s.semester_id = tc.semester_id
        WHERE e.enrollment_time < s.select_start;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[11] 选课时间早于选课窗口 % 条', v_n; END IF;

    -- 12. 考试已完成必须有分数与时间
    SELECT count(*) INTO v_n FROM grade WHERE exam_status='COMPLETED'
        AND (exam_score IS NULL OR exam_time IS NULL);
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[12] 已完成考试缺分数/时间 % 条', v_n; END IF;

    -- 13. 补考时间不得早于考试时间
    SELECT count(*) INTO v_n FROM grade WHERE makeup_time IS NOT NULL AND exam_time IS NOT NULL
        AND makeup_time < exam_time;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[13] 补考早于考试 % 条', v_n; END IF;

    -- 14. 各分数均在 [0,100]
    SELECT count(*) INTO v_n FROM grade WHERE
        usual_score < 0 OR usual_score > 100 OR lab_score < 0 OR lab_score > 100
        OR exam_score < 0 OR exam_score > 100 OR original_score < 0 OR original_score > 100
        OR makeup_score < 0 OR makeup_score > 100 OR final_score < 0 OR final_score > 100;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[14] 分数越界 % 条', v_n; END IF;

    -- 15. 学生专业须属于学生所在学院
    SELECT count(*) INTO v_n FROM student s JOIN major m ON m.major_id = s.major_id
        WHERE s.major_id IS NOT NULL AND m.college_id <> s.college_id;
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[15] 专业与学院不匹配 % 条', v_n; END IF;

    -- 16. 选课学生的学籍状态应为在籍
    SELECT count(*) INTO v_n FROM enrollment e JOIN student s ON s.student_id = e.student_id
        WHERE s.status <> 'ENROLLED';
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[16] 非在籍学生选课 % 条', v_n; END IF;

    -- 17. 已发布成绩对应的选课必须有效（未退课）
    SELECT count(*) INTO v_n FROM grade g JOIN enrollment e ON e.enrollment_id = g.enrollment_id
        WHERE g.publish_status='PUBLISHED' AND e.status <> 'SELECTED';
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[17] 退课成绩已发布 % 条', v_n; END IF;

    -- 18. 免修的学生/课程/学期均存在
    SELECT count(*) INTO v_n FROM exemption x
        WHERE NOT EXISTS (SELECT 1 FROM student s WHERE s.student_id = x.student_id)
           OR NOT EXISTS (SELECT 1 FROM course c WHERE c.course_id = x.course_id)
           OR NOT EXISTS (SELECT 1 FROM semester se WHERE se.semester_id = x.semester_id);
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[18] 免修引用缺失 % 条', v_n; END IF;

    -- 19. 选课日志的选课与操作者均存在
    SELECT count(*) INTO v_n FROM enrollment_log el
        WHERE NOT EXISTS (SELECT 1 FROM enrollment e WHERE e.enrollment_id = el.enrollment_id)
           OR NOT EXISTS (SELECT 1 FROM user_account u WHERE u.user_id = el.operator_id);
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[19] 选课日志引用缺失 % 条', v_n; END IF;

    -- 20. 审计日志操作者存在
    SELECT count(*) INTO v_n FROM audit_log a
        WHERE NOT EXISTS (SELECT 1 FROM user_account u WHERE u.user_id = a.operator_id);
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[20] 审计日志操作者缺失 % 条', v_n; END IF;

    -- 21. 教学班的课程与学期均存在
    SELECT count(*) INTO v_n FROM teaching_class tc
        WHERE NOT EXISTS (SELECT 1 FROM course c WHERE c.course_id = tc.course_id)
           OR NOT EXISTS (SELECT 1 FROM semester se WHERE se.semester_id = tc.semester_id);
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[21] 教学班引用缺失 % 个', v_n; END IF;

    -- 22. 账号角色与身份字段互斥匹配
    SELECT count(*) INTO v_n FROM user_account WHERE
        (role_code='STUDENT' AND (student_id IS NULL OR teacher_id IS NOT NULL OR college_id IS NOT NULL))
        OR (role_code='TEACHER' AND (teacher_id IS NULL OR student_id IS NOT NULL OR college_id IS NOT NULL))
        OR (role_code='COLLEGE_ADMIN' AND (college_id IS NULL OR student_id IS NOT NULL OR teacher_id IS NOT NULL))
        OR (role_code='ACADEMIC_ADMIN' AND (student_id IS NOT NULL OR teacher_id IS NOT NULL OR college_id IS NOT NULL));
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[22] 账号身份不匹配 % 个', v_n; END IF;

    -- 23. 学生账号指向存在的学生
    SELECT count(*) INTO v_n FROM user_account u
        WHERE u.student_id IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM student s WHERE s.student_id = u.student_id);
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[23] 学生账号指向缺失 % 个', v_n; END IF;

    -- 24. 教师账号指向存在的教师
    SELECT count(*) INTO v_n FROM user_account u
        WHERE u.teacher_id IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM teacher t WHERE t.teacher_id = u.teacher_id);
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[24] 教师账号指向缺失 % 个', v_n; END IF;

    -- 25. 学院管理员账号指向存在的学院
    SELECT count(*) INTO v_n FROM user_account u
        WHERE u.role_code='COLLEGE_ADMIN' AND u.college_id IS NOT NULL
          AND NOT EXISTS (SELECT 1 FROM college c WHERE c.college_id = u.college_id);
    IF v_n > 0 THEN v_fail := v_fail + 1; RAISE NOTICE 'FAIL[25] 学院管理员指向缺失 % 个', v_n; END IF;

    IF v_fail = 0 THEN
        RAISE NOTICE 'verify_data: 25 项跨表一致性检查全部通过（0 违规）';
    ELSE
        RAISE EXCEPTION 'verify_data: % 项一致性检查未通过', v_fail;
    END IF;
END $$;
