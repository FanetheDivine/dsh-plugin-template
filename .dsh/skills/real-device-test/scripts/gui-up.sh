#!/bin/bash
# 在后台启动隔离 profile 的 GUI，记录独立真实 PID，并从日志提取访问 token 与实际端口。
# 用法：eval "$(bash gui-up.sh <profile名> [端口])"
# 前置：已通过 setup-env.sh 导出隔离 DSH_HOME 与 RDT_DSH_PKG。
set -euo pipefail

PROFILE=${1:?用法: bash gui-up.sh <profile名> [端口]}
PORT=${2:-${RDT_GUI_PORT:-0}}
SCRIPTS_DIR=$(cd "$(dirname "$0")" && pwd)

if [ -z "${DSH_HOME:-}" ] || [ -z "${RDT_DSH_PKG:-}" ]; then
  echo "错误：DSH_HOME 与 RDT_DSH_PKG 必须已设置，请先通过 setup-env.sh 初始化隔离环境" >&2
  exit 1
fi

# 拒绝触碰用户默认 ~/.dsh，并解析隔离 dsh 可执行文件（禁止回退到全局 dsh）
ISOLATED_DSH_BIN=$(node -e '
const fs = require("node:fs");
const path = require("node:path");
const os = require("node:os");
const norm = (p) => {
  const r = path.resolve(p).replace(/\\+/g, "/").replace(/\/+$/, "");
  return process.platform === "win32" ? r.toLowerCase() : r;
};
const overlaps = (a, b) => a === b || a.startsWith(b + "/") || b.startsWith(a + "/");
const userDsh = norm(path.join(os.homedir(), ".dsh"));
const isoHome = norm(process.argv[1]);
const dshPkg = path.resolve(process.argv[2]);
if (overlaps(isoHome, userDsh)) {
  console.error(`错误：gui-up.sh 拒绝在用户目录 (${userDsh}) 中启动`);
  process.exit(1);
}
if (!fs.existsSync(dshPkg)) {
  console.error(`错误：隔离宿主包不存在 (${dshPkg})`);
  process.exit(1);
}
const hostRoot = path.resolve(path.dirname(dshPkg), "..", "..", "..");
const binName = process.platform === "win32" ? "dsh.cmd" : "dsh";
const binPath = path.join(hostRoot, "node_modules", ".bin", binName);
if (!fs.existsSync(binPath)) {
  console.error(`错误：隔离宿主可执行文件不存在 (${binPath})`);
  process.exit(1);
}
process.stdout.write(binPath.replace(/\\/g, "/"));
' "$DSH_HOME" "$RDT_DSH_PKG")

if command -v cygpath >/dev/null 2>&1; then
  PDIR=$(cygpath -u "$DSH_HOME")/profiles/$PROFILE
  ISOLATED_DSH_U=$(cygpath -u "$ISOLATED_DSH_BIN")
else
  PDIR="$DSH_HOME/profiles/$PROFILE"
  ISOLATED_DSH_U="$ISOLATED_DSH_BIN"
fi
cd "$PDIR" || exit 1

if [ -f gui.pid ]; then
  bash "$SCRIPTS_DIR/gui-down.sh" "$PROFILE" >&2 || true
fi

# 跨平台检测指定端口是否被占用
if [ "$PORT" != "0" ]; then
  PORT_IN_USE=$(node -e '
const net = require("node:net");
const port = Number(process.argv[1]);
const srv = net.createServer();
srv.once("error", () => { process.stdout.write("1"); process.exit(0); });
srv.once("listening", () => srv.close(() => { process.stdout.write("0"); process.exit(0); }));
srv.listen(port, "127.0.0.1");
' "$PORT")
  if [ "$PORT_IN_USE" = "1" ]; then
    PORT=0
  fi
fi

rm -f gui-run.log gui.pid
nohup "$ISOLATED_DSH_U" --profile "$PROFILE" --no-open --port "$PORT" >gui-run.log 2>&1 &
BASH_BG_PID=$!

if [ -r "/proc/$BASH_BG_PID/winpid" ]; then
  GUI_PID=$(tr -d '\r\n ' <"/proc/$BASH_BG_PID/winpid")
else
  GUI_PID=$BASH_BG_PID
fi
printf '%s\n' "$GUI_PID" >gui.pid

cleanup_on_fail() {
  bash "$SCRIPTS_DIR/gui-down.sh" "$PROFILE" >&2 || true
}

for _ in $(seq 1 "${RDT_GUI_WAIT:-90}"); do
  if grep -qE "http://127\.0\.0\.1:[0-9]+" gui-run.log 2>/dev/null; then
    break
  fi
  kill -0 "$BASH_BG_PID" 2>/dev/null || break
  sleep 1
done

PARSED=$(node -e '
const fs = require("node:fs");
const raw = fs.existsSync(process.argv[1]) ? fs.readFileSync(process.argv[1], "utf8") : "";
const clean = raw.replace(/\x1B\[[0-9;]*[A-Za-z]/g, "").replace(/\r/g, "");
const urlMatch = /http:\/\/127\.0\.0\.1:(\d+)[^\s"'"'"'<>]*/.exec(clean);
const tokenMatch = /token=([A-Za-z0-9_-]+)/.exec(urlMatch ? urlMatch[0] : clean);
process.stdout.write(JSON.stringify({
  url: urlMatch ? urlMatch[0] : "",
  port: urlMatch ? urlMatch[1] : "",
  token: tokenMatch ? tokenMatch[1] : "",
}));
' "$PDIR/gui-run.log")

URL=$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).url)' "$PARSED")
ACTUAL_PORT=$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).port)' "$PARSED")
TOKEN=$(node -e 'process.stdout.write(JSON.parse(process.argv[1]).token)' "$PARSED")

if [ -z "$TOKEN" ] && [ -z "$URL" ]; then
  echo "GUI 启动失败，查看 $PDIR/gui-run.log" >&2
  cleanup_on_fail
  exit 1
fi

if [ -z "$ACTUAL_PORT" ]; then
  if [ "$PORT" = "0" ]; then
    echo "无法从日志确定 GUI 端口，查看 $PDIR/gui-run.log" >&2
    cleanup_on_fail
    exit 1
  fi
  ACTUAL_PORT=$PORT
fi
[ -n "$URL" ] || URL="http://127.0.0.1:$ACTUAL_PORT/?token=$TOKEN"

echo "export RDT_GUI_PID=$GUI_PID"
echo "export RDT_GUI_PORT=$ACTUAL_PORT"
echo "export RDT_GUI_TOKEN=$TOKEN"
echo "export RDT_GUI_URL='$URL'"
