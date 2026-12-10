# coexist 功能清单（ROADMAP）

> 状态取值：`planned` / `in-progress` / `done` / `dropped`。
> 「验收标准」须**可判定**（能被命令或明确检查验证）。
> 「模块」写改动的落点，并标注该模块当前所处阶段（vibe / draft / baseline）。

> 本文件是示例 `example/coexist` 的一部分：同一仓库里一个模块已 baseline、一个还在 vibe。
> overlay 里的文件不参与生成时的占位符替换，所以这里直接写示例项目名。

| # | 功能 | 模块 | 阶段 | 分支 | 状态 | 依赖 | 验收标准 |
|---|------|------|------|------|------|------|----------|
| 1 | CSV 按日期汇总金额 | `src/summary.py` | baseline | feature/summary | done | - | 规格 AC-1…AC-5 均有对应测试且通过 |
| 2 | 解析 CSV 成 (日期, 金额) 列表 | `src/parser.py` | vibe | feature/parser | in-progress | - | 样例文件能读出来；列名与列序变化尚未处理 |
