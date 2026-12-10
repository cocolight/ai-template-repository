# 模块规格库（rust-slint-counter）

一份模块一份文件：`<module>.md`。状态写在规格文件头部，没有文件的模块即 `vibe`。

| 模块 | 状态 | 代码位置 | 规格文件 | 基线版本 |
|---|---|---|---|---|
| counter | baseline | `src/main.rs`（`step`） | `counter.md` | `v0.1.0` |
| main | vibe | `src/main.rs`（`main` 与回调接线） | — | — |
| ui | vibe | `ui/main.slint` | — | — |

`main` 与 `ui` 没有规格：界面还在跟着功能变（深色主题、多窗口都在 ROADMAP 里），
现在写只会写下猜测。判定与回退条件见模板仓库的 `.agents/workflow.md`。

## 约定

1. 升 baseline 前，每条验收用例必须能指到具体测试；指不到的条目留在 vibe。
2. 已 baseline 的规格不改写既有结论，变更追加到「变更记录」。
3. 纯逻辑先抽成函数再谈规格：`step` 就是为可测而抽出来的，GUI 回调本身不写规格。
