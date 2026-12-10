-- PostgreSQL 16 · 完整性约束负向测试与边界测试（PL/pgSQL）。
-- 覆盖 SQLSTATE：23505 唯一约束、23503 外键、23502 非空、23514 CHECK。
-- 每个负向测试期望被对应约束拒绝；边界测试应当成功。整体在事务内执行，测试结束统一回滚，
-- 不污染固定种子数据。配合 ON_ERROR_STOP=1，任一测试不符合预期即停止。

BEGIN;

DO $$
DECLARE
    neg_pass INT := 0; neg_total INT := 0; neg_fail INT := 0;
    bnd_pass INT := 0; bnd_total INT := 0; bnd_fail INT := 0;
BEGIN
    -- ============ 负向测试（期望被拒绝） ============

    -- 1. 学院主键重复 -> 23505
    BEGIN
        INSERT INTO college (college_id, college_name, status) VALUES ('C01','重复学院','ACTIVE');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN unique_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[1] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 2. 学生主键重复 -> 23505
    BEGIN
        INSERT INTO student (student_id, student_name, gender, college_id, major_id, enrollment_year, status)
        VALUES ('S001','重复','MALE','C01','M01',2026,'ENROLLED');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN unique_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[2] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 3. 学期学年+学期唯一 -> 23505
    BEGIN
        INSERT INTO semester (academic_year, term, start_date, end_date, select_start, select_end, drop_start, drop_end)
        VALUES ('2026-2027',1,'2026-09-01','2027-01-15','2026-08-20 08:00:00','2026-08-30 23:59:59','2026-08-21 08:00:00','2026-09-10 23:59:59');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN unique_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[3] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 4. 教室教学楼+房间号唯一 -> 23505
    BEGIN
        INSERT INTO classroom (classroom_id, building, room_number, capacity, classroom_type)
        VALUES ('R999','教学楼1','101',40,'LECTURE');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN unique_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[4] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 5. 选课 学号+教学班唯一 -> 23505
    BEGIN
        INSERT INTO enrollment (student_id, class_id, enrollment_time, status)
        VALUES ('S001',1001,'2026-08-20 09:00:00','SELECTED');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN unique_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[5] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 6. 用户名唯一 -> 23505
    BEGIN
        INSERT INTO user_account (username, password_hash, role_code, student_id, teacher_id, college_id, status)
        VALUES ('academic_admin','x','ACADEMIC_ADMIN',NULL,NULL,NULL,'ACTIVE');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN unique_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[6] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 7. 免修 学生+课程+学期唯一 -> 23505
    BEGIN
        INSERT INTO exemption (student_id, course_id, semester_id, reason, recognized_at)
        VALUES ('S013','CR01',9,'重复免修','2026-09-02 10:00:00');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN unique_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[7] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 8. 学生外键：学院不存在 -> 23503
    BEGIN
        INSERT INTO student (student_id, student_name, gender, college_id, major_id, enrollment_year, status)
        VALUES ('S998','测试','MALE','NOPE',NULL,2026,'ENROLLED');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN foreign_key_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[8] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 9. 专业外键：学院不存在 -> 23503
    BEGIN
        INSERT INTO major (major_id, major_name, college_id, status) VALUES ('M998','测试','NOPE','ACTIVE');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN foreign_key_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[9] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 10. 选课外键：学生不存在 -> 23503
    BEGIN
        INSERT INTO enrollment (student_id, class_id, enrollment_time, status)
        VALUES ('NOPE',1001,'2026-08-20 09:00:00','SELECTED');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN foreign_key_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[10] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 11. 选课外键：教学班不存在 -> 23503
    BEGIN
        INSERT INTO enrollment (student_id, class_id, enrollment_time, status)
        VALUES ('S001',999999,'2026-08-20 09:00:00','SELECTED');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN foreign_key_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[11] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 12. 成绩外键：选课不存在 -> 23503
    BEGIN
        INSERT INTO grade (enrollment_id, exam_type, exam_status, makeup_status, updated_at)
        VALUES (999999,'NORMAL','PENDING','NOT_REQUIRED',CURRENT_TIMESTAMP);
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN foreign_key_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[12] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 13. 学生姓名非空 -> 23502
    BEGIN
        INSERT INTO student (student_id, student_name, gender, college_id, major_id, enrollment_year, status)
        VALUES ('S997',NULL,'MALE','C01','M01',2026,'ENROLLED');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN not_null_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[13] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 14. 学院名称非空 -> 23502
    BEGIN
        INSERT INTO college (college_id, college_name, status) VALUES ('C998',NULL,'ACTIVE');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN not_null_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[14] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 15. 课程学时非空 -> 23502
    BEGIN
        INSERT INTO course (course_id, course_name, college_id, credits, hours, course_type, has_experiment, status)
        VALUES ('CR998','测试','C01',2,NULL,'REQUIRED',FALSE,'ACTIVE');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN not_null_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[15] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 16. 学生性别非法 -> 23514
    BEGIN
        INSERT INTO student (student_id, student_name, gender, college_id, major_id, enrollment_year, status)
        VALUES ('S996','测试','X','C01','M01',2026,'ENROLLED');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN check_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[16] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 17. 学生状态非法 -> 23514
    BEGIN
        INSERT INTO student (student_id, student_name, gender, college_id, major_id, enrollment_year, status)
        VALUES ('S995','测试','MALE','C01','M01',2026,'X');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN check_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[17] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 18. 教师职称非法 -> 23514
    BEGIN
        INSERT INTO teacher (teacher_id, teacher_name, college_id, title, status)
        VALUES ('T998','测试','C01','X','ACTIVE');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN check_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[18] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 19. 课程学分为负 -> 23514
    BEGIN
        INSERT INTO course (course_id, course_name, college_id, credits, hours, course_type, has_experiment, status)
        VALUES ('CR997','测试','C01',-1,32,'REQUIRED',FALSE,'ACTIVE');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN check_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[19] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 20. 学期 term 非法（应为 1 或 2）-> 23514
    BEGIN
        INSERT INTO semester (academic_year, term, start_date, end_date, select_start, select_end, drop_start, drop_end)
        VALUES ('2030-2031',3,'2030-09-01','2031-01-15','2030-08-20 08:00:00','2030-08-30 23:59:59','2030-08-21 08:00:00','2030-09-10 23:59:59');
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN check_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[20] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 21. 时段结束节次小于起始节次 -> 23514
    BEGIN
        INSERT INTO teaching_session (class_id, classroom_id, weekday, start_section, end_section, start_week, end_week)
        VALUES (1001,'R001',1,5,4,1,16);
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN check_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[21] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 22. 教学班权重之和大于 1 -> 23514
    BEGIN
        INSERT INTO teaching_class (course_id, semester_id, capacity, status, usual_weight, final_weight)
        VALUES ('CR01',9,30,'DRAFT',0.6,0.6);
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN check_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[22] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- 23. 考试成绩超出 [0,100] -> 23514
    BEGIN
        INSERT INTO grade (enrollment_id, exam_type, exam_status, exam_time, exam_score, makeup_status, updated_at)
        VALUES (2023,'NORMAL','COMPLETED','2026-12-01 09:00:00',101,'NOT_REQUIRED',CURRENT_TIMESTAMP);
        RAISE EXCEPTION '应失败却成功';
    EXCEPTION WHEN check_violation THEN neg_pass := neg_pass + 1;
              WHEN OTHERS THEN neg_fail := neg_fail + 1; RAISE NOTICE 'FAIL[23] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; neg_total := neg_total + 1;

    -- ============ 边界测试（应当成功，最终回滚） ============

    -- B1. 学生入学年份边界 9999、性别 OTHER
    BEGIN
        INSERT INTO student (student_id, student_name, gender, college_id, major_id, enrollment_year, status)
        VALUES ('S900','边界学生','OTHER','C01','M01',9999,'ENROLLED');
        bnd_pass := bnd_pass + 1;
    EXCEPTION WHEN OTHERS THEN bnd_fail := bnd_fail + 1; RAISE NOTICE 'BND-FAIL[1] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; bnd_total := bnd_total + 1;

    -- B2. 教室容量边界 1
    BEGIN
        INSERT INTO classroom (classroom_id, building, room_number, capacity, classroom_type)
        VALUES ('R998','边界楼','999',1,'LECTURE');
        bnd_pass := bnd_pass + 1;
    EXCEPTION WHEN OTHERS THEN bnd_fail := bnd_fail + 1; RAISE NOTICE 'BND-FAIL[2] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; bnd_total := bnd_total + 1;

    -- B3. 教学班权重边界 usual=0, final=1（和为 1）
    BEGIN
        INSERT INTO teaching_class (course_id, semester_id, capacity, status, usual_weight, final_weight)
        VALUES ('CR02',9,30,'DRAFT',0,1);
        bnd_pass := bnd_pass + 1;
    EXCEPTION WHEN OTHERS THEN bnd_fail := bnd_fail + 1; RAISE NOTICE 'BND-FAIL[3] SQLSTATE=% %', SQLSTATE, SQLERRM;
    END; bnd_total := bnd_total + 1;

    -- ============ 汇总 ============
    RAISE NOTICE 'validate_constraints: 负向测试 %/% 通过，边界测试 %/% 通过',
        neg_pass, neg_total, bnd_pass, bnd_total;

    IF neg_fail > 0 OR bnd_fail > 0 THEN
        RAISE EXCEPTION 'validate_constraints: 存在不符合预期的测试（负向失败 %，边界失败 %）', neg_fail, bnd_fail;
    END IF;
END $$;

ROLLBACK;
