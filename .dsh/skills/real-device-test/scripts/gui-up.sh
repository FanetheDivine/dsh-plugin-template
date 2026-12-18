#!/bin/bash
# 在后台启动 profile 的 GUI，并从日志提取访问 token 与实际端口。
# 用法：eval $(bash gui-up.sh <profile名> [端口])
# env：RDT_GUI_PORT 指定期望端口，默认 3210，被占用时由系统分配；RDT_GUI_WAIT 为等待 token 的秒数，默认 90。
set -u
PROFILE=${1:?用法: bash gui-up.sh <profile名> [端口]}
PORT=${2:-${RDT_GUI_PORT:-3210}}
PDIR=$(cygpath -u "${DSH_HOME:-$HOME/.dsh}")/profiles/$PROFILE
cd "$PDIR" || exit 1
# 端口已被占用时由系统分配空闲端口，占用进程保持运行
if [ "$PORT" != 0 ] && netstat -ano | grep ":$PORT " | grep -q LISTENING; then
  PORT=0
fi
rm -f gui-run.log
nohup dsh --profile "$PROFILE" --no-open --port "$PORT" >gui-run.log 2>&1 &
GUI_PID=$!
for _ in $(seq 1 "${RDT_GUI_WAIT:-90}"); do
  grep -q "token=" gui-run.log 2>/dev/null && break
  kill -0 "$GUI_PID" 2>/dev/null || break
  sleep 1
done
TOKEN=$(grep -o "token=[A-Za-z0-9_-]*" gui-run.log | head -1 | cut -d= -f2)
URL=$(grep -o "http://127.0.0.1:[0-9]*[^ ]*" gui-run.log | head -1)
if [ -z "$TOKEN" ] && [ -z "$URL" ]; then
  echo "GUI 启动失败，查看 $PDIR/gui-run.log" >&2
  exit 1
fi
# 实际端口以日志中的访问地址为准
ACTUAL_PORT=$(printf '%s' "$URL" | sed -n 's#^http://127\.0\.0\.1:\([0-9][0-9]*\).*#\1#p')
if [ -z "$ACTUAL_PORT" ]; then
  if [ "$PORT" = 0 ]; then
    echo "无法从日志确定 GUI 端口，查看 $PDIR/gui-run.log" >&2
    exit 1
  fi
  ACTUAL_PORT=$PORT
fi
# 旧版宿主不启用 token，日志中只有地址
[ -n "$URL" ] || URL="http://127.0.0.1:$ACTUAL_PORT/?token=$TOKEN"
echo "export RDT_GUI_PORT=$ACTUAL_PORT"
echo "export RDT_GUI_TOKEN=$TOKEN"
echo "export RDT_GUI_URL='$URL'"
