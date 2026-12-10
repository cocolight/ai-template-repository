# 功能清单（ROADMAP）

> 项目：py-task-cli。状态：`planned` / `in-progress` / `done` / `dropped`。
> 「验收标准」须可判定。「阶段」写该模块当前所处阶段，判定依据见模板仓库的 `.agents/workflow.md`。

| # | 功能 | 模块 | 阶段 | 分支 | 状态 | 依赖 | 验收标准 |
|---|------|------|------|------|------|------|----------|
| 1 | 追加与渲染任务 | `src/py_task_cli/domain.py` | baseline | feature/domain | done | - | 规格 AC-1…AC-3 均有对应测试，`pytest` 通过 |
| 2 | JSON 持久化 | `src/py_task_cli/storage.py` | vibe | feature/storage | done | 1 | `PY_TASK_CLI_STORE` 指向临时文件时，`add` 后 `ls` 读得到 |
| 3 | CLI 接线（task add / ls） | `src/py_task_cli/main.py` | vibe | feature/cli | done | 1, 2 | `task add "x"` 退出码 0；`task ls` 输出 `[ ] 1 x` |
| 4 | 完成状态标记（task done / undo） | `domain.py`、`main.py` | — | feature/done-flag | planned | 1 | `task done <id>` 后 `task ls` 显示 `[x]`；domain 需先改规格与用例 |
| 5 | 导出 JSON | `main.py` | — | feature/export | planned | 3 | `task export` 输出合法 JSON |
| 6 | 彩色输出 | `main.py` | — | feature/rich-ui | planned | 3 | `task ls` 输出带颜色 |
