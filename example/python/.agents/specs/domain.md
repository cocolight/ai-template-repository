# 规格：domain

- 模块状态：baseline
- 代码位置：`src/py_task_cli/domain.py`
- 基线版本：`v0.1.0`
- 一句话职责：任务的数据形状与渲染格式，纯函数，不碰 I/O

> 本文件是示例项目 `example/python` 的真实规格，演示 baseline 该写成什么样。
> 格式与模板仓库的 `.agents/spec-template.md` 一致。

## 目标

- 追加任务时按当前列表长度分配递增 id，新建任务默认未完成
- 把任务列表渲染成固定格式的显示行：`[x]` / `[ ]` + id + 名称

## 非目标

- 不校验名称：空串、纯空格、重复名称都放行，校验留给 CLI 层与使用者
- 不做删除、编辑、标记完成：本模块只提供追加与渲染，`task done` 还没实现
- 不做 id 冲突回收：id 取「当前长度 + 1」，删除后可能重复（删除功能不存在）
- 不做排序、过滤、分页
- 不做持久化：存盘与读取属于 `storage`
- 不做并发保护

## 契约

| 项 | 约定 |
|---|---|
| 输入 | `add_task(tasks: list[dict], name: str)`；`render(tasks: list[dict])` |
| 输出 | `add_task` 返回新建的任务 dict，并已追加进 `tasks`；`render` 返回 `list[str]`，每项一行 |
| 依赖 | 无。纯函数，不读环境变量、不碰文件 |
| 不变式 | 调用后 `len(tasks)` 增 1；新任务 `id` 等于调用前的长度 + 1，`done` 恒为 `False`；已有任务的字段不被改写 |

## 正常流程

1. `add_task` 用 `len(tasks) + 1` 生成 id，连同 `name`、`done=False` 组成新任务。
2. 追加进列表并返回该任务对象。
3. `render` 逐条按 `[x] `（已完成）或 `[ ] `（未完成）+ id + 空格 + 名称拼行。

## 边界与异常

| 场景 | 期望行为 |
|---|---|
| 空列表调用 `add_task` | 返回 id 为 1 的任务 |
| `render` 收到空列表 | 返回空列表，不输出空行 |
| 名称含空格或非 ASCII | 原样保存与输出，不做转义或截断 |
| 名称是空串 | 允许，不报错 |
| 列表元素缺 `id` / `name` / `done` | 未定义：`KeyError` 直接向上抛，调用方须保证字段齐全 |

## 验收用例

| 编号 | 条件 | 期望 | 对应测试 |
|---|---|---|---|
| AC-1 | 空列表连续追加两个任务 | id 依次为 1、2；新任务 `done` 为 `False`；返回的对象就是刚追加进列表的那个 | `tests/test_domain.py::test_add_task_appends_with_incrementing_id` |
| AC-2 | 列表含一条未完成、一条已完成 | 渲染为 `["[ ] 1 a", "[x] 2 b"]` | `tests/test_domain.py::test_render_marks_done_state` |
| AC-3 | `render` 收到空列表 | 返回 `[]` | `tests/test_domain.py::test_render_empty_returns_no_lines` |

## 变更记录

| 日期 | 变更 | 原因 |
|---|---|---|
| 2026-12-10 | 升 baseline，初版 3 条用例 | 两轮 vibe 后数据形状与显示格式已稳定，行级行为可判定 |
