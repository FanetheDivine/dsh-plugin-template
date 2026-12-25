#!/usr/bin/env bash
# 在后台启动隔离 profile 的 GUI，记录真实 OS PID，并从日志提取访问 token 与实际端口。
# 用法：eval "$(.dsh/skills/real-device-test/scripts/gui-up.sh [profile名] [端口])"
# 前置：已通过 setup-env.sh 导出隔离 DSH_HOME 与 RDT_DSH_PKG；缺省 profile 取 RDT_PROFILE。
set -euo pipefail

POSITIONAL=()
while [[ $# -gt 0 ]]; do
  case "$1" in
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
[[ -n "$PROFILE" ]] || { echo "用法: $0 [profile名] [端口]" >&2; exit 1; }
PORT="${POSITIONAL[1]:-${RDT_GUI_PORT:-0}}"
SCRIPTS_DIR=$(cd "$(dirname "$0")" && pwd)

if [ -z "${DSH_HOME:-}" ] || [ -z "${RDT_DSH_PKG:-}" ]; then
  echo "错误：DSH_HOME 与 RDT_DSH_PKG 必须已设置，请先通过 setup-env.sh 初始化隔离环境" >&2
  exit 1
fi

# 拒绝触碰用户默认 ~/.dsh，并解析隔离 @deepseek-ai/dsh 的 JS CLI 入口（禁止回退全局 dsh）
ISOLATED_DSH_ENTRY=$(node -e '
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
const manifest = JSON.parse(fs.readFileSync(dshPkg, "utf8"));
const binField = typeof manifest.bin === "string" ? manifest.bin : manifest.bin?.dsh;
if (!binField) {
  console.error(`错误：隔离宿主 package.json 缺少 dsh bin 声明 (${dshPkg})`);
  process.exit(1);
}
const entryPath = path.resolve(path.dirname(dshPkg), binField);
if (!fs.existsSync(entryPath)) {
  console.error(`错误：隔离宿主 CLI 入口不存在 (${entryPath})`);
  process.exit(1);
}
process.stdout.write(entryPath);
' "$DSH_HOME" "$RDT_DSH_PKG")

if command -v cygpath >/dev/null 2>&1; then
  PDIR=$(cygpath -u "$DSH_HOME")/profiles/$PROFILE
  PDIR_HOST=$(cygpath -m "$PDIR")
else
  PDIR="$DSH_HOME/profiles/$PROFILE"
  PDIR_HOST="$PDIR"
fi
cd "$PDIR" || exit 1

if [ -f gui.pid ]; then
  "$SCRIPTS_DIR/gui-down.sh" "$PROFILE" >&2 || true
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
# 直接通过 Node detached 启动隔离 dsh 入口，获取跨平台精确 OS PID，避免 nohup/cmd/MSYS PID 偏差
GUI_PID=$(node -e '
const fs = require("node:fs");
const { spawn } = require("node:child_process");
const [entry, pdir, logFile, profile, port] = process.argv.slice(1);
const fd = fs.openSync(logFile, "w");
const child = spawn(process.execPath, [entry, "--profile", profile, "--no-open", "--port", port], {
  cwd: pdir,
  env: process.env,
  detached: true,
  stdio: ["ignore", fd, fd],
});
child.unref();
fs.closeSync(fd);
process.stdout.write(String(child.pid));
' "$ISOLATED_DSH_ENTRY" "$PDIR_HOST" "$PDIR_HOST/gui-run.log" "$PROFILE" "$PORT")

printf '%s\n' "$GUI_PID" >gui.pid

cleanup_on_fail() {
  "$SCRIPTS_DIR/gui-down.sh" "$PROFILE" >&2 || true
}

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

for _ in $(seq 1 "${RDT_GUI_WAIT:-90}"); do
  if grep -qE "http://127\.0\.0\.1:[0-9]+" gui-run.log 2>/dev/null; then
    break
  fi
  is_alive "$GUI_PID" || break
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
