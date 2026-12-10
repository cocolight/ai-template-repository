# 示例：一个模块从 vibe 走到 baseline

这里展示同一个小模块（CSV 按日期汇总）在三处的样子：探索日志、规格基线、对应测试。
它不是可运行项目，只演示「该写成什么样」。可运行版本见 [`coexist/`](coexist/)。

## 第一步：vibe 阶段的两条日志

`logs/2026-12-08-summary-01.md`

```markdown
# 2026-12-08 summary 第 1 轮

## 目标

能不能把 CSV 读进来，按日期分组求和。

## 改动

`src/summary.py` 新增 `summarize()`，直接用 `csv.DictReader`。
取巧：日期列固定写死为 `date`，金额列写死为 `amount`；编码按 UTF-8 硬编码。
没处理空文件，也没处理金额非数字的情况。

## 结论

成立。数据能读进来，分组正确。下一轮试一下列名不同的文件会不会崩。
```

`logs/2026-12-08-summary-02.md`

```markdown
# 2026-12-08 summary 第 2 轮

## 目标

列名不同的文件会不会崩；空文件会怎样。

## 改动

加了 `date_col` / `amount_col` 两个参数。0 字节文件直接抛 `ValueError`。
金额非数字仍然不处理。

## 结论

列名问题解决；空文件抛错的行为我认可，保留。
金额非数字这块决定不做（上游保证格式）。方向已稳定，可以提炼规格。
```

## 第二步：规格基线

`.agents/specs/summary.md`（节选）

```markdown
# 规格：summary

- 模块状态：baseline
- 代码位置：`src/summary.py`
- 基线版本：`a3f21c9`
- 一句话职责：把 CSV 按日期列分组、对金额列求和

## 目标

- 把 CSV 读成按日期分组的金额汇总
- 允许指定日期列与金额列的名称

## 非目标

- 不校验金额格式（上游保证是数字）
- 不做增量更新，每次全量重算
- 不自动探测编码，固定按 UTF-8 读
- 不处理超过内存容量的大文件

## 契约

| 项 | 约定 |
|---|---|
| 输入 | 文件路径 `path`，列名 `date_col` / `amount_col` |
| 输出 | `dict[str, float]`，键为日期字符串 |
| 不变式 | 输出各值之和等于输入金额列总和 |

## 边界与异常

| 场景 | 期望行为 |
|---|---|
| 空文件 | 抛 `ValueError`，消息含文件路径 |
| 指定列不存在 | 抛 `KeyError`，消息含缺失列名 |

## 验收用例

| 编号 | 条件 | 期望 | 对应测试 |
|---|---|---|---|
| AC-1 | 三行两日期的 CSV | 返回两个键，金额分别累加 | `tests/test_summary.py::test_groups_by_date` |
| AC-2 | 空文件 | 抛 `ValueError` | `tests/test_summary.py::test_empty_file_raises` |
| AC-3 | 列名自定义 | 按指定列分组 | `tests/test_summary.py::test_custom_columns` |

## 变更记录

| 日期 | 变更 | 原因 |
|---|---|---|
| 2026-12-09 | 升 baseline，初版 | vibe 两轮后方向已稳定 |
```

## 第三步：对应测试

`tests/test_summary.py`（节选，断言行为而非实现）

```python
def test_groups_by_date(tmp_path):
    f = tmp_path / "in.csv"
    f.write_text("date,amount\n2026-12-01,10\n2026-12-01,5\n2026-12-02,7\n", encoding="utf-8")
    assert summarize(f, "date", "amount") == {"2026-12-01": 15.0, "2026-12-02": 7.0}

def test_empty_file_raises(tmp_path):
    f = tmp_path / "empty.csv"
    f.write_text("", encoding="utf-8")
    with pytest.raises(ValueError):
        summarize(f, "date", "amount")
```

## 三处值得对照的地方

1. 日志里的「取巧手段」直接成了规格里的「非目标」——这是反向规格化最省力的一步。
2. 「非目标」四条全部来自 vibe 阶段的真实妥协，不是凭空列举。
3. 每条验收用例都能在测试里指到具体函数；指不到的条目说明还没稳定，留在 vibe。
