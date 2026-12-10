# 贡献指南

> 本文件属于**工具层**，约束的是「改动本模板仓库」这件事。
> 生成的新项目另有一份 `CONTRIBUTING.md`（位于 `template/CONTRIBUTING.md`），那份约束的是「开发新项目」。**两者内容不同，不要互相覆盖。**

## 分支策略

- `main` 为保护分支，不要直接推送。
- 从 `main` 切 `feature/<名称>` 分支，一个功能一个分支。
- 本仓库用 `main`；生成的项目默认分支可由 `template-init.sh --branch` 指定为 `master`，模板文档一律按「默认分支」表述，不写死 `main`。

## 提交规范

- Conventional Commits，type 用英文前缀：
  `feat:`（新功能）`fix:`（修复）`docs:`（文档）`test:`（测试）`chore:`（杂项）`refactor:`（重构）`ci:`（CI）。
- 描述可用中文，简明；标题总长 ≤ 72 字符。
- 本仓库的架构决策只记在 `CHANGELOG.md`，不维护工具层 ADR（`template/.agents/adr/` 属生成物）。

## CHANGELOG 条目写法

条目即 Release 正文（发版时原样取自版本节），受机械断言与负面清单双重约束：

- 一条一事，单行写完，单条 ≤ 150 字符（CI 断言，本地检查第 4 条可跑）。
- 「（理由：…）」只给非显而易见的取舍，一句话说完；多数条目不带理由。
- 不用破折号插入语展开条目，不写推导叙事与元叙述。行文负面清单见 [AGENTS.md](AGENTS.md) §4。

## 改动该放哪

仓库分两层，**放错位置会被静默复制进用户的新项目**：

| 想做的事 | 放哪 | 是否需要改脚本 |
|---------|------|----------------|
| 让文件进新项目 | `template/` 下 | 否 |
| 只服务于本仓库 | 仓库根目录 | 否 |

复制是白名单：新增任何一层的文件都**不需要**改 `scripts/template-init.sh`。

> **改了 `template/` 的规则，别忘了回同步根仓库。** 约束新建项目以 `template/` 下的文档为准；而 `template/` 里的红线 / DoD / 工作流一旦变动，**能力必须同步到根 `AGENTS.md`**（见其 §8 同改矩阵）。本仓库没有理由不遵守它教人遵守的规则。

## 本地检查

提交前跑这两组，完整清单见 [TEMPLATE.md](TEMPLATE.md)「改完模板后的自检」：

```bash
# 1) 全量验证：与 CI 同一条命令（工具层门禁 → 产物结构 → 死链 → 共存示例 → shellcheck）
./scripts/check-all.sh

# 2) 脚本语法与人工核对（check-all 已覆盖的部分不必重复跑）
sh -n scripts/template-init.sh
shellcheck scripts/*.sh
T=$(mktemp -d) && ./scripts/template-init.sh "$T/proj"
find "$T/proj" -maxdepth 1 -mindepth 1 -not -name '.git' | sort
```

克隆后安装一次钩子，让 `git commit` 自动跑结构门禁（`--no-verify` 能绕过，不要用）：

```bash
git config core.hooksPath .githooks
```

期望：产物里**没有** `template/`、`TEMPLATE.md`、`example/`、`scripts/template-init.sh`、`.github/workflows/ci.yml`，但**有** `README.md`、`AGENTS.md`、`LICENSE`、`.github/workflows/build.yml`、`scripts/check-all.sh`、`logs/README.md`、`.agents/workflow.md`，且无 `.gitkeep`、保留 `src/` `tests/` 两个空目录。
产物在初始状态下 `./scripts/check-ready.sh` **必须红**（骨架未填实）；它转绿才说明可以开始开发。

CI 对 `example/` 的 lint/test 按改动范围触发：PR 只跑改动涉及的示例（改 `ci.yml` 本身则两个都跑），push 到默认分支（`main` / `master`）全量。

## 发版

本仓库自身也发版（已有 `v0.1.0`）。发版**单独走一个 PR**，不要混进功能 PR：改根 `CHANGELOG.md` 的 `[Unreleased]` → 合入 `main` → 在 `main` 上打 tag → 建 Release。

命名三要素：tag 用 `vX.Y.Z`（带 `v`）、Release title 与 tag 相同、`CHANGELOG.md` 版本节写 `[X.Y.Z] - 日期`（不带 `v`）。完整规则见 [AGENTS.md](AGENTS.md) §3「发版」；生成项目的同项能力见 `template/.agents/releasing.md`。

## 红线与完成定义

- 提交前请阅读 [AGENTS.md](AGENTS.md) 的「红线」。
- 改动是否算完成，以 [AGENTS.md](AGENTS.md) §5 为准。

## 许可证

本项目采用 MIT 许可证，详见 [LICENSE](LICENSE)。
