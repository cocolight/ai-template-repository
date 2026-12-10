# 模块规格库（py-task-cli）

一份模块一份文件：`<module>.md`。状态写在规格文件头部，没有文件的模块即 `vibe`。

| 模块 | 状态 | 代码位置 | 规格文件 | 基线版本 |
|---|---|---|---|---|
| domain | baseline | `src/py_task_cli/domain.py` | `domain.md` | `v0.1.0` |
| storage | vibe | `src/py_task_cli/storage.py` | — | — |
| main | vibe | `src/py_task_cli/main.py` | — | — |

`storage` 与 `main` 没有规格：它们还在 vibe，边界随功能变（例如「删除」会同时改两层），
现在写下来只会写下猜测。判定与回退条件见模板仓库的 `.agents/workflow.md`。

## 约定

1. 升 baseline 前，每条验收用例必须能指到具体测试；指不到的条目留在 vibe。
2. 已 baseline 的规格不改写既有结论，变更追加到「变更记录」。
3. 模块废弃时把规格移进 `archive/`，并从本表移除。
