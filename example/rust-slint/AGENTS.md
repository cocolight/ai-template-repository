# AGENTS.md

## 项目
rust-slint-counter — Rust + Slint 跨平台桌面计数器。

## 上下文入口
按顺序读：`AGENTS.md`（本文件）→ `ROADMAP.md` → `README.md` → 相关源码与测试。
改计数逻辑之前先读 `.agents/specs/counter.md`（该模块已 baseline）。

## 模块阶段
- `counter` 已 baseline：先改规格与验收用例，再改 `step` 与它的单元测试，两者同一次提交。
- `main`（回调接线）与 `ui` 处于 vibe：直接改，有结论的迭代记 `logs/`，别急着写规格。
- 状态清单在 `.agents/specs/README.md`；升 baseline 前先跑 `cargo test`，保证每条用例都有测试。

## 语言与风格
- 代码：Rust。遵守 `cargo fmt`，通过 `cargo clippy --all-targets -- -D warnings`（无 warning）。
- GUI：Slint，界面定义在 `ui/*.slint`。改界面后跑 `cargo build` 重新生成绑定。
- 文档：中文为主。提交类型用 Conventional Commits 的英文前缀。

## 工作流
- 保护分支 `main`。一个功能 = 一个 `feature/<名>` 分支 = 一个 PR。
- 提交前必须通过 `cargo fmt --check`、`cargo clippy --all-targets -- -D warnings`、`cargo test`。
- 每完成一项，更新 `ROADMAP.md` 对应行状态。
- 发版**单独走一个 PR**：同步 `Cargo.toml` 的 `version` 与 `CHANGELOG.md` → 合入 `main` → 在 `main` 上打 tag → 建 Release。命名三要素：tag 用 `vX.Y.Z`、Release title 与 tag 相同、`CHANGELOG.md` 版本节写 `[X.Y.Z] - 日期`（不带 `v`）。

## 红线
- 不得删除 / 跳过测试（含 `#[ignore]`）或改断言来骗过 CI；不得伪造「测试已通过」。
- `baseline` 模块不得绕过规格：行为变更必须先落到 `.agents/specs/counter.md` 的验收用例上。
- 大改动（>5 文件或 >200 行）先确认。
- 不擅自 `git commit` / `push` / `tag` / 建 Release；不提交密钥。

## 安全
- 绝不提交密钥 / token。
- `tests/` 必须保持可运行。
