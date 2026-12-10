# 规格：counter

- 模块状态：baseline
- 代码位置：`src/main.rs`（`step` 函数与其单元测试）
- 基线版本：`v0.1.0`
- 一句话职责：把当前计数按 delta 平移，界面只负责发出增减请求

> 本文件是示例项目 `example/rust-slint` 的真实规格，与 `example/python` 的 `domain` 规格互为对照。
> 格式与模板仓库的 `.agents/spec-template.md` 一致。

## 目标

- 计数按 delta 平移：结果恒为 `counter + delta`，正负增量都接受
- 把计数运算从 GUI 回调里抽成纯函数，使行为能被单元测试固定住

## 非目标

- 不做上下界钳制：允许计数为负，也允许一直增大；不做溢出保护（超出 `i32` 时按 Rust 语义处理）
- 不做持久化：重启后计数归零，落盘属于 ROADMAP 第 3 条，还没实现
- 不做步长配置：界面把 delta 写死为 ±1，逻辑层不校验「delta 只能是 ±1」
- 不做并发保护：单窗口、单线程回调
- 不负责渲染与文案：显示在 `ui/main.slint`

## 契约

| 项 | 约定 |
|---|---|
| 输入 | `counter: i32`（当前计数），`delta: i32`（增量，正负皆可） |
| 输出 | `i32`，等于 `counter + delta` |
| 依赖 | 无。纯函数，不读全局状态、不做 I/O |
| 不变式 | 返回值与 `counter` 之差恰好是 `delta`；同一输入重复调用结果相同（无副作用） |

## 正常流程

1. 界面上的 `+1` / `-1` 按钮触发 `root.increment(delta)`。
2. Rust 侧 `on_increment` 取出当前 `counter`，调用 `step`。
3. 把返回值写回界面属性 `counter`，Slint 自动重绘。

## 边界与异常

| 场景 | 期望行为 |
|---|---|
| `counter` 为 0、`delta` 为 -1 | 返回 -1，不钳制到 0 |
| `delta` 为 0 | 返回 `counter`，无变化 |
| `counter` 为负时继续减 | 照常相减，仍不钳制 |
| `counter` 接近 `i32::MAX` | 不做溢出保护：debug 构建 panic、release 回绕，不视为缺陷 |
| 回调触发时窗口已销毁 | `weak.upgrade()` 失败即 panic；属 GUI 生命周期问题，不在本模块契约内 |

## 验收用例

| 编号 | 条件 | 期望 | 对应测试 |
|---|---|---|---|
| AC-1 | `counter=1`、`delta=1` | 返回 2 | `src/main.rs::tests::step_adds_delta` |
| AC-2 | `counter=1`、`delta=-1` | 返回 0 | `src/main.rs::tests::step_subtracts_delta` |
| AC-3 | `counter=0`、`delta=-1`（验证无下界钳制） | 返回 -1 | `src/main.rs::tests::step_allows_negative_counter` |

## 变更记录

| 日期 | 变更 | 原因 |
|---|---|---|
| 2026-12-10 | 升 baseline，初版 3 条用例 | 两轮 vibe 后「按 delta 平移、不钳制」已稳定，行为可判定 |
