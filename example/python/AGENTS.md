# AGENTS.md

## 项目
py-task-cli — Python + Typer 命令行任务管理工具。

## 上下文入口
按顺序读：`AGENTS.md`（本文件）→ `ROADMAP.md` → `README.md` → 相关源码与测试。
改 `domain` 之前先读 `.agents/specs/domain.md`（该模块已 baseline）。

## 模块阶段
- `domain` 已 baseline：先改规格与验收用例，再改代码，两者同一次提交。
- `storage` / `main` 处于 vibe：直接改代码，有结论的迭代记 `logs/`，别急着写规格。
- 状态清单在 `.agents/specs/README.md`；升 baseline 前先跑 `python -m pytest`，保证每条用例都有测试。

## 语言与风格
- 代码：Python 3.10+，含类型注解。用 `ruff check` 检查、`ruff format` 格式化。
- 文档：中文为主。提交类型用 Conventional Commits 的英文前缀。

## 工作流
- 保护分支 `main`。一个功能 = 一个 `feature/<名>` 分支 = 一个 PR。
- 提交前必须通过 `ruff check .`、`ruff format --check .`、`lint-imports`、`pytest`。
- 每完成一项，更新 `ROADMAP.md` 对应行状态。
- 发版**单独走一个 PR**：同步 `pyproject.toml` 的 `version` 与 `CHANGELOG.md` → 合入 `main` → 在 `main` 上打 tag → 建 Release。命名三要素：tag 用 `vX.Y.Z`、Release title 与 tag 相同、`CHANGELOG.md` 版本节写 `[X.Y.Z] - 日期`（不带 `v`）。

## 红线
- 不得删除 / 跳过测试（含 `skip` / `xfail`）或改断言来骗过 CI；不得伪造「测试已通过」。
- `baseline` 模块不得绕过规格：行为变更必须先落到 `.agents/specs/domain.md` 的验收用例上。
- 大改动（>5 文件或 >200 行）先确认。
- 不擅自 `git commit` / `push` / `tag` / 建 Release；不提交密钥。

## 测试隔离
- 测试通过环境变量 `PY_TASK_CLI_STORE` 指向临时路径，**不要**依赖 `HOME`（Windows 上无效）。

## 安全
- 绝不提交密钥 / token。
- `tests/` 必须保持可运行。
