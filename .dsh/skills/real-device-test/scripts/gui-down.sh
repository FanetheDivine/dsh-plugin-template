#!/usr/bin/env bash
# 按隔离 profile 记录的 gui.pid 精确停止本次实机测试启动的 GUI 进程，不影响本机其他进程。
# 用法：.dsh/skills/real-device-test/scripts/gui-down.sh [--clean] [profile名]
# 选项：--clean 停止进程后校验隔离不变量并删除 RDT_RUN_ROOT；缺省 profile 取 RDT_PROFILE。
set -euo pipefail

CLEAN=0
POSITIONAL=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --clean)
      CLEAN=1
      ;;
    -h | --help)
      sed -n '2,4p' "$0"
      exit 0
      ;;
    --)
      shift
      POSITIONAL+=("$@")
      break
      ;;
    -*)
      echo "错误：未知参数 $1（使用 --help 查看用法）" >&2
      exit 1
      ;;
    *)
      POSITIONAL+=("$1")
      ;;
  esac
  shift
done

PROFILE="${POSITIONAL[0]:-${RDT_PROFILE:-}}"
[[ -n "$PROFILE" ]] || { echo "用法: $0 [--clean] [profile名]" >&2; exit 1; }
if [ -z "${DSH_HOME:-}" ]; then
  echo "错误：DSH_HOME 未设置，拒绝停止未知进程" >&2
  exit 1
fi

# 拒绝触碰用户默认 ~/.dsh
node -e '
const path = require("node:path");
const os = require("node:os");
const norm = (p) => {
  const r = path.resolve(p).replace(/\\+/g, "/").replace(/\/+$/, "");
  return process.platform === "win32" ? r.toLowerCase() : r;
};
const userDsh = norm(path.join(os.homedir(), ".dsh"));
const isoHome = norm(process.argv[1]);
if (isoHome === userDsh || isoHome.startsWith(userDsh + "/") || userDsh.startsWith(isoHome + "/")) {
  console.error(`错误：gui-down.sh 拒绝在用户目录 (${userDsh}) 中操作`);
  process.exit(1);
}
' "$DSH_HOME"

if command -v cygpath >/dev/null 2>&1; then
  PDIR=$(cygpath -u "$DSH_HOME")/profiles/$PROFILE
else
  PDIR="$DSH_HOME/profiles/$PROFILE"
fi

PID_FILE="$PDIR/gui.pid"
if [ ! -f "$PID_FILE" ]; then
  echo "未找到 $PID_FILE，无需停止"
else
  PID=$(tr -d '\r\n ' <"$PID_FILE")
  if ! printf '%s' "$PID" | grep -qE '^[1-9][0-9]*$'; then
    echo "错误：$PID_FILE 内容不是合法 PID：$PID" >&2
    exit 1
  fi

  is_alive() {
    node -e '
const pid = Number(process.argv[1]);
try {
  process.kill(pid, 0);
  process.exit(0);
} catch {
  process.exit(1);
}
' "$1"
  }

  if is_alive "$PID"; then
    if command -v taskkill >/dev/null 2>&1; then
      MSYS_NO_PATHCONV=1 taskkill /F /T /PID "$PID" >/dev/null 2>&1 || true
    else
      kill "$PID" 2>/dev/null || true
    fi
    for _ in 1 2 3 4 5; do
      is_alive "$PID" || break
      sleep 1
    done
    if is_alive "$PID"; then
      if command -v taskkill >/dev/null 2>&1; then
        MSYS_NO_PATHCONV=1 taskkill /F /T /PID "$PID" >/dev/null 2>&1 || true
      else
        kill -9 "$PID" 2>/dev/null || true
      fi
      sleep 1
    fi
    if is_alive "$PID"; then
      echo "错误：未能停止隔离测试 GUI 进程 $PID" >&2
      exit 1
    fi
  fi

  rm -f "$PID_FILE"
  echo "已停止隔离测试 GUI 进程 $PID"
fi

if [ "$CLEAN" = "1" ]; then
  if [ -z "${RDT_RUN_ROOT:-}" ]; then
    echo "错误：--clean 需要设置 RDT_RUN_ROOT" >&2
    exit 1
  fi
  GIT_TOP=$(git rev-parse --show-toplevel 2>/dev/null || true)
  GIT_COMMON=$(git rev-parse --git-common-dir 2>/dev/null || true)
  node -e '
const fs = require("node:fs");
const path = require("node:path");
const os = require("node:os");
const norm = (p) => {
  const r = path.resolve(p).replace(/\\+/g, "/").replace(/\/+$/, "");
  return process.platform === "win32" ? r.toLowerCase() : r;
};
const overlaps = (a, b) => a === b || a.startsWith(b + "/") || b.startsWith(a + "/");
const [runRootRaw, dshHomeRaw, rdtRepoRaw, cwdRaw, gitTopRaw, gitCommonRaw] = process.argv.slice(1);
const runRootResolved = path.resolve(runRootRaw);
if (path.parse(runRootResolved).root === runRootResolved) {
  console.error(`错误：gui-down.sh --clean 拒绝删除根目录 (${runRootResolved})`);
  process.exit(1);
}
const runRoot = norm(runRootResolved);
const isoHome = norm(dshHomeRaw);
const homeDir = norm(os.homedir());
const userDsh = norm(path.join(os.homedir(), ".dsh"));
if (runRoot === homeDir) {
  console.error(`错误：gui-down.sh --clean 拒绝删除用户主目录 (${homeDir})`);
  process.exit(1);
}
if (overlaps(runRoot, userDsh)) {
  console.error(`错误：gui-down.sh --clean 拒绝删除用户 DSH 目录 (${userDsh})`);
  process.exit(1);
}
if (isoHome !== runRoot && !isoHome.startsWith(runRoot + "/")) {
  console.error(`错误：RDT_RUN_ROOT (${runRoot}) 不包含 DSH_HOME (${isoHome})，拒绝删除`);
  process.exit(1);
}
const protectedPaths = [];
if (rdtRepoRaw) protectedPaths.push(norm(rdtRepoRaw));
if (cwdRaw) protectedPaths.push(norm(cwdRaw));
if (gitTopRaw) protectedPaths.push(norm(gitTopRaw));
if (gitCommonRaw) protectedPaths.push(norm(path.dirname(path.resolve(gitCommonRaw))));
for (const p of protectedPaths) {
  if (overlaps(runRoot, p)) {
    console.error(`错误：gui-down.sh --clean 拒绝删除与仓库或当前目录重叠的路径 (${runRoot} vs ${p})`);
    process.exit(1);
  }
}
fs.rmSync(runRootResolved, { recursive: true, force: true, maxRetries: 5, retryDelay: 500 });
' "$RDT_RUN_ROOT" "$DSH_HOME" "${RDT_REPO:-}" "$PWD" "$GIT_TOP" "$GIT_COMMON"
  echo "已清理隔离运行目录 $RDT_RUN_ROOT"
fi
