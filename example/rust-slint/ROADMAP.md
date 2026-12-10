# 功能清单（ROADMAP）

> 项目：rust-slint-counter。状态：`planned` / `in-progress` / `done` / `dropped`。
> 「验收标准」须可判定。「阶段」写该模块当前所处阶段，判定依据见模板仓库的 `.agents/workflow.md`。

| # | 功能 | 模块 | 阶段 | 分支 | 状态 | 依赖 | 验收标准 |
|---|------|------|------|------|------|------|----------|
| 1 | 计数加减（`step`） | `src/main.rs` | baseline | feature/counter-ops | done | - | 规格 AC-1…AC-3 均有对应测试，`cargo test` 通过 |
| 2 | GUI 接线（`increment` 回调） | `src/main.rs`、`ui/main.slint` | vibe | feature/gui-wiring | done | 1 | 点击 +/- 后界面计数正确变化；`cargo build` 通过 |
| 3 | 计数持久化（落盘） | — | — | feature/persist | planned | 1 | 重启后计数保留；`counter` 需先改规格再加持久化用例 |
| 4 | 深色主题 | `ui/main.slint` | vibe | feature/dark-theme | planned | - | 可切换深色 / 浅色主题 |
| 5 | 多窗口 | `src/main.rs`、`ui/main.slint` | vibe | feature/multi-window | planned | - | 可同时打开多个计数窗口 |
