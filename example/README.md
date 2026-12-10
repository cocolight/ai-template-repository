# 示例项目（example）

本目录放「模板文件在真实项目里长什么样」的样例，供你新建项目时参照填充。三份示例各有分工。

| 示例 | 技术栈 | 看点 |
|------|--------|------|
| `rust-slint/` | Rust + Slint | `Cargo.toml` + `ui/*.slint` + `AGENTS.md`（fmt/clippy）；`counter` 带真实 baseline 规格，`main` / `ui` 仍在 vibe |
| `python/` | Python + Typer | `pyproject.toml` + 包结构 + `AGENTS.md`（ruff/pytest）；`domain` 带真实 baseline 规格，另两个模块仍在 vibe |
| `coexist/` | 技术栈无关（overlay） | 同一仓库里一个模块已 `baseline`、一个还在 `vibe`：规格、日志、测试三处对齐 |
| `walkthrough.md` | — | 单模块从 vibe 走到 baseline 的文字讲解 |

`rust-slint/` 与 `python/` 是**完整项目**，可直接对照 [`template/`](../template/) 的同名文件，
看「填空前后」的差异 —— 这就是新建项目时该填的内容。

`coexist/` 只存**增量文件**（`overlay/`），由 `scripts/check-example.sh` 叠加到按模板生成的临时产物上再验证。
不存完整副本的理由：副本会随 `template/` 演进而漂移，且把骨架重复一遍等于有两份真相。

```bash
./scripts/check-example.sh   # 生成 → 叠加 → 跑门禁与测试 → 验草稿、归档、提示与预算
```
