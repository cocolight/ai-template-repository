#!/bin/sh
# check-fast.sh — 技术栈无关的快速门禁
#
# 由 .githooks/pre-commit 与 CI 共同调用：同一份断言，不各写一遍。
# 只拒绝，不修改任何文件；全量检查，不做增量。
# 项目根按本脚本位置推导（scripts/ 的上级），因此在任何 cwd 调用都作用于同一个项目。
#
# 用法: check-fast.sh [--no-hints]
#   --no-hints  跳过提示级检查（不跳过阻断级断言）
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
cd "$ROOT"

# 提示级检查有误报可能（纯改名、只改注释）。做成阻断会训练人绕过门禁，
# 所以只提示并给开关；阻断级断言没有开关。
HINTS=1
for arg in "$@"; do
  case "$arg" in
    --no-hints) HINTS=0 ;;
    -h|--help)
      printf '用法: check-fast.sh [--no-hints]\n\n  --no-hints  跳过提示级检查（不跳过阻断级断言）\n'
      exit 0 ;;
    *) printf '错误：未知参数 %s\n' "$arg" >&2; exit 2 ;;
  esac
done

fail=0
bad() { printf '  ✗ %s\n' "$1"; fail=1; }
ok() { printf '  ✓ %s\n' "$1"; }

# 1. 常驻上下文体积：AGENTS.md 每次会话必读，体积即上下文预算
if [ -f AGENTS.md ]; then
  n=$(wc -l < AGENTS.md | tr -d ' ')
  if [ "$n" -le 200 ]; then
    ok "AGENTS.md $n 行（上限 200）"
  else
    bad "AGENTS.md $n 行，超过 200：拆分到 .agents/，本文件只留入口与红线"
  fi
fi

# 2. CHANGELOG 条目体积：条目即发布说明
if [ -f CHANGELOG.md ]; then
  long=$(grep '^[[:space:]]*- ' CHANGELOG.md 2>/dev/null | while IFS= read -r line; do
           n=$(printf '%s' "$line" | LC_ALL=C.UTF-8 wc -m | tr -d ' ')
           [ "$n" -le 150 ] || printf '%s 字符：%s\n' "$n" "$line"
         done) || true
  if [ -z "$long" ]; then
    ok "CHANGELOG 条目均 ≤150 字符"
  else
    bad "CHANGELOG 条目超 150 字符：
$long"
  fi
fi

# 3. .agents/ 下每篇文档都必须在 AGENTS.md §1 路由表出现，否则等于死文档。
#    adr/ skills/ specs/ 是集合目录，各有自己的契约与断言，按目录整体豁免。
if [ -d .agents ] && [ -f AGENTS.md ]; then
  missing=$(find .agents -name '*.md' | sed 's|^\.agents/||' | sort | while IFS= read -r f; do
              case "$f" in
                adr/*|skills/*|specs/*) continue ;;
              esac
              grep -qF ".agents/$f" AGENTS.md || printf '.agents/%s\n' "$f"
            done)
  if [ -z "$missing" ]; then
    ok ".agents/ 下文档均在 AGENTS.md §1 路由表内"
  else
    bad "这些文件未进 AGENTS.md §1 路由表：
$missing"
  fi
fi

# 4. skill frontmatter：没有 name / description 的 skill 无法被 AI 匹配到
if [ -d .agents/skills ]; then
  errs=""
  total=0
  for f in .agents/skills/*/SKILL.md; do
    [ -f "$f" ] || continue
    total=$((total + 1))
    if ! head -n 20 "$f" | grep -q '^name:'; then errs="$errs
$f 缺 frontmatter 字段 name"; fi
    if ! head -n 20 "$f" | grep -q '^description:'; then errs="$errs
$f 缺 frontmatter 字段 description"; fi
  done
  if [ -z "$errs" ]; then
    ok "skill frontmatter（$total 个，字段齐全）"
  else
    bad "skill frontmatter 不合契约：$errs"
  fi
fi

# 5. 命令引用：AGENTS.md §2 表里的脚本路径必须存在。
#    写了命令却指向不存在的脚本，AI 只会照抄失败，或者谎称「已跑过」。
#    只认反引号里以 ./ 或 scripts/ 开头的 token（`npm run x`、`make x` 由工具解析路径，不在此列）；
#    解释器前缀（node / python / sh 等）之后的路径同样校验。含通配符的 token 是示例，跳过。
if [ -f AGENTS.md ]; then
  # 反引号写成八进制转义：单引号里直接写会被 shellcheck 判为命令替换（SC2016）
  BT=$(printf '\140')
  cmd_missing=$(awk '/^## 2[. ]/ { inn = 1; next } /^## / { inn = 0 } inn' AGENTS.md \
    | grep -o "[$BT][^$BT]*[$BT]" | tr -d "$BT" \
    | while IFS= read -r token; do
        # 按空格切开，取命令与它的第一个参数（shellcheck 会报有意为之的分词）
        # shellcheck disable=SC2086
        set -- $token
        p=${1:-}
        case "$p" in
          node|python|python3|bash|sh|deno|bun|pwsh) p=${2:-} ;;
        esac
        case "$p" in
          *'*'*|*'{'*|*'<'*|*'$'*|*'~'*|'') continue ;;
        esac
        case "$p" in
          ./*|scripts/*) [ -e "$p" ] || printf '%s\n' "$p" ;;
        esac
      done) || true
  if [ -z "$cmd_missing" ]; then
    ok "AGENTS.md §2 命令引用的脚本都存在"
  else
    bad "AGENTS.md §2 引用了不存在的脚本：
$cmd_missing"
  fi
fi

# 6. 规格完整性：每份规格必须含四个关键小节，模块状态只能是 draft / baseline。
#    缺「非目标」是最常见的问题：只写正向功能、不排除边界，AI 就会自行脑补。
if [ -d .agents/specs ]; then
  spec_err=""
  spec_n=0
  for f in .agents/specs/*.md; do
    [ -f "$f" ] || continue
    case "$f" in
      */specs/README.md|*/specs/template.md) continue ;;
    esac
    spec_n=$((spec_n + 1))
    for sec in 目标 非目标 验收用例 变更记录; do
      grep -q "^## $sec" "$f" || spec_err="$spec_err
$f 缺小节：## $sec"
    done
    st=$(grep -m1 '^- 模块状态：' "$f" | sed 's/^- 模块状态： *//' | tr -d ' ') || st=""
    case "$st" in
      draft|baseline) ;;
      *) spec_err="$spec_err
$f 模块状态非法：'$st'（只能是 draft 或 baseline）" ;;
    esac
  done
  if [ -z "$spec_err" ]; then
    ok "specs/ 规格完整性（$spec_n 份）"
  else
    bad "规格不合契约：$spec_err"
  fi

  # 7. baseline 规格的验收用例必须写明对应测试：规格里有、测试里没有，等于契约无法验证。
  #    draft 阶段允许留空。
  test_err=""
  for f in .agents/specs/*.md; do
    [ -f "$f" ] || continue
    case "$f" in
      */specs/README.md|*/specs/template.md) continue ;;
    esac
    st=$(grep -m1 '^- 模块状态：' "$f" | sed 's/^- 模块状态： *//' | tr -d ' ') || st=""
    [ "$st" = "baseline" ] || continue
    empt=$(awk '
      /^## 验收用例/ { insec = 1; next }
      /^## / { insec = 0 }
      insec && /^\| *AC-/ {
        line = $0
        sub(/\| *$/, "", line)
        n = split(line, a, "|")
        v = a[n]
        gsub(/^ +| +$/, "", v)
        if (v == "") print $0
      }' "$f")
    [ -z "$empt" ] || test_err="$test_err
$f 有验收用例未填「对应测试」：
$empt"
  done
  if [ -z "$test_err" ]; then
    ok "baseline 规格的验收用例均有对应测试"
  else
    bad "baseline 规格不完整：$test_err"
  fi
fi

# 8. 探索日志：三个小节缺一不可。没有结论的日志等于没记。
if [ -d logs ]; then
  log_err=""
  log_n=0
  for f in logs/*.md; do
    [ -f "$f" ] || continue
    case "$f" in
      logs/README.md) continue ;;
    esac
    log_n=$((log_n + 1))
    for sec in 目标 改动 结论; do
      grep -q "^## $sec" "$f" || log_err="$log_err
$f 缺小节：## $sec"
    done
  done
  if [ -z "$log_err" ]; then
    ok "探索日志格式（$log_n 份）"
  else
    bad "探索日志不合格式：$log_err"
  fi
fi

# 9. 探测配置：spec-draft.sh 依赖它找代码位置、抽符号、认测试。
#    缺键会让草稿静默变成空壳，所以按阻断处理。
CONF=.agents/spec-draft.conf
if [ -f "$CONF" ]; then
  conf_bad=""
  for k in path_candidates symbol_re test_re; do
    v=$(sed -n "s/^$k=//p" "$CONF" | head -1 | tr -d '\r')
    [ -n "$v" ] || conf_bad="$conf_bad
$CONF 缺键或值为空：$k"
  done
  if [ -z "$conf_bad" ]; then
    ok "spec-draft.conf 键齐全"
  else
    bad "探测配置不完整：$conf_bad"
  fi
fi

# 10. 提示级检查：不阻断提交，只提醒。
#     判的是「动作有没有发生」，不是「做得对不对」—— 后者只能靠人，见 .agents/workflow.md。
if [ "$HINTS" -eq 1 ]; then
  hint_n=0
  hint() { printf '  ⚠ %s\n' "$1"; hint_n=$((hint_n + 1)); }

  # 10a. baseline 规格残留「待人工确认」：填了但没填实，最典型的假完成
  # 10c. 已 baseline 但日志未归档：logs/ 是全仓库唯一会无限增长的目录
  for f in .agents/specs/*.md; do
    [ -f "$f" ] || continue
    case "$f" in
      */specs/README.md|*/specs/template.md) continue ;;
    esac
    st=$(grep -m1 '^- 模块状态：' "$f" | sed 's/^- 模块状态： *//' | tr -d ' ') || st=""
    [ "$st" = "baseline" ] || continue
    mod=$(basename "$f" .md)

    first=$(grep -n '（待人工确认' "$f" 2>/dev/null | head -1 || true)
    [ -z "$first" ] || hint "$f 标为 baseline，但仍残留「（待人工确认）」：$first"

    pending=0
    for l in logs/*-"$mod"-*.md; do
      [ -f "$l" ] || continue
      pending=$((pending + 1))
    done
    [ "$pending" -eq 0 ] || hint "$mod 已 baseline，但 logs/ 下仍有 $pending 条未归档日志：./scripts/log-archive.sh $mod"
  done

  # 10b. 改了模块实现却没同期改规格。只对已建档模块检查：vibe 模块本来就没有规格。
  if [ -d .git ] && command -v git >/dev/null 2>&1 && git rev-parse --git-dir >/dev/null 2>&1; then
    changed=$( { git diff --name-only HEAD 2>/dev/null || true
                 git diff --cached --name-only 2>/dev/null || true
               } | sort -u )
    # shellcheck disable=SC2086
    for p in $changed; do
      case "$p" in
        src/*) ;;
        *) continue ;;
      esac
      rest=${p#src/}
      mod=${rest%%/*}
      case "$mod" in *.*) mod=${mod%%.*} ;; esac
      [ -n "$mod" ] || continue
      [ -f ".agents/specs/$mod.md" ] || continue
      case "$changed" in
        *".agents/specs/$mod.md"*) continue ;;
      esac
      hint "$p 已改动，但 .agents/specs/$mod.md 未同期改动"
    done
  fi

  # 10d. 单篇文档超预算：文档变胖会稀释注意力，规格尤其
  for f in .agents/*.md .agents/specs/*.md; do
    [ -f "$f" ] || continue
    n=$(wc -l < "$f" | tr -d ' ')
    case "$f" in
      */specs/*) lim=120 ;;
      *) lim=250 ;;
    esac
    [ "$n" -le "$lim" ] || hint "$f 有 $n 行（上限 $lim）：过程留给 logs/，决策留给 ADR，这里只留结论"
  done

  # 10e. src 下模块未登记参考实现：相似组件各写一套的起点
  if [ -f .agents/architecture.md ]; then
    for p in src/*; do
      [ -e "$p" ] || continue
      b=$(basename "$p")
      case "$b" in ""|.gitkeep) continue ;; esac
      b=${b%%.*}
      [ -n "$b" ] || continue
      grep -q "src/$b/" .agents/architecture.md && continue
      hint "$p 未在 .agents/architecture.md「参考实现索引」登记：同能力域照着已有实现写，没有同类再补一行"
    done
  fi

  if [ "$hint_n" -gt 0 ]; then
    printf '  （%s 条提示，不阻断。确属无关改动可加 --no-hints，或在提交说明里写明理由）\n' "$hint_n"
  fi
fi

if [ "$fail" -ne 0 ]; then
  printf '\n门禁未通过：修正后再提交。不要用 --no-verify 绕过。\n' >&2
  exit 1
fi
printf '\ncheck-fast 全部通过。\n'
