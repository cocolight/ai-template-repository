# Changelog

本项目遵循 [Keep a Changelog](https://keepachangelog.com/zh-CN/1.1.0/) 与
[语义化版本](https://semver.org/lang/zh-CN/)。

## [Unreleased]

### Added

- 完成状态标记（`task done` / `task undo`）：见 `ROADMAP.md` 第 4 行
- 导出 JSON（`task export`）：见 `ROADMAP.md` 第 5 行

## [0.1.0] - 2026-12-08

### Added

- `task add` / `task ls`：任务追加与列表渲染，规格见 `.agents/specs/domain.md`（已 baseline）
- JSON 持久化：数据存 `~/.py_task_cli.json`，可用 `PY_TASK_CLI_STORE` 覆盖路径
