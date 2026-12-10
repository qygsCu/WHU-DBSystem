# 程序运行截图（实际运行输出）

本目录保存 JDBC 命令行程序的实际运行截图与运行输出。

| 文件 | 说明 |
|---|---|
| `运行截图.pdf` | 运行截图汇总文档（学生 CRUD、多表查询、事务选课/退课、异常处理，4 张图 + 图注） |
| `demo_output.txt` | 自动演示（`demo` 模式）完整文本输出：学生 CRUD、3 条多表查询、选课/退课事务、异常处理 |
| `interactive_menu.txt` | 交互式菜单运行示例：主菜单 → 多表查询 → 学生课表 → 退出 |

复现命令（在 `CourseSelectionSystem/` 目录，中文 Windows 控制台保持默认 GBK 编码即可）：

```powershell
mvn -q clean package
chcp 936
java -jar target\university-jdbc.jar demo
```

> 以上截图与文本均为程序运行的真实输出，非源代码截图。
