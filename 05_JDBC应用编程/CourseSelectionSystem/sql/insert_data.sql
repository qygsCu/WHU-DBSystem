-- PostgreSQL 16 · 完全虚构的演示数据。仅在空表上执行；整批事务。
-- 测试账号共享演示密码，哈希盐不同；生产环境禁止使用。
-- 数值代理键显式使用小编号，自动生成的编号从100000开始，避免序列冲突。
BEGIN;

-- college: 10 rows
INSERT INTO college (college_id, college_name, status) VALUES
    ('C01', '计算机学院', 'ACTIVE'),
    ('C02', '软件学院', 'ACTIVE'),
    ('C03', '数学与统计学院', 'ACTIVE'),
    ('C04', '电子信息学院', 'ACTIVE'),
    ('C05', '物理科学与技术学院', 'ACTIVE'),
    ('C06', '经济与管理学院', 'ACTIVE'),
    ('C07', '外国语言文学学院', 'ACTIVE'),
    ('C08', '文学院', 'ACTIVE'),
    ('C09', '生命科学学院', 'ACTIVE'),
    ('C10', '测绘学院', 'ACTIVE');

-- major: 12 rows
INSERT INTO major (major_id, major_name, college_id, status) VALUES
    ('M01', '计算机科学与技术', 'C01', 'ACTIVE'),
    ('M02', '软件工程', 'C02', 'ACTIVE'),
    ('M03', '数学与应用数学', 'C03', 'ACTIVE'),
    ('M04', '电子信息工程', 'C04', 'ACTIVE'),
    ('M05', '物理学', 'C05', 'ACTIVE'),
    ('M06', '经济学', 'C06', 'ACTIVE'),
    ('M07', '英语', 'C07', 'ACTIVE'),
    ('M08', '汉语言文学', 'C08', 'ACTIVE'),
    ('M09', '生物科学', 'C09', 'ACTIVE'),
    ('M10', '测绘工程', 'C10', 'ACTIVE'),
    ('M11', '人工智能', 'C01', 'ACTIVE'),
    ('M12', '数据科学与大数据技术', 'C03', 'ACTIVE');

-- student: 24 rows
INSERT INTO student (student_id, student_name, gender, college_id, major_id, enrollment_year, status) VALUES
    ('S001', '林晨', 'MALE', 'C01', 'M01', 2023, 'ENROLLED'),
    ('S002', '周宁', 'FEMALE', 'C02', 'M02', 2025, 'ENROLLED'),
    ('S003', '陈宇', 'MALE', 'C03', NULL, 2026, 'ENROLLED'),
    ('S004', '王悦', 'FEMALE', 'C04', 'M04', 2025, 'ENROLLED'),
    ('S005', '李航', 'MALE', 'C05', 'M05', 2025, 'ENROLLED'),
    ('S006', '赵晴', 'FEMALE', 'C06', 'M06', 2025, 'ENROLLED'),
    ('S007', '吴昊', 'MALE', 'C07', 'M07', 2025, 'ENROLLED'),
    ('S008', '郑然', 'FEMALE', 'C08', 'M08', 2025, 'ENROLLED'),
    ('S009', '孙琪', 'MALE', 'C09', 'M09', 2025, 'ENROLLED'),
    ('S010', '钱程', 'FEMALE', 'C10', 'M10', 2025, 'ENROLLED'),
    ('S011', '何雨', 'MALE', 'C01', 'M11', 2025, 'ENROLLED'),
    ('S012', '高远', 'FEMALE', 'C02', 'M02', 2025, 'ENROLLED'),
    ('S013', '许诺', 'MALE', 'C03', 'M12', 2025, 'ENROLLED'),
    ('S014', '徐佳', 'FEMALE', 'C04', 'M04', 2025, 'ENROLLED'),
    ('S015', '刘畅', 'MALE', 'C05', 'M05', 2025, 'ENROLLED'),
    ('S016', '张予', 'FEMALE', 'C06', 'M06', 2025, 'ENROLLED'),
    ('S017', '杨帆', 'MALE', 'C07', 'M07', 2025, 'ENROLLED'),
    ('S018', '黄欣', 'FEMALE', 'C08', 'M08', 2025, 'ENROLLED'),
    ('S019', '胡明', 'MALE', 'C09', 'M09', 2025, 'ENROLLED'),
    ('S020', '罗佳', 'FEMALE', 'C10', 'M10', 2025, 'ENROLLED'),
    ('S021', '宋哲', 'MALE', 'C01', 'M01', 2025, 'ENROLLED'),
    ('S022', '唐悦', 'FEMALE', 'C02', 'M02', 2025, 'ENROLLED'),
    ('S023', '沈嘉', 'MALE', 'C03', 'M03', 2025, 'ENROLLED'),
    ('S024', '郭宁', 'FEMALE', 'C04', NULL, 2026, 'ENROLLED');

-- teacher: 12 rows
INSERT INTO teacher (teacher_id, teacher_name, college_id, title, status) VALUES
    ('T001', '王清', 'C01', 'ASSOCIATE_PROFESSOR', 'ACTIVE'),
    ('T002', '李文', 'C02', 'PROFESSOR', 'ACTIVE'),
    ('T003', '陈立', 'C03', 'LECTURER', 'ACTIVE'),
    ('T004', '张远', 'C04', 'ASSOCIATE_PROFESSOR', 'ACTIVE'),
    ('T005', '赵静', 'C05', 'PROFESSOR', 'ACTIVE'),
    ('T006', '周青', 'C06', 'LECTURER', 'ACTIVE'),
    ('T007', '孙华', 'C07', 'ASSOCIATE_PROFESSOR', 'ACTIVE'),
    ('T008', '郑安', 'C08', 'PROFESSOR', 'ACTIVE'),
    ('T009', '刘宁', 'C09', 'LECTURER', 'ACTIVE'),
    ('T010', '黄毅', 'C10', 'ASSOCIATE_PROFESSOR', 'ACTIVE'),
    ('T011', '胡敏', 'C01', 'PROFESSOR', 'ACTIVE'),
    ('T012', '徐成', 'C02', 'LECTURER', 'ACTIVE');

-- course: 12 rows
INSERT INTO course (course_id, course_name, college_id, credits, hours, course_type, has_experiment, status) VALUES
    ('CR01', '数据库系统', 'C01', 3.00, 48, 'REQUIRED', TRUE, 'ACTIVE'),
    ('CR02', '软件工程', 'C02', 2.00, 32, 'REQUIRED', FALSE, 'ACTIVE'),
    ('CR03', '离散数学', 'C03', 3.00, 48, 'REQUIRED', FALSE, 'ACTIVE'),
    ('CR04', '计算机网络', 'C04', 2.00, 32, 'REQUIRED', TRUE, 'ACTIVE'),
    ('CR05', '大学物理', 'C05', 3.00, 48, 'REQUIRED', FALSE, 'ACTIVE'),
    ('CR06', '微观经济学', 'C06', 2.00, 32, 'REQUIRED', FALSE, 'ACTIVE'),
    ('CR07', '大学英语', 'C07', 3.00, 48, 'ELECTIVE', FALSE, 'ACTIVE'),
    ('CR08', '中国文学概论', 'C08', 2.00, 32, 'ELECTIVE', FALSE, 'ACTIVE'),
    ('CR09', '生物信息学', 'C09', 3.00, 48, 'ELECTIVE', TRUE, 'ACTIVE'),
    ('CR10', '地理信息系统', 'C10', 2.00, 32, 'ELECTIVE', TRUE, 'ACTIVE'),
    ('CR11', '操作系统', 'C01', 3.00, 48, 'ELECTIVE', TRUE, 'ACTIVE'),
    ('CR12', '机器学习', 'C02', 2.00, 32, 'ELECTIVE', TRUE, 'ACTIVE');

-- semester: 10 rows
INSERT INTO semester (semester_id, academic_year, term, start_date, end_date, select_start, select_end, drop_start, drop_end) VALUES
    (1, '2022-2023', 1, '2022-09-01', '2023-01-15', '2022-08-20 08:00:00', '2022-08-30 23:59:59', '2022-08-21 08:00:00', '2022-09-10 23:59:59'),
    (2, '2022-2023', 2, '2023-02-15', '2023-07-01', '2023-02-01 08:00:00', '2023-02-10 23:59:59', '2023-02-02 08:00:00', '2023-02-25 23:59:59'),
    (3, '2023-2024', 1, '2023-09-01', '2024-01-15', '2023-08-20 08:00:00', '2023-08-30 23:59:59', '2023-08-21 08:00:00', '2023-09-10 23:59:59'),
    (4, '2023-2024', 2, '2024-02-15', '2024-07-01', '2024-02-01 08:00:00', '2024-02-10 23:59:59', '2024-02-02 08:00:00', '2024-02-25 23:59:59'),
    (5, '2024-2025', 1, '2024-09-01', '2025-01-15', '2024-08-20 08:00:00', '2024-08-30 23:59:59', '2024-08-21 08:00:00', '2024-09-10 23:59:59'),
    (6, '2024-2025', 2, '2025-02-15', '2025-07-01', '2025-02-01 08:00:00', '2025-02-10 23:59:59', '2025-02-02 08:00:00', '2025-02-25 23:59:59'),
    (7, '2025-2026', 1, '2025-09-01', '2026-01-15', '2025-08-20 08:00:00', '2025-08-30 23:59:59', '2025-08-21 08:00:00', '2025-09-10 23:59:59'),
    (8, '2025-2026', 2, '2026-02-15', '2026-07-01', '2026-02-01 08:00:00', '2026-02-10 23:59:59', '2026-02-02 08:00:00', '2026-02-25 23:59:59'),
    (9, '2026-2027', 1, '2026-09-01', '2027-01-15', '2026-08-20 08:00:00', '2026-08-30 23:59:59', '2026-08-21 08:00:00', '2026-09-10 23:59:59'),
    (10, '2026-2027', 2, '2027-02-15', '2027-07-01', '2027-02-01 08:00:00', '2027-02-10 23:59:59', '2027-02-02 08:00:00', '2027-02-25 23:59:59');

-- classroom: 12 rows
INSERT INTO classroom (classroom_id, building, room_number, capacity, classroom_type) VALUES
    ('R001', '教学楼1', '101', 42, 'LAB'),
    ('R002', '教学楼1', '102', 44, 'MULTIMEDIA'),
    ('R003', '教学楼1', '103', 46, 'MULTIMEDIA'),
    ('R004', '教学楼1', '104', 48, 'LAB'),
    ('R005', '教学楼2', '101', 50, 'MULTIMEDIA'),
    ('R006', '教学楼2', '102', 52, 'MULTIMEDIA'),
    ('R007', '教学楼2', '103', 54, 'MULTIMEDIA'),
    ('R008', '教学楼2', '104', 56, 'MULTIMEDIA'),
    ('R009', '教学楼3', '101', 58, 'LAB'),
    ('R010', '教学楼3', '102', 60, 'LAB'),
    ('R011', '教学楼3', '103', 62, 'LAB'),
    ('R012', '教学楼3', '104', 64, 'LAB');

-- teaching_class: 14 rows
INSERT INTO teaching_class (class_id, course_id, semester_id, capacity, status, usual_weight, final_weight) VALUES
    (1001, 'CR01', 9, 4, 'PUBLISHED', 0.30, 0.50),
    (1002, 'CR02', 9, 30, 'PUBLISHED', 0.30, 0.70),
    (1003, 'CR03', 9, 30, 'PUBLISHED', 0.30, 0.70),
    (1004, 'CR04', 9, 30, 'PUBLISHED', 0.30, 0.50),
    (1005, 'CR05', 9, 30, 'PUBLISHED', 0.30, 0.70),
    (1006, 'CR06', 9, 30, 'PUBLISHED', 0.30, 0.70),
    (1007, 'CR07', 9, 30, 'PUBLISHED', 0.30, 0.70),
    (1008, 'CR08', 9, 30, 'PUBLISHED', 0.30, 0.70),
    (1009, 'CR09', 9, 30, 'PUBLISHED', 0.30, 0.50),
    (1010, 'CR10', 9, 30, 'PUBLISHED', 0.30, 0.50),
    (1011, 'CR11', 9, 30, 'PUBLISHED', 0.30, 0.50),
    (1012, 'CR12', 9, 30, 'PUBLISHED', 0.30, 0.50),
    (1013, 'CR01', 8, 30, 'CLOSED', 0.30, 0.50),
    (1014, 'CR12', 10, 30, 'DRAFT', NULL, NULL);

-- teaching_session: 14 rows
INSERT INTO teaching_session (session_id, class_id, classroom_id, weekday, start_section, end_section, start_week, end_week) VALUES
    (3001, 1001, 'R001', 1, 1, 2, 1, 16),
    (3002, 1002, 'R002', 2, 1, 2, 1, 16),
    (3003, 1003, 'R003', 3, 1, 2, 1, 16),
    (3004, 1004, 'R004', 4, 1, 2, 1, 16),
    (3005, 1005, 'R005', 5, 1, 2, 1, 16),
    (3006, 1006, 'R006', 6, 1, 2, 1, 16),
    (3007, 1007, 'R007', 1, 3, 4, 1, 16),
    (3008, 1008, 'R008', 2, 3, 4, 1, 16),
    (3009, 1009, 'R009', 3, 3, 4, 1, 16),
    (3010, 1010, 'R010', 4, 3, 4, 1, 16),
    (3011, 1011, 'R011', 5, 3, 4, 1, 16),
    (3012, 1012, 'R012', 6, 3, 4, 1, 16),
    (3013, 1013, 'R001', 1, 1, 2, 1, 16),
    (3015, 1001, 'R001', 3, 5, 6, 1, 16);

-- session_teacher: 15 rows
INSERT INTO session_teacher (session_id, teacher_id) VALUES
    (3001, 'T001'),
    (3002, 'T002'),
    (3003, 'T003'),
    (3004, 'T004'),
    (3005, 'T005'),
    (3006, 'T006'),
    (3007, 'T007'),
    (3008, 'T008'),
    (3009, 'T009'),
    (3010, 'T010'),
    (3011, 'T011'),
    (3012, 'T012'),
    (3013, 'T001'),
    (3001, 'T002'),
    (3015, 'T001');

-- user_account: 48 rows
INSERT INTO user_account (user_id, username, password_hash, role_code, student_id, teacher_id, college_id, status) VALUES
    (5001, 'student_001', 'pbkdf2_sha256$600000$651a9f73ac230a14ce4a3ea478980f87$5f104dec59469c2b42c112463c91b537ea058455e5dae345dc20bbc135c64e48', 'STUDENT', 'S001', NULL, NULL, 'ACTIVE'),
    (5002, 'student_002', 'pbkdf2_sha256$600000$2391d41feea6ca5ff8b3f7f1a5b6c8c8$8c6e7ff6c13fd8d93cc54556cade73397a97607766a088a6424389f8456025b2', 'STUDENT', 'S002', NULL, NULL, 'ACTIVE'),
    (5003, 'student_003', 'pbkdf2_sha256$600000$c91d391ba11b31aedbb41dcf71d295d8$97b4b25ce8ad214bf4ada07b4315a74e072440457af8ca2fb07f7657903bc13a', 'STUDENT', 'S003', NULL, NULL, 'ACTIVE'),
    (5004, 'student_004', 'pbkdf2_sha256$600000$470925c5c526e3b2ef9ca8ef0a9cb7af$68a42b95aaaa37bf8c01f4295b6d12f1fda2e2c6caf5089b17257af221883451', 'STUDENT', 'S004', NULL, NULL, 'ACTIVE'),
    (5005, 'student_005', 'pbkdf2_sha256$600000$d91abef1153f236d4459c7c463df2224$9bae0480380709007ff9bbfcc1177d7f39e80945f2edb8978ba89fe8e95ffb63', 'STUDENT', 'S005', NULL, NULL, 'ACTIVE'),
    (5006, 'student_006', 'pbkdf2_sha256$600000$9c6527dd52075baa07e0728c8e4ed112$11a8ad32886317f3e5428465692cab42a44bdd2ebb7bfccc9474a7274d6f31e9', 'STUDENT', 'S006', NULL, NULL, 'ACTIVE'),
    (5007, 'student_007', 'pbkdf2_sha256$600000$4d8f5ff300b5cd9eb16ab81706653749$bebcc16d733ce6aea55d27aef58feb3d862efe0e8e42bb2bdc46aefa4411bfe8', 'STUDENT', 'S007', NULL, NULL, 'ACTIVE'),
    (5008, 'student_008', 'pbkdf2_sha256$600000$a756b9b92d7c4c17f88d0a0c33e79ef8$7d376b7e4ddab0256b829d2f7b55cfc09a5bf4d4bc31505f9c4aa0dd010e6bf6', 'STUDENT', 'S008', NULL, NULL, 'ACTIVE'),
    (5009, 'student_009', 'pbkdf2_sha256$600000$aa83b6819cb1b9766b92307f6d2b6dd3$75686d1819e078625fa87e73c7976609161b4c86814a478d0a58f8dd5a215ad0', 'STUDENT', 'S009', NULL, NULL, 'ACTIVE'),
    (5010, 'student_010', 'pbkdf2_sha256$600000$bfff983f090fe4f35ce409286573b2f5$9da7c4c6d0267e5a4160536c0e13d5802efd46a35420d5a048427b99cf2b8e60', 'STUDENT', 'S010', NULL, NULL, 'ACTIVE'),
    (5011, 'student_011', 'pbkdf2_sha256$600000$7be53d85030eb5aba4f11a551451d6ee$0b0bd001fc26af2cde0e8cd3482a80bcd2474a6f1c837be50c9334959933c698', 'STUDENT', 'S011', NULL, NULL, 'ACTIVE'),
    (5012, 'student_012', 'pbkdf2_sha256$600000$3f3d99d0206a753ef833c2066808c7a0$65e57bfad2801f09af880a2185462e91964b125f8b5b914cf6c6c1290d3feae8', 'STUDENT', 'S012', NULL, NULL, 'ACTIVE'),
    (5013, 'student_013', 'pbkdf2_sha256$600000$a9263e9239909f45d74dd59d192eb83d$f038b6aaf36893fecded6df74f9dc40114a9130de59e6c01409707db90fc9c58', 'STUDENT', 'S013', NULL, NULL, 'ACTIVE'),
    (5014, 'student_014', 'pbkdf2_sha256$600000$df1cbd3b3ff1853e9c59f5e57bb4e214$d6f0c3558f7ecfe269ecd78c3002162bbb542331b574251475ff06f413d20bc8', 'STUDENT', 'S014', NULL, NULL, 'ACTIVE'),
    (5015, 'student_015', 'pbkdf2_sha256$600000$de9d83d75e4c69163e7d0ce47b9f6997$5763e61973f7b63b70f93831626af9dd5466bf229ff9bc785951c5653db828cf', 'STUDENT', 'S015', NULL, NULL, 'ACTIVE'),
    (5016, 'student_016', 'pbkdf2_sha256$600000$0159f61a4eee43902f3b61ec1ad58bb9$ff731eca51161b5b79bbc50662a369824de72a71554c38ba452b56886af9fa17', 'STUDENT', 'S016', NULL, NULL, 'ACTIVE'),
    (5017, 'student_017', 'pbkdf2_sha256$600000$d7b6014e459d0bab8e95bbb69135baf4$589cdf2e143fcb3ee3c8fed1c6ede0bf0617b75cae45b16d60ee21473ce91b86', 'STUDENT', 'S017', NULL, NULL, 'ACTIVE'),
    (5018, 'student_018', 'pbkdf2_sha256$600000$2b59fe643dfe4842205c69234096d979$5aaa53a27ee983393f1df3c1da16ac64a40a103478d8ca259a01c5c36ba605a2', 'STUDENT', 'S018', NULL, NULL, 'ACTIVE'),
    (5019, 'student_019', 'pbkdf2_sha256$600000$083021d5e8274b3645bd090cdd0eaeb8$f7983b335315f8252e8cf6a0a5f2f6beaf1f35d7c89026f7a935c87770782daf', 'STUDENT', 'S019', NULL, NULL, 'ACTIVE'),
    (5020, 'student_020', 'pbkdf2_sha256$600000$f26b5260c565b138fbf4edef5c51e506$0e4620c3ff66ea6743ac51061d0e7f4379158b3afe9d04867b98a1573b9f4d28', 'STUDENT', 'S020', NULL, NULL, 'ACTIVE'),
    (5021, 'student_021', 'pbkdf2_sha256$600000$ccf6c62ff31b2731eae1f8e296b3bf4e$96473830654ffe1a8daee39e76b04238f578e9c5a31cbf06c31b3a1e74843f03', 'STUDENT', 'S021', NULL, NULL, 'ACTIVE'),
    (5022, 'student_022', 'pbkdf2_sha256$600000$17f4ff90bc678166bb2d8e6f033c44d2$5837a86b30b63240c772b7d86a82cc1bebecbfa2ff5dce6a5110d91210dc2a1a', 'STUDENT', 'S022', NULL, NULL, 'ACTIVE'),
    (5023, 'student_023', 'pbkdf2_sha256$600000$61a2b22d925f6ee990c90c27f9fb6615$67385867a09a8689068fb1572a3f3b1f666658c2ef0eb6a75288c2b44de19a0f', 'STUDENT', 'S023', NULL, NULL, 'ACTIVE'),
    (5024, 'student_024', 'pbkdf2_sha256$600000$962d1715658982fbf53183623d5c00a6$8d45f482691a8ba50a2cd6a708f26517a608c15bcc0d5e4a95c393c4367119a8', 'STUDENT', 'S024', NULL, NULL, 'ACTIVE'),
    (5101, 'teacher_001', 'pbkdf2_sha256$600000$4b59a216e71d9510bb14d90525cd3473$78c0d080037352bc51560629cc7c5bf307fedddfeb065638e8afd6bf53e6d4b6', 'TEACHER', NULL, 'T001', NULL, 'ACTIVE'),
    (5102, 'teacher_002', 'pbkdf2_sha256$600000$9c88eb1d8f05c14b9c48356b05b403ed$21167535b45880f9e32146cfa3999905bed7e4b679e16fe249921695c2b7b37e', 'TEACHER', NULL, 'T002', NULL, 'ACTIVE'),
    (5103, 'teacher_003', 'pbkdf2_sha256$600000$8c14f28134e972ebb1e701600ba3e29b$e840fb8e2d27b603170ad348b8dcb7614ae6af9426f8d3fe879e3e9cac731276', 'TEACHER', NULL, 'T003', NULL, 'ACTIVE'),
    (5104, 'teacher_004', 'pbkdf2_sha256$600000$4d48c2b4cb142390d5eb2014d8f1c0cd$177c4803cd47dfed9d0cd139ac87356a7e8d82cf9f2e43081888a3957453f000', 'TEACHER', NULL, 'T004', NULL, 'ACTIVE'),
    (5105, 'teacher_005', 'pbkdf2_sha256$600000$856fc5abfded01fc2964065beeb3885e$b167c1043d7adcaa3607c1f2ef26078c0bcdd8e9de5490754497bbb6a0156618', 'TEACHER', NULL, 'T005', NULL, 'ACTIVE'),
    (5106, 'teacher_006', 'pbkdf2_sha256$600000$f2e26acebee18fb8fbbadf593eefcc64$ef460aa1ec814e974f54c4e397eee2b0abdd2db81c5e24280a6cc81a19b842d7', 'TEACHER', NULL, 'T006', NULL, 'ACTIVE'),
    (5107, 'teacher_007', 'pbkdf2_sha256$600000$111fcde608eba83c0bdbe3a17bdf71d0$7ab6f9384138a7080a877dc5944ebf652300aa9a94cf8560bb94678af89aaa11', 'TEACHER', NULL, 'T007', NULL, 'ACTIVE'),
    (5108, 'teacher_008', 'pbkdf2_sha256$600000$00e85400314027e1a5e867de3a3daf5c$d4d209bbb12db287f8af0b0ec954ac741402c2228a3b6e3183b4880fc5b5b74d', 'TEACHER', NULL, 'T008', NULL, 'ACTIVE'),
    (5109, 'teacher_009', 'pbkdf2_sha256$600000$e201b161ed25476871bf786f677fb337$7836996d6dbe1cbf243e95cebca223088e2d033595a650f7c424af49f94614b5', 'TEACHER', NULL, 'T009', NULL, 'ACTIVE'),
    (5110, 'teacher_010', 'pbkdf2_sha256$600000$359175836c4159df45f192c70bec14e4$f399a658eb8165b0f66e7b3a377896c7628f8596550bc640232b70dcaf1ef070', 'TEACHER', NULL, 'T010', NULL, 'ACTIVE'),
    (5111, 'teacher_011', 'pbkdf2_sha256$600000$6fd0b6ae79675f93051c7d0c9da4755e$b40244e9dc5c9154866f819aaec1231d5d44cfb219d3668493a03c2bbfaf6731', 'TEACHER', NULL, 'T011', NULL, 'ACTIVE'),
    (5112, 'teacher_012', 'pbkdf2_sha256$600000$27c8cc054f2419270984e6efe13fd448$1bf31639d014d19e623259729503bcfedf4c382dced08501cf9b23a0c140cb6f', 'TEACHER', NULL, 'T012', NULL, 'ACTIVE'),
    (5201, 'college_admin_01', 'pbkdf2_sha256$600000$f0c6e3bb86e24f26b1de4389652fbe0a$a6f14ca53d329cb3cde95c7698d50f86bfb8c865286e53b1f3693637a571f328', 'COLLEGE_ADMIN', NULL, NULL, 'C01', 'ACTIVE'),
    (5202, 'college_admin_02', 'pbkdf2_sha256$600000$887a8d1e654d2af771ef4c68664ac398$8200df4a1ec19ed4aee97068665559ce07b59c5c036ed6574bead3fa4a5bfdcd', 'COLLEGE_ADMIN', NULL, NULL, 'C02', 'ACTIVE'),
    (5203, 'college_admin_03', 'pbkdf2_sha256$600000$22c4803e69710f1849945f42da3bad29$ee89c90327bf812fcb1d68d1eef6f889f003b68f170ed069da9e351a228c76bd', 'COLLEGE_ADMIN', NULL, NULL, 'C03', 'ACTIVE'),
    (5204, 'college_admin_04', 'pbkdf2_sha256$600000$79b26c7f0d4b8efe767a4f852c560c76$11cae8a73ad5af5fb8afdc2a639bf2d265d61df4986a638e0f46a23e1032f1fc', 'COLLEGE_ADMIN', NULL, NULL, 'C04', 'ACTIVE'),
    (5205, 'college_admin_05', 'pbkdf2_sha256$600000$eb47e35d05e33379b2c4d5b683004cfb$19d9333c5f6744ce91501dd1b3416bc75542999a5bb8cc7fe6d56161336447a9', 'COLLEGE_ADMIN', NULL, NULL, 'C05', 'ACTIVE'),
    (5206, 'college_admin_06', 'pbkdf2_sha256$600000$348ff15f88e2f76be3889d57c2544602$52ec1e479371b7c25d41c8abf56b07a2c46de38c3b9b7908fbc157fcea7f7216', 'COLLEGE_ADMIN', NULL, NULL, 'C06', 'ACTIVE'),
    (5207, 'college_admin_07', 'pbkdf2_sha256$600000$b7273ffaa32f4fac8358f5d3bb9118bb$7a1d744748c27f326c8b77d4618f468eaf05f4f0a71c3ff7478a1a4790e77f27', 'COLLEGE_ADMIN', NULL, NULL, 'C07', 'ACTIVE'),
    (5208, 'college_admin_08', 'pbkdf2_sha256$600000$3de651a4577987a141c4408181b22bdf$bebb29172fb8112dee37cf8286671699ef4beca05036998547d34e6cd74ccb8d', 'COLLEGE_ADMIN', NULL, NULL, 'C08', 'ACTIVE'),
    (5209, 'college_admin_09', 'pbkdf2_sha256$600000$c9a226366e4c42a5d5e9cd9a09c6a7ef$695dfca90d7b269046f1796b8c3640a264d9c2c1e3098e56e7f71be051764274', 'COLLEGE_ADMIN', NULL, NULL, 'C09', 'ACTIVE'),
    (5210, 'college_admin_10', 'pbkdf2_sha256$600000$4a48eb55293b0318bc77f1c2bc5e9406$c86178331693eec09672d5b50214f8a2fa1d3c8e076482e2bc5ca54c9767d9ba', 'COLLEGE_ADMIN', NULL, NULL, 'C10', 'ACTIVE'),
    (5301, 'academic_admin', 'pbkdf2_sha256$600000$0687a25be4ff92dc3e0c230c0b139718$e993d93c64250a1df0a66ad9744cab6b785b8612d42f5bdd0d076126dca25935', 'ACADEMIC_ADMIN', NULL, NULL, NULL, 'ACTIVE'),
    (5302, 'college_admin_01_b', 'pbkdf2_sha256$600000$ab50d8fbe5ed9be5ccc9b1b04d91319c$82e0f441fd86906e0d1271b70d0e25bf8474905c78fdae6cc4bd64a75a8c8dcf', 'COLLEGE_ADMIN', NULL, NULL, 'C01', 'ACTIVE');

-- enrollment: 25 rows
INSERT INTO enrollment (enrollment_id, student_id, class_id, enrollment_time, status) VALUES
    (2001, 'S001', 1001, '2026-08-20 09:00:00', 'SELECTED'),
    (2002, 'S002', 1001, '2026-08-20 09:00:00', 'SELECTED'),
    (2003, 'S003', 1002, '2026-08-20 09:00:00', 'SELECTED'),
    (2004, 'S004', 1002, '2026-08-20 09:00:00', 'SELECTED'),
    (2005, 'S005', 1003, '2026-08-20 09:00:00', 'SELECTED'),
    (2006, 'S006', 1003, '2026-08-20 09:00:00', 'SELECTED'),
    (2007, 'S007', 1004, '2026-08-20 09:00:00', 'SELECTED'),
    (2008, 'S008', 1004, '2026-08-20 09:00:00', 'SELECTED'),
    (2009, 'S009', 1005, '2026-08-20 09:00:00', 'SELECTED'),
    (2010, 'S010', 1005, '2026-08-20 09:00:00', 'SELECTED'),
    (2011, 'S011', 1006, '2026-08-20 09:00:00', 'SELECTED'),
    (2012, 'S012', 1006, '2026-08-20 09:00:00', 'SELECTED'),
    (2013, 'S013', 1007, '2026-08-20 09:00:00', 'SELECTED'),
    (2014, 'S014', 1007, '2026-08-20 09:00:00', 'SELECTED'),
    (2015, 'S015', 1008, '2026-08-20 09:00:00', 'SELECTED'),
    (2016, 'S016', 1008, '2026-08-20 09:00:00', 'SELECTED'),
    (2017, 'S017', 1009, '2026-08-20 09:00:00', 'SELECTED'),
    (2018, 'S018', 1009, '2026-08-20 09:00:00', 'SELECTED'),
    (2019, 'S019', 1010, '2026-08-20 09:00:00', 'SELECTED'),
    (2020, 'S020', 1010, '2026-08-20 09:00:00', 'SELECTED'),
    (2021, 'S021', 1011, '2026-08-20 09:00:00', 'SELECTED'),
    (2022, 'S022', 1011, '2026-08-20 09:00:00', 'SELECTED'),
    (2023, 'S023', 1012, '2026-08-20 09:00:00', 'SELECTED'),
    (2024, 'S024', 1012, '2026-08-20 09:00:00', 'DROPPED'),
    (2025, 'S001', 1013, '2026-02-01 09:00:00', 'SELECTED');

-- grade: 23 rows
INSERT INTO grade (enrollment_id, usual_score, lab_score, exam_score, exam_type, exam_status, exam_time, original_score, makeup_score, makeup_status, makeup_time, final_score, publish_status, updated_at, published_at) VALUES
    (2001, 86, 91, 80, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 84, NULL, 'NOT_REQUIRED', NULL, 84, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2002, 50, 50, 50, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 50, 76, 'COMPLETED', '2026-12-08 09:00:00', 60, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2003, 50, NULL, 55, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 54, 52, 'COMPLETED', '2026-12-08 09:00:00', 54, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2004, 55, NULL, 48, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 50, NULL, 'ABSENT', '2026-12-08 09:00:00', 50, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2005, 85, NULL, 84, 'DEFERRED', 'COMPLETED', '2026-12-05 09:00:00', 84, NULL, 'NOT_REQUIRED', NULL, 84, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2006, 80, NULL, 0, 'DEFERRED', 'ABSENT', '2026-12-05 09:00:00', 24, 62, 'COMPLETED', '2026-12-08 09:00:00', 60, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2007, 50, 50, 45, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 48, NULL, 'PENDING', NULL, 48, 'UNPUBLISHED', '2026-12-09 10:00:00', NULL),
    (2008, 94, 91, 67, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 80, NULL, 'NOT_REQUIRED', NULL, 80, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2009, 72, NULL, 71, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 71, NULL, 'NOT_REQUIRED', NULL, 71, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2010, 75, NULL, 75, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 75, NULL, 'NOT_REQUIRED', NULL, 75, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2011, 78, NULL, 79, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 79, NULL, 'NOT_REQUIRED', NULL, 79, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2012, 81, NULL, 83, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 82, NULL, 'NOT_REQUIRED', NULL, 82, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2013, 84, NULL, 87, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 86, NULL, 'NOT_REQUIRED', NULL, 86, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2014, 87, NULL, 91, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 90, NULL, 'NOT_REQUIRED', NULL, 90, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2015, 90, NULL, 65, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 73, NULL, 'NOT_REQUIRED', NULL, 73, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2016, 93, NULL, 69, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 76, NULL, 'NOT_REQUIRED', NULL, 76, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2017, 71, 89, 73, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 76, NULL, 'NOT_REQUIRED', NULL, 76, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2018, 74, 91, 77, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 79, NULL, 'NOT_REQUIRED', NULL, 79, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2019, 77, 93, 81, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 82, NULL, 'NOT_REQUIRED', NULL, 82, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2020, 80, 75, 85, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 82, NULL, 'NOT_REQUIRED', NULL, 82, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2021, 83, 77, 89, 'NORMAL', 'COMPLETED', '2026-12-01 09:00:00', 85, NULL, 'NOT_REQUIRED', NULL, 85, 'PUBLISHED', '2026-12-09 10:00:00', '2026-12-09 10:00:00'),
    (2022, 75, NULL, NULL, 'NORMAL', 'PENDING', NULL, NULL, NULL, 'NOT_REQUIRED', NULL, NULL, 'UNPUBLISHED', '2026-11-20 10:00:00', NULL),
    (2025, 54, 54, 54, 'NORMAL', 'COMPLETED', '2026-06-15 09:00:00', 54, 50, 'COMPLETED', '2026-06-25 09:00:00', 54, 'PUBLISHED', '2026-06-26 10:00:00', '2026-06-26 10:00:00');

-- exemption: 10 rows
INSERT INTO exemption (exemption_id, student_id, course_id, semester_id, reason, recognized_at) VALUES
    (4001, 'S013', 'CR01', 9, '已通过等效课程考核（模拟认定）', '2026-09-02 10:00:00'),
    (4002, 'S014', 'CR01', 9, '已通过等效课程考核（模拟认定）', '2026-09-02 10:00:00'),
    (4003, 'S015', 'CR01', 9, '已通过等效课程考核（模拟认定）', '2026-09-02 10:00:00'),
    (4004, 'S016', 'CR01', 9, '已通过等效课程考核（模拟认定）', '2026-09-02 10:00:00'),
    (4005, 'S017', 'CR01', 9, '已通过等效课程考核（模拟认定）', '2026-09-02 10:00:00'),
    (4006, 'S018', 'CR01', 9, '已通过等效课程考核（模拟认定）', '2026-09-02 10:00:00'),
    (4007, 'S019', 'CR01', 9, '已通过等效课程考核（模拟认定）', '2026-09-02 10:00:00'),
    (4008, 'S020', 'CR01', 9, '已通过等效课程考核（模拟认定）', '2026-09-02 10:00:00'),
    (4009, 'S021', 'CR01', 9, '已通过等效课程考核（模拟认定）', '2026-09-02 10:00:00'),
    (4010, 'S022', 'CR01', 9, '已通过等效课程考核（模拟认定）', '2026-09-02 10:00:00');

-- enrollment_log: 28 rows
INSERT INTO enrollment_log (log_id, enrollment_id, operator_id, operation_type, operation_time) VALUES
    (6001, 2001, 5001, 'SELECT', '2026-08-20 09:00:00'),
    (6002, 2002, 5002, 'SELECT', '2026-08-20 09:00:00'),
    (6003, 2003, 5003, 'SELECT', '2026-08-20 09:00:00'),
    (6004, 2004, 5004, 'SELECT', '2026-08-20 09:00:00'),
    (6005, 2005, 5005, 'SELECT', '2026-08-20 09:00:00'),
    (6006, 2006, 5006, 'SELECT', '2026-08-20 09:00:00'),
    (6007, 2007, 5007, 'SELECT', '2026-08-20 09:00:00'),
    (6008, 2008, 5008, 'SELECT', '2026-08-20 09:00:00'),
    (6009, 2009, 5009, 'SELECT', '2026-08-20 09:00:00'),
    (6010, 2010, 5010, 'SELECT', '2026-08-20 09:00:00'),
    (6011, 2011, 5011, 'SELECT', '2026-08-20 09:00:00'),
    (6012, 2012, 5012, 'SELECT', '2026-08-20 09:00:00'),
    (6013, 2013, 5013, 'SELECT', '2026-08-20 09:00:00'),
    (6014, 2014, 5014, 'SELECT', '2026-08-20 09:00:00'),
    (6015, 2015, 5015, 'SELECT', '2026-08-20 09:00:00'),
    (6016, 2016, 5016, 'SELECT', '2026-08-20 09:00:00'),
    (6017, 2017, 5017, 'SELECT', '2026-08-20 09:00:00'),
    (6018, 2018, 5018, 'SELECT', '2026-08-20 09:00:00'),
    (6019, 2019, 5019, 'SELECT', '2026-08-20 09:00:00'),
    (6020, 2020, 5020, 'SELECT', '2026-08-20 09:00:00'),
    (6021, 2021, 5021, 'SELECT', '2026-08-20 09:00:00'),
    (6022, 2022, 5022, 'SELECT', '2026-08-20 09:00:00'),
    (6023, 2023, 5023, 'SELECT', '2026-08-20 09:00:00'),
    (6024, 2024, 5024, 'SELECT', '2026-08-20 09:00:00'),
    (6025, 2025, 5001, 'SELECT', '2026-02-01 09:00:00'),
    (6026, 2003, 5003, 'DROP', '2026-08-25 09:00:00'),
    (6027, 2003, 5003, 'RESELECT', '2026-08-26 09:00:00'),
    (6028, 2024, 5024, 'DROP', '2026-08-25 09:00:00');

-- audit_log: 12 rows
INSERT INTO audit_log (audit_id, operator_id, target_type, target_id, operation_type, old_value, new_value, operation_time) VALUES
    (7001, 5301, 'GRADE', '2001', 'PUBLISH', '{"publish_status": "UNPUBLISHED"}', '{"publish_status": "PUBLISHED", "final_score": 84}', '2026-12-09 10:00:00'),
    (7002, 5301, 'GRADE', '2002', 'PUBLISH', '{"publish_status": "UNPUBLISHED"}', '{"publish_status": "PUBLISHED", "final_score": 60}', '2026-12-09 10:00:00'),
    (7003, 5301, 'GRADE', '2003', 'PUBLISH', '{"publish_status": "UNPUBLISHED"}', '{"publish_status": "PUBLISHED", "final_score": 54}', '2026-12-09 10:00:00'),
    (7004, 5301, 'GRADE', '2004', 'PUBLISH', '{"publish_status": "UNPUBLISHED"}', '{"publish_status": "PUBLISHED", "final_score": 50}', '2026-12-09 10:00:00'),
    (7005, 5301, 'GRADE', '2005', 'PUBLISH', '{"publish_status": "UNPUBLISHED"}', '{"publish_status": "PUBLISHED", "final_score": 84}', '2026-12-09 10:00:00'),
    (7006, 5301, 'GRADE', '2006', 'PUBLISH', '{"publish_status": "UNPUBLISHED"}', '{"publish_status": "PUBLISHED", "final_score": 60}', '2026-12-09 10:00:00'),
    (7007, 5301, 'GRADE', '2008', 'PUBLISH', '{"publish_status": "UNPUBLISHED"}', '{"publish_status": "PUBLISHED", "final_score": 80}', '2026-12-09 10:00:00'),
    (7008, 5301, 'GRADE', '2009', 'PUBLISH', '{"publish_status": "UNPUBLISHED"}', '{"publish_status": "PUBLISHED", "final_score": 71}', '2026-12-09 10:00:00'),
    (7009, 5301, 'GRADE', '2010', 'PUBLISH', '{"publish_status": "UNPUBLISHED"}', '{"publish_status": "PUBLISHED", "final_score": 75}', '2026-12-09 10:00:00'),
    (7010, 5301, 'GRADE', '2011', 'PUBLISH', '{"publish_status": "UNPUBLISHED"}', '{"publish_status": "PUBLISHED", "final_score": 79}', '2026-12-09 10:00:00'),
    (7011, 5301, 'EXEMPTION', '4001', 'RECOGNIZE', NULL, '{"recognized": true}', '2026-09-02 10:00:00'),
    (7012, 5301, 'EXEMPTION', '4002', 'RECOGNIZE', NULL, '{"recognized": true}', '2026-09-02 10:00:00');

COMMIT;
