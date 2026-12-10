# rust-slint-counter

用 Rust + [Slint](https://slint.dev/) 写的跨平台桌面计数器。

## 功能
- 点击按钮累加 / 递减计数
- 纯本地运行，无后台服务

## 环境
- Rust 1.75+
- Slint 1.8

## 构建与运行

```bash
cargo run
```

需要优化构建时：

```bash
cargo run --release
```

## 检查

```bash
cargo fmt --check
cargo clippy --all-targets -- -D warnings
cargo test
```

## 目录
- `ui/` — Slint 界面定义（`*.slint`）
- `src/` — Rust 逻辑（`src/main.rs` 含 `step` 与单元测试）
- `.agents/specs/` — 模块规格：`counter` 已 baseline，`main` / `ui` 仍在 vibe
- `logs/` — 探索日志；`logs/archive/` 存已 baseline 模块的归档
- `tests/` — 集成测试目录（当前为占位）
- `build.rs` — 编译 `.slint` 并生成 Rust 绑定

`step` 已 baseline：改它之前先读 `.agents/specs/counter.md`，行为变更要先改验收用例。

## 许可证
MIT
