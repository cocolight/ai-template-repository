#!/bin/sh
# log-archive.sh — 把某个已 baseline 模块的 vibe 日志合并归档
#
# 为什么做：logs/ 是全仓库唯一会无限增长的目录。模块一旦 baseline，
# 逐轮日志的使命就结束了 —— 规格与 ADR 已经接管「为什么这么定」，
# 剩下的中间改动对后来者是噪音。合并成一份「日期 · 目标 · 结论」即可。
#
# 只在 baseline 状态执行：draft 阶段的日志还在被用来提炼规格，不能动。
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd -P)
cd "$ROOT"

usage() {
  cat <<'EOF'
用法: log-archive.sh <module>

把 logs/*-<module>-*.md 合并为 logs/archive/<module>.md 并删除原始分文件。
只对 .agents/specs/<module>.md 状态为 baseline 的模块执行。

原始全文不会消失：它在上一次提交的 git 历史里，归档文件头写明合并时的提交。
EOF
}

MODULE=""
for arg in "$@"; do
  case "$arg" in
    -h|--help) usage; exit 0 ;;
    -*) printf '错误：未知参数 %s\n' "$arg" >&2; exit 2 ;;
    *)
      [ -z "$MODULE" ] || { printf '错误：只接受一个模块名\n' >&2; exit 2; }
      MODULE=$arg ;;
  esac
done

[ -n "$MODULE" ] || { usage >&2; exit 2; }
case "$MODULE" in
  *[!a-z0-9-]*) printf '错误：模块名只能用小写字母、数字、连字符：%s\n' "$MODULE" >&2; exit 2 ;;
esac

SPEC=".agents/specs/$MODULE.md"
if [ ! -f "$SPEC" ]; then
  printf '错误：没有 %s。模块还没建档，日志仍是活跃素材，不能归档。\n' "$SPEC" >&2
  exit 3
fi

st=$(grep -m1 '^- 模块状态：' "$SPEC" | sed 's/^- 模块状态： *//' | tr -d ' ') || st=""
if [ "$st" != "baseline" ]; then
  printf "错误：%s 当前状态是 '%s'，只有 baseline 模块才归档日志。\n" "$SPEC" "$st" >&2
  printf '      draft 阶段的日志仍在用于提炼规格，先升 baseline 再归档。\n' >&2
  exit 3
fi

files=""
n=0
for f in logs/*-"$MODULE"-*.md; do
  [ -f "$f" ] || continue
  files="$files
$f"
  n=$((n + 1))
done

if [ "$n" -eq 0 ]; then
  printf '没有需要归档的 %s 日志（logs/*-%s-*.md）。\n' "$MODULE" "$MODULE"
  exit 0
fi

mkdir -p logs/archive
OUT="logs/archive/$MODULE.md"
if [ -e "$OUT" ]; then
  printf '错误：%s 已存在。归档只做一次，避免覆盖已有的合并记录。\n' "$OUT" >&2
  exit 4
fi

SHA=$(git rev-parse --short HEAD 2>/dev/null || printf 'unknown')
TODAY=$(date +%Y-%m-%d)

{
  printf '%s\n' "# 归档：$MODULE 的 vibe 日志"
  printf '\n'
  printf '%s\n' "- 合并日期：$TODAY"
  printf '%s\n' "- 合并时提交：$SHA"
  printf '%s\n' "- 来源：$n 条逐轮日志（已合并，原始分文件已删除，全文见 git 历史中 $SHA 之前的提交）"
  printf '\n'
  printf '%s\n' "每轮只保留目标与结论。中间改动与取巧手段的结论已进入 \`.agents/specs/$MODULE.md\` 的「非目标」。"
  printf '\n'
  printf '%s\n' '---'
  printf '\n'
  # shellcheck disable=SC2086
  for f in $files; do
    d=$(basename "$f" | cut -c1-10)
    g=$(awk '/^## 目标/ { insec = 1; next } /^## / { insec = 0 } insec && NF { print; exit }' "$f")
    c=$(awk '/^## 结论/ { insec = 1; next } /^## / { insec = 0 } insec && NF { print; exit }' "$f")
    printf '%s\n' "### $d"
    printf '\n'
    printf '%s\n' "- 目标：${g:-（未记录）}"
    printf '%s\n' "- 结论：${c:-（未记录）}"
    printf '\n'
  done
} > "$OUT"

# shellcheck disable=SC2086
for f in $files; do rm -f "$f"; done

printf '✓ 已合并 %s 条日志到 %s，原始分文件已删除（全文见 git 历史 %s）\n' "$n" "$OUT" "$SHA"
printf '  若尚未提交，请先 git add 再提交，否则原始内容不可恢复。\n'
