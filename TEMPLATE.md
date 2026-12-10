# 这是一个「面向 AI 协作开发」的项目模板

本仓库是项目模板。新项目请用它生成一个**干净、独立、默认分支为 `main`（或 `master`）** 的新仓库。

> **仓库分两层**：根目录是「工具层」（本文件、生成脚本、活文档示例），[`template/`](template/) 是「数据层」（项目骨架，会被整目录复制进新项目）。**只有 `template/` 下的内容会进新项目。**

## 生成新项目（推荐）

```bash
# ① 克隆模板仓库到本地（目录名自取，示例为 my-project；HTTPS 形式无需配置 SSH key）
git clone https://github.com/cocolight/ai-template-repository.git my-project

# ② 进入克隆下来的模板仓库
cd my-project

# ③ 生成新项目，参数是「新项目路径」
#    可指向尚不存在的目录（脚本会创建）；必须在模板仓库之外
./scripts/template-init.sh ../my-app
```

| 命令 | 作用 |
|------|------|
| `git clone https://github.com/cocolight/ai-template-repository.git my-project` | 把模板仓库克隆到本地 `my-project/`（此目录只是"蓝本"，用完可删） |
| `cd my-project` | 进入模板仓库；脚本按当前所在的仓库定位模板根，**必须在仓库内执行** |
| `./scripts/template-init.sh ../my-app` | 以模板为蓝本，在 `../my-app` 生成新项目：复制 `template/` 下的内容、替换 `{{PROJECT_NAME}}`/`{{YEAR}}`、`git init -b <分支>`（默认 `main`）并创建首次提交 |

上面第 ③ 步里的路径就是新项目的位置，**不要**填在模板仓库内部——脚本会拒绝并报错（防止自我复制、误删模板的 `.git`）。

> 若你 fork 或改名了本模板，请把上面的克隆地址换成你自己的仓库地址。

`template-init.sh` 会：

- 复制 [`template/`](template/) 下的全部内容到新路径（**白名单**：工具层文件物理上不在 `template/` 里，因此无需维护排除清单）；复制阶段跳过所有 `.gitkeep` 占位文件（在复制阶段跳过，不是复制后再删）；
- 把 `{{PROJECT_NAME}}` 与 `{{YEAR}}` 占位符替换为实际值；
- 在新目录 `git init`（默认分支 `main`，可用 `--branch master` 指定）并创建首次提交。

若 `template/` 目录不存在（例如克隆不完整、稀疏检出），脚本以退出码 5 硬失败并提示仓库结构损坏 —— 它**不会**回退到「复制仓库根目录」，因为那会把工具层文件混进你的新项目。

选项：`--dry-run`（只看将做什么，不写文件）、`--force`（允许写入非空目录）、`--branch <名称>`（默认分支名，默认 `main`，沿用 `master` 的仓库传 `master`；非法分支名直接拒绝）。

## 手动使用（不用脚本）

1. 把 `template/` 目录下的**全部内容**复制为你新项目的内容（等价于 `cp -a template/. <新项目>/`）；`.gitkeep` 占位文件**不要复制**，但要把 `src/`、`tests/` 两个空目录用 `mkdir` 建出来（否则它们会随占位文件一起消失；`scripts/` 有真实脚本，不需要重建）；
2. 全局替换 `{{PROJECT_NAME}}` 与 `{{YEAR}}`；
3. 填好 `AGENTS.md` §2「常用命令」表与 `README.md` 的 TODO；
4. `git init -b main && git add -A && git commit -m "chore: initialize project"`（沿用 `master` 就把 `-b main` 换成 `-b master`）。

## 模板包含什么

以下文件都在 [`template/`](template/) 目录下，生成新项目时会出现在新项目里。

| 文件 | 作用 |
|------|------|
| `AGENTS.md` | 给 AI 编码助手的规则：项目与术语、路由表、常用命令、红线（分级）、DoD、单一事实源坐标、同改矩阵 |
| `README.md` | 项目说明骨架（含 TODO 占位） |
| `ROADMAP.md` | 功能清单：**模块**（改动落点）/ **阶段** / 分支 / 状态 / 依赖 / **验收标准** 列 |
| `CONTRIBUTING.md` | 分支 / 提交 / PR 规范、本地检查与钩子安装 |
| `CHANGELOG.md` | 变更记录骨架（Keep a Changelog） |
| `.agents/workflow.md` | 模块三阶段（vibe / draft / baseline）与状态迁移，本模板的流程核心 |
| `.agents/spec-template.md` | 单份模块规格模板：目标 / 非目标 / 契约 / 边界 / 验收用例 / 变更记录 |
| `.agents/specs/README.md` | 模块规格库的契约与人工维护的模块清单 |
| `.agents/spec-draft.conf` | `spec-draft.sh` 的探测规则（找模块路径 / 抽符号 / 认测试），换技术栈只改这里 |
| `.agents/test-cmd` `.agents/lint-cmd` | 测试与 Lint 命令各一行，`check-all.sh` 直接读 |
| `.agents/architecture.md` | 架构与代码约定（含分层、参考实现索引、腐化信号） |
| `.agents/configuration.md` | 仓库与项目配置说明（环境 / Git / 行尾 / 门禁脚本分工 / CI / 分支保护 / 依赖安全 / 文档站） |
| `.agents/definition-of-done.md` | 完成定义（DoD）+ 按类型与按模块状态的差异 + 测试质量基线 |
| `.agents/extension-points.md` | 「要加 X 改哪里」：转规格 / 换技术栈 / 加规则 / 文档 / CI 检查 / 决策 / skill |
| `.agents/releasing.md` | 发版流程：前置条件、命名规则（tag / Release title / CHANGELOG 版本节）、升位判据、常见错误 |
| `.agents/adr/` | 架构决策记录（含模板与两条记录：ADR 采用、规格草稿脚本） |
| `.agents/skills/README.md` | AI skill 的契约与工具映射 |
| `.agents/skills/project-onboarding/SKILL.md` | 流程型 skill：新项目按开工清单填到可开发（模板只预置流程型，不预置内容型） |
| `logs/README.md` | 探索日志格式（目标 / 改动 / 结论）与归档规则 |
| `LICENSE` | MIT 许可证正文（年份与项目名已由脚本填好） |
| `THIRD-PARTY.md` | 第三方依赖许可证记录（每引入一个直接依赖须登记：许可证 / 用途 / 是否随分发） |
| `.gitignore` / `.gitattributes` | 依赖忽略规则；强制库内 LF，防止脚本在 Windows 被检出为 CRLF |
| `.github/workflows/build.yml` | CI 门禁骨架：快速门禁 + 发版守卫（安装依赖 step 在填实前是硬失败） |
| `.github/pull_request_template.md` | PR 描述骨架：做了什么 / 关联 ROADMAP 行与模块阶段 / 检查项 |
| `.githooks/pre-commit` | 提交前门禁，调 `scripts/check-fast.sh`（需 `git config core.hooksPath .githooks`） |
| `scripts/check-all.sh` | 门禁 + 测试 + Lint 一条命令跑完，与 CI 同源 |
| `scripts/check-fast.sh` | 结构类断言（规格四节、日志三节、路由表、命令引用），本地钩子与 CI 共用 |
| `scripts/check-ready.sh` | 就绪检查：待填项 / CI 三步 / README TODO / ROADMAP 占位 / 示例表 |
| `scripts/spec-draft.sh` | 规格草稿生成：只搬运素材，状态固定 draft |
| `scripts/log-archive.sh` | 合并已 baseline 模块的探索日志并删分文件 |
| `scripts/context-budget.sh` | 算一次任务的最小读取集与行数 |
| `src/` `tests/` | 空目录（占位文件不复制，目录保留） |

> 模板**不往 `docs` 放任何东西**：`docs` 全归使用者文档，按需自建。工程协作文档一律在 `.agents/`。判据只有一条：**不读它 AI 会做错事吗？** 会 → `.agents/`；不会 → `docs`。这条分工同时写进了产物里的 `README.md` 与 `AGENTS.md`。

`example/` 下两个填好的示例（Python / Rust）在**仓库根**，仅供参照，**不会**复制进新项目。

## 新项目开工清单

按顺序做。第 1–7 步是「改文件」，第 8 步是「改外部设置」。每条写明 **改哪个文件 / 改什么 / 怎么算改对**。

> **就绪门槛**：第 2 步的 §2/§8、第 5 步的两行命令、第 6 步的 build.yml 未填实前，项目处于未就绪状态——AI 不得声称「已跑过测试 / 检查」（`template/AGENTS.md` §2 已有此护栏），验证结论一律标注「未验证」。

> `.gitkeep` 占位文件只服务于模板仓库自身（让 Git 能跟踪空目录），`template-init.sh` **在复制阶段就跳过它们**，所以产物里**不含任何 `.gitkeep`**；而只含占位文件的空目录（`src/`、`tests/`）仍然保留，只是里面没有占位文件。`scripts/` 已有真实文件，不涉及占位。新项目里不用再手工清理占位文件。
>
> 唯一残留限制：Git 本身不跟踪空目录，所以 `src/`、`tests/` 不会进入新项目的**首次提交**。往里面放进第一个真实文件（例如初始化骨架、写第一个测试）就会被自动纳入版本控制，无需额外操作。
>
> 下表所有路径都是**新项目内**的路径（产物里已不含 `template/` 这一层）。

| # | 文件 | 改什么 | 怎么算改对 |
|---|------|--------|-----------|
| 1 | 代码骨架与依赖清单 | 用本项目技术栈的初始化方式落下骨架，再把项目名、版本、描述、许可证等元信息填成真实值 | 项目能构建 / 启动 |
| 2 | `AGENTS.md` | §0 把「一句话说明本项目做什么」写实；**§2 五行命令全部填上**（安装依赖 / 运行 / 测试 / Lint / 格式化检查）；**§8 坐标表全部填上**（每行指向唯一事实源的位置） | §2 与 §8 表里不再有「（待填）」 |
| 3 | `README.md` | 开头的简介、`## 功能` 列表，以及 3 处 `<!-- TODO -->`（安装 / 运行 / 测试命令） | 文件里不再有 `TODO` |
| 4 | `ROADMAP.md` | 写首批功能；每条「验收标准」必须**能被命令或明确检查验证**；「阶段」列按 `.agents/workflow.md` 填 | 每条你都能说出"怎么验证它完成了" |
| 5 | `.agents/test-cmd` + `.agents/lint-cmd` | 各写一行真实命令（测试 / Lint 与格式检查）；文件里已有注释放着示例 | `./scripts/check-all.sh` 能跑通这两步 |
| 6 | `.github/workflows/build.yml` | 把「安装依赖（未就绪）」step 换成真实命令（文件里的注释已列出要填哪几步） | 本地跑一遍同样的命令，全绿 |
| 7 | `.agents/architecture.md` | §1 补目录分层；§3 补本项目技术栈的错误处理策略；§7 参考实现索引填第一行 | 与代码实际结构一致 |
| 8 | `CONTRIBUTING.md` | 「本地检查」那一行填成本项目的真实命令 | 与 `AGENTS.md` §2 完全一致 |
| 9 | `./scripts/check-ready.sh`（不是文件，是命令） | 逐项整改到全绿 | 命令退出码为 0 |
| 10 | GitHub 仓库设置（不是文件） | 启用 Actions → 收紧 Workflow permissions → 为默认分支（`main` 或 `master`）开分支保护 + required status checks | 见 [.agents/configuration.md](template/.agents/configuration.md) §4.2 |

第 10 步的坑：required status checks 的名字**必须等于 workflow 里的 job 名**。`build.yml` 的 job id 是 `test` 且未设 `name`，所以在列表里搜 `test`；一旦改了 job 名，这里要同步改。

**若仓库要公开（可选，不属于上面 8 步）**：GitHub 还推荐一组社区健康文件（行为准则、安全策略、求助渠道、issue 表单），新项目里**没带** —— 这是有意不预置：它们全都要项目级信息（举报渠道、求助渠道、issue 字段），预置只会得到一份写着 TODO 的存根，对私有仓库也没有意义。真要公开时，GitHub 在 **Insights → Community Standards** 会列出缺哪几项，每项都有 **Add** 按钮可直接套官方模板新建。详见 [.agents/configuration.md](template/.agents/configuration.md) §4。

**若要做文档站（可选，不属于上面 8 步）**：`docs` 可以整体当作静态站发布源 —— 工程文档在 `.agents/`，不会被带上。要注意发布出去的内容**在公网可访问，即使仓库是私有的**，所以 `docs` 里不要放内部草稿。详见 [.agents/configuration.md](template/.agents/configuration.md) §6。

**开工前先跑这两条自检**：

```bash
# 1) 占位符应已被脚本全部替换 —— 无输出即为干净
#    注意：这条要在「新项目目录内」执行。在模板仓库里执行会命中 template/
#    下的占位符，那是预期的。
#    只检查两个真实占位符；`${{ }}` 是 GitHub Actions 表达式，不是占位符，不应被误报。
grep -rnE '\{\{(PROJECT_NAME|YEAR)\}\}' . --exclude-dir=.git

# 2) 脚本索引权限（Linux / macOS 克隆后 ./x.sh 才不会 Permission denied）
git ls-files -s scripts/
```

环境 / Git / 行尾 / CI / 分支保护 / 依赖安全 / 文档站的完整核对清单见 [.agents/configuration.md](template/.agents/configuration.md) §7。

## 哪些文件不要改

新项目里有几处内容是「判定基准」或「安全底线」，改了整套规范就失效。分四类。

> 本节所有路径都是**新项目内**的路径。

### 一、完全不要动

| 文件 | 为什么不能改 | 要变怎么办 |
|------|------------|-----------|
| `LICENSE` | MIT 正文是法律文本，逐字固定；开头的年份与项目名已由脚本填好 | 换许可证 = 整体替换成另一份官方文本，不做局部编辑 |
| `.gitattributes` | 它强制库内 LF；改了会让 Windows 检出脚本变成 CRLF（报 `bad interpreter`） | 只增不改，且必须保留 `*.sh text eol=lf` |
| `.agents/adr/` 中「已接受」的记录 | 决策记录的价值就在于不可篡改，改了就无从回溯当时为什么这样定 | 新增一条 ADR 说明变更，旧记录原样保留 |

### 二、可以补，但不得削弱

| 文件 / 位置 | 不许做的事 |
|------------|-----------|
| `AGENTS.md` §1 路由表、§3 工作流、§4 红线、§5 DoD、§7 安全、§8 坐标表、§9 同改矩阵 | 不得删条目、不得放宽（例如把"不得删除测试"删掉）。§0 与 §2 留给项目搭建者填；§8 坐标表保留表头结构、只填「待填」处。§1 路由表可以加行，但删行会让 `check-fast.sh` 失败 |
| `.agents/workflow.md` 的状态定义 | 三态与判定依据是硬规则，不得删改；可在末尾追加项目自己的细化条款 |
| `.agents/definition-of-done.md` | 不得为了让某个功能"达标"而放宽条件 —— 这正是模板定义的「伪完成」 |
| `.agents/releasing.md` | 命名三要素（tag `vX.Y.Z` / Release title 跟 tag / CHANGELOG 不带 `v`）是硬规则，不得改；只能按项目实际情况**追加**预发布等约定 |
| `scripts/check-fast.sh` | 不得删断言、不得改成只警告。提示级检查（`⚠`）可以加，阻断级不能减 |
| `scripts/check-ready.sh` | 不得删检查项；它只在配置阶段红，不影响日常提交 |
| `.agents/spec-draft.conf` | 可以按技术栈改三个键，但不得删除任一个键（`check-fast.sh` 会红）；它是配置，不是决策记录 |
| `.github/workflows/build.yml` | 要填真实命令，但不得删掉 `scripts/check-all.sh` 调用与 `Release guard` job、不得改成 `\|\| true`、不得把未就绪的硬失败改回空转警告 |
| `.gitignore` | 可以追加语言相关规则，但不得删除密钥段（`.env`、`*.key`、`*.pem`） |

确需调整流程类条文（例如 `CONTRIBUTING.md` 的分支策略）时，请在 PR 里写明理由，并同步 `AGENTS.md`，避免两份文档互相打架。

### 三、只追加，不回头改

| 文件 | 规则 |
|------|------|
| `CHANGELOG.md` | 已发布版本的条目不再修改；新改动追加到 `Unreleased` |
| `ROADMAP.md` 中已标 `done` 的行 | 状态可回溯，不删行、不改写已完成功能的验收标准；归档移动除外（`done` / `dropped` 累计约 20 条时把最旧的移入 `docs/archive/`，规则见 `ROADMAP.md` 头部） |
| `.agents/specs/*.md` 中已 `baseline` 的结论 | 变更追加到「变更记录」，不改写既有目标与验收用例 |
| `.agents/specs/README.md` 模块清单 | 状态列必须与规格头部一致（`check-fast.sh` 双向比对），不能只改一处 |
| `logs/archive/*.md` | 归档只写一次，不改写已合并的轮次结论（原始全文在 git 历史里） |
| `THIRD-PARTY.md` | 第三方依赖许可证记录；已登记的依赖不得删除或篡改其许可证信息（移除依赖时保留该行并标注状态） |

### 四、不在你的项目里（别去找）

`template/`、`TEMPLATE.md`、`payload.txt`、根的 `scripts/`（生成器与门禁）、根的 `.githooks/`、`.github/workflows/ci.yml`、`example/`、`.workbuddy/` 是**工具层**文件，物理上就不在复制源 `template/` 里，生成新项目时被自然排除 —— 新项目里**根本不存在**。根 `.github/pull_request_template.md` 也是工具层（本仓库自己的 PR 骨架）；注意产物里的 `.github/pull_request_template.md` 是 `template/` 下那份 payload，**不是**它。

## 维护模板仓库自身

**复制规则是白名单**：只有 `template/` 下的内容会被复制进新项目。根目录的 `README.md`、`AGENTS.md`、`CONTRIBUTING.md`、`ROADMAP.md`、`CHANGELOG.md`、`LICENSE`、`.gitignore`、`.gitattributes`、`TEMPLATE.md`、`payload.txt`、`scripts/`、`.githooks/`、`example/`、`.github/workflows/ci.yml`、`.github/pull_request_template.md` 全部是工具层，物理上不在 `template/` 里。

因此：

- 新增「仅供模板自用」的文件 → **直接放仓库根，不用改脚本**；
- 新增「要进新项目」的文件 → **直接放 `template/` 下**，并在 [`payload.txt`](payload.txt) 加一行；
- 生成器永远不用改：复制是白名单，清单只服务于校验。清单原本硬编码在 `ci.yml` 的一个 step 里，挪成独立文件后负担没增加，只是位置集中、门禁与文档都能读同一份。

**必须保持的仓库性质**：

| 性质 | 原因 | 检查 |
|------|------|------|
| 通用文件不绑定具体技术栈 | 本模板对所有技术栈通用；语言 / 工具的具体示例**只放 `example/`**，不写进 `template/` 下的任何文件。通用文件里只写"该填什么"，不写"用什么填" | 见下方"通用文件技术栈中性自检" |
| 库内一律 LF | Windows 检出脚本变 CRLF 会导致 `bad interpreter` | `git check-attr eol -- scripts/template-init.sh` → `eol: lf`<br>`git check-attr eol -- template/README.md` → `eol: lf` |
| 两份 `.gitattributes` 内容一致 | 根那份**递归覆盖** `template/**`（已实测），内容一致时属性无歧义 | `diff .gitattributes template/.gitattributes` |
| `scripts/*.sh` 与 `.githooks/pre-commit` 索引模式 `100755` | 否则 `./scripts/x.sh` 报 `Permission denied`，钩子被 git 静默忽略（Windows 上 `core.filemode=false`，本地测不出） | `git ls-files -s scripts/ .githooks/` |
| `template/` 下索引模式：脚本与钩子 755，其余 644 | 可执行位会跟着进新项目 | `./scripts/check-fast.sh` 的「索引模式」一项 |
| `build.yml` 只在 `template/` 下 | 留在根上会让本仓库跑一个「只打 warning」的空壳 job，门禁形同虚设 | `ls .github/workflows/` → 只有 `ci.yml` |
| 交付文件里不写占位符字面 | 生成新项目时，**`template/` 下的所有文件**都会参与占位符替换，文档里写占位符字面会被改写 | 见下方"改完模板后的自检" |

修复权限位丢失：

```bash
git update-index --chmod=+x scripts/*.sh .githooks/pre-commit \
  template/scripts/*.sh template/.githooks/pre-commit
```

**通用文件技术栈中性自检**（`template/` 下的文件用于指导任何技术栈的新项目，不得出现具体语言 / 工具名；示例一律放 `example/`）：

```bash
# 先确认待扫路径存在 —— grep 对不存在的路径会返回退出码 2，
# 但 `|| echo OK` 照样执行，路径写错时这个检查会「假绿」
for p in template/README.md template/AGENTS.md template/ROADMAP.md \
         template/.agents template/CONTRIBUTING.md template/CHANGELOG.md \
         template/.github/workflows/build.yml; do
  [ -e "$p" ] || { echo "中性自检路径不存在：$p"; exit 1; }
done

grep -rn -i -e cargo -e pyproject -e pytest -e ruff -e "npm " -e "pip " \
  template/README.md template/AGENTS.md template/ROADMAP.md template/CONTRIBUTING.md \
  template/CHANGELOG.md template/.agents template/.github/workflows/build.yml \
  || echo "OK: 通用文件保持技术栈中性"
```

> 扫描范围**只限 `template/`**。仓库根的 `AGENTS.md` §2 会列出本仓库 CI 的真实命令（`shellcheck` / `pytest` / `cargo` 等），那是正当的，不该被中性规则约束。
>
> **例外：`.agents/spec-draft.conf`**。它按设计内置多语言路径与正则候选，供换技术栈时改一行覆盖 —— 它不指定项目用哪种语言，只在没有配置前给一个可用的默认值。因此中性自检扫的是「文档与配置项的表述」，不含这份探测配置。

**改完模板后的自检**（在生成产物上检查；模板自身的 `template/` 含占位符，直接 grep 仓库会误报）：

```bash
./scripts/check-fast.sh                            # 工具层 + payload 门禁，与 CI 同一份
sh -n scripts/template-init.sh                     # 语法
T=$(mktemp -d)
./scripts/template-init.sh "$T/newproj"            # 真实生成
grep -rnE '\{\{(PROJECT_NAME|YEAR)\}\}' "$T/newproj" --exclude-dir=.git || echo "OK: 产物无残留占位符"
find "$T/newproj" -name '.gitkeep' -not -path '*/.git/*' | wc -l  # 期望 0
ls -d "$T/newproj"/src "$T/newproj"/tests "$T/newproj"/scripts     # 期望三个目录都在
git -C "$T/newproj" branch --show-current          # 期望 main（--branch master 时是 master）

# 白名单反向断言：工具层文件不得进入产物
for f in template TEMPLATE.md payload.txt example scripts/template-init.sh \
         .github/workflows/ci.yml; do
  [ ! -e "$T/newproj/$f" ] || { echo "泄露：$f"; exit 1; }
done
# 产物不预置 docs/：工程文档在 .agents/，docs 全归使用者
[ ! -e "$T/newproj/docs" ] || { echo "产物不应预置 docs/"; exit 1; }

# 正向断言：payload 必须真的复制到位
#（只有反向断言时，复制阶段整体失效会全绿通过）
for f in README.md AGENTS.md ROADMAP.md CONTRIBUTING.md CHANGELOG.md LICENSE \
         THIRD-PARTY.md \
         .gitignore .gitattributes .github/workflows/build.yml \
         .githooks/pre-commit scripts/check-all.sh scripts/check-fast.sh \
         scripts/check-ready.sh scripts/spec-draft.sh scripts/log-archive.sh \
         scripts/context-budget.sh \
         logs/README.md \
         .agents/workflow.md .agents/spec-template.md .agents/spec-draft.conf \
         .agents/specs/README.md .agents/test-cmd .agents/lint-cmd \
         .agents/architecture.md .agents/configuration.md .agents/definition-of-done.md \
         .agents/releasing.md .agents/extension-points.md .agents/skills/README.md \
         .agents/skills/project-onboarding/SKILL.md \
         .agents/adr/0002-spec-draft-script.md; do
  [ -f "$T/newproj/$f" ] || { echo "缺少：$f"; exit 1; }
done

# 产物自身的门禁必须能跑（顺带验证可执行位）
( cd "$T/newproj" && ./scripts/check-all.sh )

# 负向断言：骨架未填实前，就绪检查必须红。永远绿的检查等于没有检查
if ( cd "$T/newproj" && ./scripts/check-ready.sh >/dev/null 2>&1 ); then
  echo "新产物竟然通过了就绪检查：检查退化为永远通过"; exit 1
fi

diff .gitattributes template/.gitattributes || echo "警告：两份 .gitattributes 不一致"

# CI 会执行 ./scripts/check-all.sh：工具层门禁 + 产物结构断言 + 死链 + 共存示例 + shellcheck
# 具体在 scripts/check-fast.sh、scripts/check-product.sh、scripts/check-example.sh 里，CI 只调用不内联
```
