# 高校教学管理系统 · 任务五：基于 JDBC 的数据库应用编程

基于 **Java + JDBC** 的命令行数据库应用程序，访问本组自行设计的 PostgreSQL 16 数据库
`university_teaching`，实现核心实体增删改查、多表查询、事务（选课/退课）及常见数据库异常处理。

## 1. 运行环境

| 项目 | 版本/说明 |
|---|---|
| 数据库 | PostgreSQL 16（Docker 容器 `postgres:16`，端口 5432） |
| JDBC 驱动 | pgJDBC `org.postgresql:postgresql:42.7.5` |
| JDK | 17 及以上（本项目在 JDK 24 下编译，`--release 17`） |
| 构建工具 | Maven 3.9+ |
| 数据库连接 | `jdbc:postgresql://localhost:5432/university_teaching`，用户/密码 `postgres/postgres` |

## 2. 程序结构（DAO 分层）

```
com.whu.university
├── util
│   ├── DBUtil.java            # 数据库连接管理（DriverManager + 关闭/回滚）
│   └── DbExceptionMapper.java # SQLSTATE → 友好中文提示（唯一/外键/CHECK/非空/连接）
├── model
│   ├── Student.java           # 学生实体
│   ├── Course.java            # 课程实体
│   └── Teacher.java           # 教师实体
├── dao
│   ├── StudentDAO.java        # 学生完整增删改查（PreparedStatement）
│   ├── CourseDAO.java         # 课程增删改查
│   ├── TeacherDAO.java        # 教师查询
│   ├── EnrollmentDAO.java     # 选课底层数据访问（行锁、计数、冲突、日志、审计）
│   └── QueryDAO.java          # 多表业务查询（课表/名单+成绩/课程统计）
├── service
│   ├── EnrollmentService.java # 选课/退课事务 + 业务规则校验
│   └── EnrollmentException.java
└── Main.java                  # 命令行菜单 + 自动演示入口
```

`sql/` 目录为任务四的 `create_tables.sql`、`insert_data.sql`、`query.sql` 副本，以及任务五演示数据
`demo_extra.sql`。

## 3. 数据库创建步骤

1. 启动 PostgreSQL 16 容器（本机 Docker）：

   ```bash
   docker run -d --name whu-db-postgres \
     -e POSTGRES_PASSWORD=postgres -e POSTGRES_DB=postgres \
     -p 5432:5432 postgres:16
   ```

2. 创建数据库、建表、导入固定种子数据（在 `sql/` 目录执行，文件需为 UTF-8）：

   ```bash
   psql -U postgres -d postgres -v ON_ERROR_STOP=1 -f create_database.sql
   psql -U postgres -d university_teaching -v ON_ERROR_STOP=1 -f create_tables.sql
   psql -U postgres -d university_teaching -v ON_ERROR_STOP=1 -f insert_data.sql
   ```

3. 导入任务五演示数据（新增选课窗口开放的演示学期 11 与两个演示教学班，便于演示事务）：

   ```bash
   psql -U postgres -d university_teaching -v ON_ERROR_STOP=1 -f demo_extra.sql
   ```

## 4. 构建与运行

```bash
# 编译打包（生成 target/university-jdbc.jar，含 pgJDBC 依赖的 fat-jar）
mvn clean package

# 自动演示（非交互，覆盖 CRUD/多表查询/事务/异常，适合截图与回归）
java -Dfile.encoding=UTF-8 -Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8 \
     -jar target/university-jdbc.jar demo

# 交互式菜单
java -Dfile.encoding=UTF-8 -Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8 \
     -jar target/university-jdbc.jar

# 或使用 Maven 直接运行
mvn -q compile exec:java -Dexec.args="demo"
```

连接参数默认指向本机 5432 端口，可用系统属性覆盖：

```bash
java -Ddb.url=jdbc:postgresql://localhost:5432/university_teaching \
     -Ddb.user=postgres -Ddb.password=postgres -jar target/university-jdbc.jar demo
```

## 5. 功能覆盖（对应任务五最低要求）

| 要求 | 实现 |
|---|---|
| 核心实体完整增删改查 | `StudentDAO` 全量 CRUD（增/按学号查/列表/改/删），另有课程 CRUD |
| 多表查询 ≥2 条 | `QueryDAO` 提供 3 条：学生课表（5 表 INNER JOIN）、班级名单+成绩（LEFT JOIN）、课程统计（CTE+聚合） |
| 事务业务 ≥1 个 | `EnrollmentService` 选课/退课，多规则校验 + 行锁 + 日志/审计同事务原子提交/回滚 |
| 常见数据库异常处理 | `DbExceptionMapper` 统一映射 SQLSTATE；唯一约束、外键约束等均有友好提示 |

## 6. 事务业务规则

`EnrollmentService` 在单一事务内（READ COMMITTED）按固定顺序加锁并校验：

- 选课：锁定学生行、教学班行 → 班级已发布 → 在选课时间窗口内 → 无同学期同课程重复选课 →
  无免修冲突 → 未超班容量 → 无课表时段冲突 → 写入 `enrollment` + `enrollment_log` + `audit_log` → 提交。
- 退课：锁定学生行、教学班行 → 存在有效选课 → 无已发布正式成绩 → 在退课时间窗口内 →
  标记 `DROPPED` + 日志 + 审计 → 提交。
- 重新选课：若存在已退课历史记录，则恢复为 `SELECTED`（`RESELECT`），而不是重复插入，避免违反
  `(student_id, class_id)` 唯一约束。
- 任一校验失败抛出 `EnrollmentException` 并整体回滚，数据库状态不变。

## 7. 演示数据说明

- 固定种子数据为任务四的 281 条虚构记录；其 8 条业务查询均过滤 `semester_id = 9`。
- `demo_extra.sql` 新增学期 11（2027-2028 春季预选，选课/退课窗口开放）及教学班 1015（容量 30）、
  1016（容量 2），专用于演示事务成功与拒绝场景，不影响任务四查询结果。
- 演示账号/操作者为 `academic_admin`（`user_id = 5301`）；测试密码哈希仅为隔离演示库使用，禁止生产使用。

## 8. 注意事项

- 程序输出含中文，建议用 UTF-8 终端（IntelliJ IDEA 默认 UTF-8）；重定向到文件时请加
  `-Dstdout.encoding=UTF-8 -Dstderr.encoding=UTF-8`。
- 自动演示可重复运行：演示产生的选课在结束时均会退掉，重跑时会走 `RESELECT` 恢复路径。
- 如需彻底重置演示库，请重新执行第 3 节的建库/建表/导入步骤（脚本不含 `DROP`，需手动删除后重建）。
