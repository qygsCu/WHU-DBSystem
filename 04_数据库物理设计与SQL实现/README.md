# 高校教学管理系统 · 任务四：物理设计与 SQL 实现

目标平台：**PostgreSQL 16**。依据任务一最终需求、任务二 16 实体模型、任务三《关系模式与规范化分析.pdf》最终方案及课程大作业手册任务四（第 5 页）。不使用 MySQL 专有语法，不改变最终 16 个关系的属性集合；物理表名采用小写 snake_case（例如 TeachingClass → teaching_class）。

## 1. 文件与验证状态

| 文件 | 用途 |
|---|---|
| `create_database.sql` | 创建 UTF-8 数据库 university_teaching |
| `create_tables.sql` | 16 张基础表、主外键、唯一约束、NOT NULL、CHECK、19 个显式索引及一个权重计算视图 |
| `insert_data.sql` | 16 表共 281 条虚构测试记录，整批事务 |
| `query.sql` | 8 条业务查询，严格对应手册的五类查询 |
| `verify_data.sql` | 16 表行数及 25 项跨表数据一致性检查 |
| `validate_queries.sql` | 使用 8 条原始查询构造临时视图并对结果进行断言 |
| `validate_constraints.sql` | PostgreSQL 原生 PL/pgSQL 负向及边界测试，测试结束回滚 |
| `run_all.sql` | psql 一键运行入口，失败立即停止 |
| `postgresql_run.log` | 本次 PostgreSQL 16 原生完整运行日志（含 8 查询结果与全部校验） |
| `运行截图.pdf` | PostgreSQL 16 原生运行截图（服务器版本、建表、8 条查询、校验、完成标志） |
| `compatibility_results.txt` | 早期 SQLite 辅助验证日志（已被原生 PostgreSQL 验收取代，仅存档） |
| `AI生成结果及人工修改记录.md` / `.pdf` | 本次 AI 生成方案、人工修改记录及复核要点 |

**验收状态：** 已使用 Docker 中的 PostgreSQL 16 完成原生验收——`run_all.sql` 一次跑通，末尾输出
`ALL POSTGRESQL CHECKS COMPLETED` 且 psql 退出码为 0（完整日志见 `postgresql_run.log`）。
16 表、19 索引、281 行数据、8 条查询、25 项一致性检查、23 项负向/3 项边界约束测试全部通过。
`compatibility_results.txt` 为早期环境未安装 PostgreSQL 时的 SQLite 辅助回归日志，仅作存档，不作为原生验收证据。

## 2. PostgreSQL 16 运行方式

安装 PostgreSQL 16，启动数据库服务，并确认 `psql` 已加入 PATH。下列命令在本目录中执行，`postgres` 为本地数据库管理员账户，密码按提示输入。需要 CREATE DATABASE 权限；建表阶段使用该数据库的所有者账户。

PowerShell（Windows）：

```powershell
psql --version
psql -X -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -f create_database.sql
if ($LASTEXITCODE -ne 0) { throw '创建数据库失败，请检查是否已存在或权限不足' }
psql -X -h localhost -U postgres -d university_teaching -v ON_ERROR_STOP=1 -f run_all.sql 2>&1 | Tee-Object -FilePath postgresql_run.log
if ($LASTEXITCODE -ne 0) { throw 'PostgreSQL 验收失败，请查看日志' }
```

Bash（Linux / WSL）：

```bash
psql --version
psql -X -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -f create_database.sql
# 仅当上一条成功时继续
set -o pipefail
psql -X -h localhost -U postgres -d university_teaching -v ON_ERROR_STOP=1 -f run_all.sql 2>&1 | tee postgresql_run.log
```

`run_all.sql` 依次显示服务器版本、建表与索引、初始化数据、查询结果、查询断言、数据检查、原生约束测试。末尾出现 `ALL POSTGRESQL CHECKS COMPLETED` 且 psql 退出码为 0 才表示脚本跑完。该标志已在 PostgreSQL 16 原生环境中实测通过（见 `postgresql_run.log`）。

**重复运行：** 创建库与初始化均针对空库，不含 DROP / TRUNCATE，不会静默清空已有数据。如果仅复核初始化后的演示库，运行：

```bash
psql -X -h localhost -U postgres -d university_teaching -v ON_ERROR_STOP=1 -f query.sql -f validate_queries.sql -f verify_data.sql -f validate_constraints.sql
```

注意该验收针对未改动的固定种子数据，修改数据后部分预期值可能需要同步更新。IDE 或 pgAdmin 用户可先单独执行 `create_database.sql`，连接新库，再按顺序运行各 SQL 文件；`run_all.sql` 中 `\ir` 等命令仅适用于 psql。`verify_data.sql`、`validate_constraints.sql` 应在同一连接运行，因为检查视图是临时视图。

截图建议：实际执行后截取 psql/pgAdmin 中的服务器版本、16 表行数、8 条查询结果、25 项一致性检查与负向测试 PASS 输出。保留原生 `postgresql_run.log`，不要将源代码截图替代运行结果。

## 3. 物理设计与完整性

- 学院、专业、学生、教师、课程、教室使用 VARCHAR(20) 业务编号；其余代理主键采用 BIGINT identity，默认从 100000 开始，测试数据显式使用更小的正整数，避免序列冲突。Grade 共享 Enrollment 的主键；SessionTeacher 使用复合主键。
- `student.college_id` 保持必填；`major_id` 可空。独立学院外键和 `(major_id, college_id)` 复合外键同时生效，Major 上有相应 UNIQUE。复合外键为默认 MATCH SIMPLE；NULL 专业仍需合法学院。专业跨学院调整时，可在明确审批后的事务中使用 `SET CONSTRAINTS fk_student_major_college DEFERRED`，同步调整相关学生学院后提交；未执行调整前不应随意更改。
- 其他业务唯一约束：学年+学期、教学楼+房间号、学号+教学班号、学号+课程+学期的免修记录、用户名、非空学生/教师账号身份。PostgreSQL 默认 UNIQUE 允许多个 NULL；一学院可有多个管理员。
- `teaching_class` 仅存储 `usual_weight` 与 `final_weight`。两项同时为空或同时非空，非空时位于 [0,1] 且总和不超过 1；实验权重由 `teaching_class_detail` 视图计算，不是第 17 张基础表。无实验课要求两权重之和等于 1，跨表检查由应用层负责。
- `grade` 保留 original_score / final_score，应用层计算并写入；数据库 CHECK 防止已定最终成绩不符合规则。若原总评低于60且补考已完成且实际补考分数至少60，最终记60，否则保留原总评（原总评未定则 NULL）。补考状态与成绩、时间必须匹配；仅原总评不及格才允许进入待补考/已完成/缺考状态。未安排补考可用 NOT_REQUIRED；缺考用 ABSENT。为演示统一将考试缺考记0（需求明确缓考缺考记0），成绩未录入时允许 NULL。
- `user_account` 限定四个角色和互斥身份字段；固定角色使用 CHECK 而非独立角色表。测试哈希采用 `pbkdf2_sha256$600000$<16字节盐hex>$<32字节摘要hex>`，JDK 可用 `PBKDF2WithHmacSHA256` 验证；测试账户共享演示密码 `DemoOnly!2026`，盐不同，仅用于隔离的演示库，禁止生产使用。未实现登录服务或角色授权，属于任务五。
- 默认外键 ON DELETE NO ACTION 防止孤立引用。历史数据原则上不物理删除；无关联历史记录的禁删需要服务层权限、状态和审计策略，普通外键本身无法保证。
- 物理实现选定的状态域、职称域、课程类别、教室类型、两学期制、日志编码等未改变概念结构；这些是本阶段实现约定，不是手册强制的唯一编码。`VARCHAR`、`DECIMAL` 长度/精度由 PostgreSQL 执行。

## 4. 索引设计依据

PostgreSQL 主键、UNIQUE 约束自动建立唯一 B-tree 索引；外键列不会自动建立索引。下列为额外的 19 个 B-tree 索引。复合索引按常见等值过滤键在前、范围或排序键在后设计，避免重复创建已有 PK/UK 索引。

| 索引 | 列 | 主要业务依据 |
|---|---|---|
| idx_major_college | major(college_id) | 查询学院专业，学院外键检查 |
| idx_student_college_status | student(college_id,status,student_id) | 院级教务过滤在籍学生（Q01） |
| idx_student_major_college | student(major_id,college_id) | 专业学生查询、复合外键检查 |
| idx_teacher_college | teacher(college_id) | 学院教师管理 |
| idx_course_college_status | course(college_id,status) | 学院课程筛选及外键检查 |
| idx_class_semester_course | teaching_class(semester_id,course_id) | 学期课程列表、学期统计与重复修读检查 |
| idx_class_course | teaching_class(course_id) | 跨学期课程历史、课程外键检查；上一索引首列为学期，不能替代本索引 |
| idx_session_class | teaching_session(class_id) | 教学班课表及发布完整性（Q03） |
| idx_session_room_time | teaching_session(classroom_id,weekday,start_week,start_section) | 教室排课冲突候选过滤；结束节次/周仍需区间条件 |
| idx_session_teacher_teacher | session_teacher(teacher_id,session_id) | 教师课表（Q06）；原PK以时段开头 |
| idx_account_college | user_account(college_id) | 查询院级管理员、学院引用检查 |
| idx_enrollment_class_status | enrollment(class_id,status,student_id) | 教学班名单、人数/容量检查（Q04/Q05/Q08） |
| idx_grade_publish_final | grade(publish_status,final_score) | 已发布成绩范围查询、及格统计（Q07） |
| idx_exemption_course_semester | exemption(course_id,semester_id) | 课程免修统计（Q08） |
| idx_exemption_semester | exemption(semester_id) | 学期免修列表及学期外键检查 |
| idx_enrollment_log_record_time | enrollment_log(enrollment_id,operation_time,log_id) | 追溯选退课历史、稳定时间排序 |
| idx_enrollment_log_operator | enrollment_log(operator_id) | 按操作者追踪、用户外键检查 |
| idx_audit_target_time | audit_log(target_type,target_id,operation_time) | 对象的历史变更查询 |
| idx_audit_operator_time | audit_log(operator_id,operation_time) | 按操作人、时间追溯日志 |

索引基于预期业务访问路径设计，不宣称已测得性能提升。小规模种子数据上 PostgreSQL 可能优先使用顺序扫描；应在实际 PostgreSQL 中以 `EXPLAIN (ANALYZE, BUFFERS)` 和更大数据集验证访问计划。索引不是容量控制、权限控制或区间冲突的替代品。

## 5. 测试数据（实际辅助测试计数）

所有名称、编号及教学数据均为虚构测试数据，不代表真实学校记录。学期 9 代表 2026—2027 学年第一学期，学期 8 为上一学期，学期 10 为下一学期。种子数据采用固定历史日期，不依赖运行当天。

| 关系表 | 条数 | 关系表 | 条数 |
|---|---:|---|---:|
| college | 10 | major | 12 |
| student | 24 | teacher | 12 |
| course | 12 | semester | 10 |
| classroom | 12 | teaching_class | 14 |
| teaching_session | 14 | session_teacher | 15 |
| enrollment | 25 | grade | 23 |
| exemption | 10 | enrollment_log | 28 |
| user_account | 48 | audit_log | 12 |

总计 281 条，全部 16 表均不少于 10 条。包含未分专业学生、同班多时段、同一时段多教师、跨学院选课与授课、一次退课恢复、一次退课保留、重修历史、无实验课程、缓考缺考、补考通过/失败/缺考/待补考、未出分、已发布成绩和免修等场景。

## 6. 八条查询及预期验证结果

| 查询 | 类型 | 内容 | 固定样例预期 |
|---|---|---|---|
| Q01 | 单表条件 | C03 学院在籍学生 | 3 行，含未分专业 S003 |
| Q02 | 单表条件 | 有实验的有效课程 | 6 行 |
| Q03 | 多表 INNER JOIN | S001 学期9课表 | 2 个时段，不因多教师重复 |
| Q04 | 多表 LEFT JOIN | 三个班的有效名单与已发布成绩 | 5 行；S002最终60；S022、S023显示NULL |
| Q05 | GROUP BY / HAVING | 至少2人有效修读的班级 | 11 行，每班2人 |
| Q06 | IN 子查询 | T002 当前学期授课班 | 1001、1002 共2行 |
| Q07 | EXISTS 子查询 | 当前学期已发布且最终不及格学生 | S003、S004 共2行 |
| Q08 | 多表聚合 / CTE | 按学院、课程统计有效人数、成绩、免修 | 12行；CR01选课2、出分2、均分72、及格率100%、免修10；CR12出分0、均分和及格率NULL |

分数统计仅计算有效修读、已发布且有最终分数的记录；免修只计免修人数，不参与均分与及格率。Q08 将修读与免修分别聚合，避免连接时段/教师导致重复计数。Q04 发布条件放在 LEFT JOIN 的 ON 子句，以保留缺失成绩行。

## 7. 任务五仍需落实的事务及业务约束

这些规则涉及多表、多行、权限或历史状态，不能用普通单行 CHECK 直接表达。`verify_data.sql` 用于验证样例数据的一致性，而不是拦截任意生产写入。JDBC service 层须在写入前实施规则，并通过并发测试验证：

- 时间窗口：服务加载统一规则后，非法选退课请求直接拒绝且不查询数据库；合法请求进入事务。
- 选退课：在固定锁顺序下锁定 Student 与 TeachingClass 行（`SELECT ... FOR UPDATE`），再查同学期同课程有效记录、互斥免修、班容量、课表冲突和正式成绩；新增/恢复/退课与日志一起提交。使用 PostgreSQL READ COMMITTED，在锁获取后重新检查；涉及多个对象时统一按编号加锁，所有入口遵循同一协议。免修也锁同一学生行，避免选课与免修竞争。不能仅在事务外查询 COUNT 后插入。
- 排课：检查教室容量、教师/教室/学生的重叠周次与节次；发布前至少一个时段、每时段至少一名教师；并发排课需锁定共享资源或采用可重试的 SERIALIZABLE 协议。正式发布后禁止临时调课。
- 成绩：录入前权重合法且与课程是否有实验一致。锁班及选课记录，禁止录入后修改权重。通过 `BigDecimal` 按 HALF_UP 计算原总评、按规则赋最终成绩，与审计同一事务；补考状态不可重复覆盖历史考核。正式成绩禁止正常退课。
- 免修：同学期有效修读互斥、学分不重复累计；认定与审计原子提交。
- 授权：学生只访问本人已发布成绩，教师按实际授课关系授权，院级教务按开课学院和组织归属授权，校级教务管理全校。通用审计目标按 target_type 校验；历史数据禁删，不记录密码或哈希到审计快照。
- 批量导入：整批校验后事务提交，失败整批回滚；导出受权限控制。

## 8. 验证覆盖及限制

原生验收已在 PostgreSQL 16 完成并全部通过：16 表、19 索引、281 行、8 条查询、25 项一致性检查零违规、23 项负向非法操作被拒绝（SQLSTATE 23505/23503/23502/23514）、3 项边界测试通过，所有测试写入统一回滚；覆盖未分专业/多管理员/补考通过/失败/缺考、缓考缺考记 0、未出分、重修、退课恢复等边界场景及密码哈希抽检。跨表并发、业务授权和 JDBC 事务测试属于任务五，不在本任务验收范围内。
