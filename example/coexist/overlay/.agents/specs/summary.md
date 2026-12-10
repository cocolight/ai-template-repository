# 规格：summary

- 模块状态：baseline
- 代码位置：`src/summary.py`
- 基线版本：`v0.1.0`
- 一句话职责：把 CSV 按日期列分组、对金额列求和

> 本文件是示例 `example/coexist` 的一部分，演示 baseline 状态该写成什么样。

## 目标

- 把 CSV 读成按日期分组的金额汇总
- 允许指定日期列与金额列的名称

## 非目标

- 不校验金额格式，非数字直接抛 `ValueError`（上游保证是数字）
- 不做增量更新，每次全量重算
- 不自动探测编码，固定按 UTF-8 读
- 不处理无法一次性读入内存的大文件
- 不做日期格式归一化，键就是原始字符串

## 契约

| 项 | 约定 |
|---|---|
| 输入 | 文件路径 `path`，可选列名 `date_col` / `amount_col`，默认 `date` / `amount` |
| 输出 | `dict[str, float]`，键为日期原始字符串，值为金额合计 |
| 异常 | 文件无表头抛 `ValueError`；指定列不存在抛 `KeyError` |
| 不变式 | 无异常时，输出各值之和等于输入金额列所有行之和 |

## 正常流程

1. 以 UTF-8 打开文件，用 `csv.DictReader` 读表头。
2. 校验 `date_col` 与 `amount_col` 在表头中。
3. 逐行按日期累加金额。
4. 返回字典。

## 边界与异常

| 场景 | 期望行为 |
|---|---|
| 0 字节文件 | 抛 `ValueError`，消息含文件路径 |
| 只有表头、无数据行 | 返回 `{}` |
| 列名不存在 | 抛 `KeyError`，消息含缺失列名 |
| 自定义列名 | 按指定列分组，行为与默认列一致 |

## 验收用例

| 编号 | 条件 | 期望 | 对应测试 |
|---|---|---|---|
| AC-1 | 3 行数据、涉及 2 个日期 | 返回 2 个键，金额分别累加 | `tests/test_summary.py::SummaryTest::test_groups_by_date_and_sums_amount` |
| AC-2 | 只有表头 | 返回 `{}` | `tests/test_summary.py::SummaryTest::test_header_only_returns_empty_dict` |
| AC-3 | 表头缺少 `date` 列 | 抛 `KeyError` | `tests/test_summary.py::SummaryTest::test_missing_column_raises_key_error` |
| AC-4 | 0 字节文件 | 抛 `ValueError` | `tests/test_summary.py::SummaryTest::test_empty_file_raises_value_error` |
| AC-5 | 使用自定义列名 `day` / `value` | 按指定列分组求和 | `tests/test_summary.py::SummaryTest::test_custom_column_names` |

## 变更记录

| 日期 | 变更 | 原因 |
|---|---|---|
| 2026-12-10 | 升 baseline，初版 5 条用例 | 原型两轮后方向稳定，行级行为已可判定 |
