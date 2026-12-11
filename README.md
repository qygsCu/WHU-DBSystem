# WHU-DBSystem

武汉大学《数据库系统》课程大作业：**大模型辅助的高校教学管理系统设计与 JDBC 实现**。包含需求分析、E-R 建模、关系模式与规范化分析、SQL 实现、Java 命令行应用，以及测试和 AI 辅助效果评价。

## 项目内容

- 数据库：16 张核心表、19 个显式索引、281 条初始化记录，每张表不少于 10 条。
- SQL：8 条业务查询，覆盖单表条件、多表连接、分组统计、嵌套查询和复杂业务统计；附数据一致性与完整性约束验证脚本。
- JDBC：采用 Model / DAO / Service 分层，支持学生与课程的交互式增删改查、教师查询、3 条多表查询、选课与退课事务及常见数据库异常处理；提供 `demo` 自动演示。

## 目录

| 目录 | 内容 |
|---|---|
| [01_项目需求分析](01_项目需求分析/) | 需求、角色、业务流程及规则清单 |
| [02_数据库概念设计](02_数据库概念设计/) | 实体属性、联系说明及 E-R 图 |
| [03_数据库逻辑结构设计与规范化分析](03_数据库逻辑结构设计与规范化分析/) | 关系模式、函数依赖、范式与分解分析 |
| [04_数据库物理设计与SQL实现](04_数据库物理设计与SQL实现/) | 建库建表、初始化、查询、校验脚本及运行证据 |
| [05_JDBC应用编程](05_JDBC应用编程/) | Maven 项目源码、演示输出及程序运行截图 |
| [06_系统测试与AI辅助效果评价](06_系统测试与AI辅助效果评价/) | 功能测试报告、执行记录及 AI 辅助效果评价 |

各阶段的 AI 生成结果与人工修改记录保存在相应目录。

## 环境与运行

使用 **PostgreSQL 16、JDK 17+、Maven 3.9+**，JDBC 驱动为 **pgJDBC 42.7.5**（由 Maven 引入）。先启动 PostgreSQL，并将 `psql`、`mvn`、`java` 加入 PATH。

从仓库根目录在 PowerShell 中按顺序执行。建库与初始化面向新环境，已有同名数据库或数据时应先核对状态，避免重复执行。

```powershell
# 1. 创建数据库、导入固定数据并执行 SQL 校验
Set-Location "04_数据库物理设计与SQL实现"
psql -X -h localhost -U postgres -d postgres -v ON_ERROR_STOP=1 -f create_database.sql
psql -X -h localhost -U postgres -d university_teaching -v ON_ERROR_STOP=1 -f run_all.sql

# 2. 导入 JDBC 演示数据并构建应用
Set-Location "../05_JDBC应用编程/CourseSelectionSystem"
psql -X -h localhost -U postgres -d university_teaching -v ON_ERROR_STOP=1 -f sql/demo_extra.sql
mvn clean package

# 3. 自动演示；去掉末尾 demo 可进入交互菜单
java "-Dfile.encoding=UTF-8" "-Dstdout.encoding=UTF-8" "-Dstderr.encoding=UTF-8" -jar target/university-jdbc.jar demo
```

JDBC 默认连接 `jdbc:postgresql://localhost:5432/university_teaching`，用户名、密码均为 `postgres`；可通过 JVM 参数 `-Ddb.url`、`-Ddb.user`、`-Ddb.password` 覆盖。演示选退课窗口为 2026-12-01 08:00:00 至 2028-02-20 23:59:59，超出时间后需调整演示配置。

详细说明见 [SQL 实现说明](04_数据库物理设计与SQL实现/README.md) 和 [JDBC 项目说明](05_JDBC应用编程/CourseSelectionSystem/README.md)。

## 验证材料与实现范围

仓库保存了 [PostgreSQL 原生验证日志](04_数据库物理设计与SQL实现/postgresql_run.log)、[JDBC 演示输出](05_JDBC应用编程/程序运行截图/demo_output.txt) 和 [20 个用例的功能测试报告](06_系统测试与AI辅助效果评价/功能测试报告.pdf)。`compatibility_results.txt` 是早期 SQLite 辅助验证记录。

交互菜单与输入校验的补充回归见 [测试记录](06_系统测试与AI辅助效果评价/交互菜单与输入校验_测试记录.txt)，包含输入检查及 PostgreSQL 18.4 隔离测试库中的 CRUD 验证。

学生、课程管理均提供新增、按编号查询、查询列表、修改、删除及返回子菜单；输入格式或范围错误时提示重输，输入流结束时正常退出。角色鉴权、成绩录入及批量导入导出仍停留在设计阶段。
