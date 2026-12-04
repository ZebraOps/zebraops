#!/usr/bin/env bash
# 把 ZebraDemo 的 demo/ 同步到本仓库，或只校验两边是否一致。
#
# 为什么要这个脚本：本仓库的 demo/ 是 ZebraDemo/demo 的一份**拷贝**（为了「一个仓库、
# 一条命令起全套」——外部读者不该为了跑演示去克隆两个仓）。拷贝就会漂移，所以：
#   · 所有演示栈的改动**先在 ZebraDemo 里做**，再跑本脚本同步过来；
#   · 提交前跑 `--check`，不一致就别提交。
#
# 用法
#   bash scripts/sync-demo.sh            # 同步（会覆盖 demo/，保留 .synced-from）
#   bash scripts/sync-demo.sh --check    # 只校验，不一致 exit 1
#   ZEBRA_DEMO_ROOT=/path/to/ZebraDemo bash scripts/sync-demo.sh
#
# 依赖：git（优先用 `git archive` 取已提交内容，结果可复现）；不是 git 仓时退化为直接拷贝工作区。
set -uo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DST="$ROOT/demo"
DEMO_ROOT="${ZEBRA_DEMO_ROOT:-$ROOT/../ZebraDemo}"
MODE="sync"
[ "${1:-}" = "--check" ] && MODE="check"

if [ ! -d "$DEMO_ROOT/demo" ]; then
  echo "[FAIL] 找不到演示栈源目录：$DEMO_ROOT/demo" >&2
  echo "       用 ZEBRA_DEMO_ROOT 指向 ZebraDemo 仓库，或把两个仓库放成同级目录" >&2
  exit 2
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

SHA="unknown"
# git/tar 是原生程序，路径要转成 Windows 形态（MSYS 的 /f/... 它不认）
NATIVE_ROOT="$(cd "$DEMO_ROOT" && { pwd -W 2>/dev/null || pwd; })"
if git -C "$NATIVE_ROOT" rev-parse --git-dir >/dev/null 2>&1; then
  SHA="$(git -C "$NATIVE_ROOT" rev-parse --short HEAD)"
  # 取已提交的 demo 目录，避免把别人工作区里的半成品同步过来
  git -C "$NATIVE_ROOT" archive HEAD:demo | tar -x -C "$TMP"
else
  cp -a "$DEMO_ROOT/demo/." "$TMP/"
fi

# .synced-from 是本仓库自己维护的来源标记，不参与比较
rm -f "$TMP/.synced-from"

if [ "$MODE" = "check" ]; then
  # 注意两点：① 不用 `if diff | grep` 判空——pipefail 下 diff 的非零退出会把整条管道判成假；
  # ② 带 --strip-trailing-cr：archive 出来是 LF，检出的是 CRLF，只差换行不算漂移
  DIFF_OUT="$(diff -r -q --strip-trailing-cr "$TMP" "$DST" 2>/dev/null | grep -v '\.synced-from' || true)"
  if [ -n "$DIFF_OUT" ]; then
    echo "[FAIL] demo/ 与 ZebraDemo@$SHA 不一致（$(printf '%s\n' "$DIFF_OUT" | wc -l) 处），先跑：bash scripts/sync-demo.sh"
    printf '%s\n' "$DIFF_OUT" | sed 's/^/       /'
    exit 1
  fi
  echo "[OK] demo/ 与 ZebraDemo@$SHA 一致"
  exit 0
fi

# 同步：先清掉旧内容（保留 .synced-from），再整体拷入
find "$DST" -mindepth 1 -maxdepth 1 ! -name '.synced-from' -exec rm -rf {} +
cp -a "$TMP/." "$DST/"
printf 'source: ZebraDemo\ndemo_commit: %s\nsynced_at: %s\nnote: demo/ 是拷贝，改动请先在 ZebraDemo 里做，再跑 scripts/sync-demo.sh\n' \
  "$SHA" "$(date '+%Y-%m-%d %H:%M:%S %z')" > "$DST/.synced-from"
echo "[OK] 已从 ZebraDemo@$SHA 同步到 demo/"
