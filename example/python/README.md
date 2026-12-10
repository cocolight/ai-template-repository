# py-task-cli

命令行任务管理工具（Python + Typer）。

## 安装

```bash
pip install .
```

## 用法

```bash
task add "写文档"
task ls
```

## 开发

```bash
pip install -e ".[dev]"
ruff check .
ruff format --check .
lint-imports
pytest
```

> 任务数据默认存于 `~/.py_task_cli.json`；可用环境变量 `PY_TASK_CLI_STORE` 覆盖（测试即用它做隔离）。

改 `domain` 之前读 `.agents/specs/domain.md`：它已 baseline，行为变更要先改规格与验收用例。

## 目录

- `src/py_task_cli/` — 源码（`domain` 纯逻辑 / `storage` 持久化 / `main` CLI 接线）
- `tests/` — 测试
- `.agents/specs/` — 模块规格：`domain` 已 baseline，`storage` / `main` 仍在 vibe
- `logs/` — 探索日志；`logs/archive/` 存已 baseline 模块的归档
- `docs/` — 文档

## 许可证

MIT
