#!/usr/bin/env bash
# 搭建完全隔离的实机测试环境：
# 1. 从仓库 package.json 解析锁定的 @deepseek-ai/dsh-* 版本，在隔离临时缓存目录安装同版本 @deepseek-ai/dsh。
# 2. 在临时目录创建独立 DSH_HOME、独立 profile 与独立 test-workspace，严禁触碰 ~/.dsh 或将仓库作为工作区。
# 用法：
#   .dsh/skills/real-device-test/scripts/setup-env.sh [--export] [--profile <名称>] [插件仓库路径] [profile名]
#   eval "$(.dsh/skills/real-device-test/scripts/setup-env.sh --export)"
set -euo pipefail

EXPORT_MODE=0
PROFILE_OPT=""
POSITIONAL=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --export)
      EXPORT_MODE=1
      ;;
    --profile)
      [[ $# -ge 2 ]] || { echo "错误：--profile 需要参数" >&2; exit 1; }
      PROFILE_OPT="$2"
      shift
      ;;
    -h | --help)
      sed -n '2,7p' "$0"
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

if [[ ${#POSITIONAL[@]} -gt 2 ]]; then
  echo "错误：参数过多（用法：$0 [--export] [--profile <名称>] [插件仓库路径] [profile名]）" >&2
  exit 1
fi

log() {
  if [ "$EXPORT_MODE" = "1" ]; then
    printf '%s\n' "$*" >&2
  else
    printf '%s\n' "$*"
  fi
}

to_host_path() {
  if command -v cygpath >/dev/null 2>&1; then
    cygpath -m "$1"
  else
    node -e "process.stdout.write(require('node:path').resolve(process.argv[1]))" "$1"
  fi
}

to_posix_path() {
  if command -v cygpath >/dev/null 2>&1; then
    cygpath -u "$1"
  else
    node -e "process.stdout.write(require('node:path').resolve(process.argv[1]))" "$1"
  fi
}

REPO_IN="${POSITIONAL[0]:-$PWD}"
REPO=$(to_host_path "$REPO_IN")
REPO_U=$(to_posix_path "$REPO_IN")
if [ ! -f "$REPO_U/package.json" ]; then
  echo "错误：未找到 $REPO/package.json，请在插件仓库根目录运行或显式传入仓库路径" >&2
  exit 1
fi
PLUGIN=$(node -p "require(process.argv[1]).name" "$REPO/package.json")
PROFILE="${PROFILE_OPT:-${POSITIONAL[1]:-rdt-$(date +%Y%m%d-%H%M%S)}}"
SCRIPTS_DIR=$(cd "$(dirname "$0")" && pwd)

# 若位于 worktree 内，同步解析主仓库根目录一并纳入防重叠校验
GIT_COMMON=$(git -C "$REPO_U" rev-parse --git-common-dir 2>/dev/null || true)
PRIMARY_REPO=""
if [ -n "$GIT_COMMON" ]; then
  PRIMARY_REPO=$(node -e '
const path = require("node:path");
const common = path.resolve(process.argv[1], process.argv[2]);
process.stdout.write(path.dirname(common));
' "$REPO" "$GIT_COMMON")
fi

TMP_HOST=$(node -e "process.stdout.write(require('node:os').tmpdir())")
TMP_U=$(to_posix_path "$TMP_HOST")
HOST_CACHE_U=${RDT_HOST_CACHE:+$(to_posix_path "$RDT_HOST_CACHE")}
HOST_CACHE_U=${HOST_CACHE_U:-"$TMP_U/dsh-rdt-host"}
RUN_ROOT_U=${RDT_RUN_ROOT:+$(to_posix_path "$RDT_RUN_ROOT")}
RUN_ROOT_U=${RUN_ROOT_U:-"$TMP_U/dsh-rdt-runs/$PROFILE"}

DSH_HOME_U="$RUN_ROOT_U/dsh-home"
DSH_HOME_HOST=$(to_host_path "$DSH_HOME_U")
PDIR_U="$DSH_HOME_U/profiles/$PROFILE"
PDIR=$(to_host_path "$PDIR_U")
WORKSPACE_U="$RUN_ROOT_U/test-workspace"
WORKSPACE_HOST=$(to_host_path "$WORKSPACE_U")
HOST_CACHE_HOST=$(to_host_path "$HOST_CACHE_U")

# 校验四重隔离不变量
node -e '
const path = require("node:path");
const os = require("node:os");
const norm = (p) => {
  const r = path.resolve(p).replace(/\\+/g, "/").replace(/\/+$/, "");
  return process.platform === "win32" ? r.toLowerCase() : r;
};
const overlaps = (a, b) => a === b || a.startsWith(b + "/") || b.startsWith(a + "/");
const userDsh = norm(path.join(os.homedir(), ".dsh"));
const isoHome = norm(process.argv[1]);
const repo = norm(process.argv[2]);
const ws = norm(process.argv[3]);
const hostCache = norm(process.argv[4]);
const primaryRepo = process.argv[5] ? norm(process.argv[5]) : "";
const repoRoots = primaryRepo && primaryRepo !== repo ? [repo, primaryRepo] : [repo];

if (overlaps(isoHome, userDsh)) {
  console.error(`隔离校验失败：DSH_HOME (${isoHome}) 不得与用户目录 (${userDsh}) 重叠`);
  process.exit(1);
}
if (overlaps(hostCache, userDsh)) {
  console.error(`隔离校验失败：宿主缓存目录 (${hostCache}) 不得与用户目录 (${userDsh}) 重叠`);
  process.exit(1);
}
for (const root of repoRoots) {
  if (overlaps(ws, root)) {
    console.error(`隔离校验失败：测试工作区 (${ws}) 严禁与项目仓库 (${root}) 重叠`);
    process.exit(1);
  }
  if (overlaps(isoHome, root)) {
    console.error(`隔离校验失败：DSH_HOME (${isoHome}) 严禁与项目仓库 (${root}) 重叠`);
    process.exit(1);
  }
  if (overlaps(hostCache, root)) {
    console.error(`隔离校验失败：宿主缓存目录 (${hostCache}) 严禁与项目仓库 (${root}) 重叠`);
    process.exit(1);
  }
}
' "$DSH_HOME_HOST" "$REPO" "$WORKSPACE_HOST" "$HOST_CACHE_HOST" "$PRIMARY_REPO"

log "== 1/6 解析插件锁定 dsh 版本并准备隔离宿主"
WANT=$(node -e '
const fs = require("node:fs");
const pkg = JSON.parse(fs.readFileSync(process.argv[1], "utf8"));
const versions = new Set();
for (const field of ["dependencies", "devDependencies", "optionalDependencies"]) {
  for (const [name, ver] of Object.entries(pkg[field] ?? {})) {
    if (name.startsWith("@deepseek-ai/dsh-")) versions.add(String(ver));
  }
}
if (versions.size !== 1) {
  console.error(`package.json 中 @deepseek-ai/dsh-* 版本不唯一：${[...versions].join(", ")}`);
  process.exit(1);
}
const [ver] = [...versions];
if (!/^\d+\.\d+\.\d+(?:-[0-9A-Za-z.-]+)?$/.test(ver)) {
  console.error(`@deepseek-ai/dsh-* 必须锁定确切版本，当前为：${ver}`);
  process.exit(1);
}
process.stdout.write(ver);
' "$REPO/package.json")

if [ -n "${RDT_DSH_VERSION:-}" ] && [ "$RDT_DSH_VERSION" != "$WANT" ]; then
  log "错误：RDT_DSH_VERSION ($RDT_DSH_VERSION) 与插件锁定版本 ($WANT) 不一致"
  exit 1
fi

LOCAL_U="$HOST_CACHE_U/dsh-$WANT"
LOCAL_HOST=$(to_host_path "$LOCAL_U")
if [ "$("$LOCAL_U/node_modules/.bin/dsh" --version 2>/dev/null || true)" != "$WANT" ] || [ ! -f "$LOCAL_U/.rdt-pinned" ]; then
  log "安装隔离宿主 @deepseek-ai/dsh@$WANT 到 $LOCAL_HOST"
  BEFORE=$(npm view "@deepseek-ai/dsh@$WANT" time --json | node -e "let s='';process.stdin.on('data',d=>s+=d).on('end',()=>{const at=new Date(JSON.parse(s)[process.argv[1]]);process.stdout.write(new Date(at.getTime()+15*60000).toISOString())})" "$WANT")
  rm -rf "$LOCAL_U"
  mkdir -p "$LOCAL_U"
  INSTALL_LOG="$LOCAL_U/install.log"
  if ! (cd "$LOCAL_U" && npm init -y >/dev/null && npm i --no-audit --no-fund --loglevel=error --before="$BEFORE" "@deepseek-ai/dsh@$WANT") >"$INSTALL_LOG" 2>&1; then
    log "隔离宿主安装失败，日志尾部（$INSTALL_LOG）："
    tail -n 30 "$INSTALL_LOG" >&2 || true
    exit 1
  fi
  printf '%s\n' "$BEFORE" >"$LOCAL_U/.rdt-pinned"
fi

export PATH="$LOCAL_U/node_modules/.bin:$PATH"
export DSH_HOME="$DSH_HOME_HOST"
export RDT_DSH_PKG="$LOCAL_HOST/node_modules/@deepseek-ai/dsh/package.json"
HAVE=$("$LOCAL_U/node_modules/.bin/dsh" --version)
[ "$HAVE" = "$WANT" ] || { log "隔离宿主版本为 $HAVE，期望 $WANT"; exit 1; }
log "隔离宿主就绪：dsh $HAVE（DSH_HOME=$DSH_HOME_HOST）"

log "== 2/6 检查 dist 产物"
[ -f "$REPO_U/dist/index.mjs" ] || { log "缺少 dist/index.mjs，请先在仓库运行 pnpm build"; exit 1; }

log "== 3/6 创建独立隔离 profile ($PROFILE)"
mkdir -p "$DSH_HOME_U/profiles"
if [ -d "$PDIR_U" ]; then
  log "复用已有隔离 profile $PROFILE"
else
  mkdir -p "$PDIR_U"
  node -e '
const fs = require("node:fs");
fs.writeFileSync(process.argv[1], JSON.stringify({
  name: "dsh-profile-" + process.argv[2],
  private: true,
  dependencies: {},
  dsh: { profile: { bundles: ["@deepseek-ai/dsh-base", "@deepseek-ai/dsh-web-app"] } },
}, null, 2) + "\n");
' "$PDIR/package.json" "$PROFILE"
fi

log "== 4/6 链接安装当前插件仓库到隔离 profile"
ADD_LOG="$PDIR_U/plugin-add.log"
if ! "$LOCAL_U/node_modules/.bin/dsh" plugin --profile "$PROFILE" add "$REPO" >"$ADD_LOG" 2>&1; then
  log "插件安装失败，日志尾部（$ADD_LOG）："
  tail -n 30 "$ADD_LOG" >&2 || true
  exit 1
fi

log "== 5/6 写隔离配置并复制驱动脚本"
WELCOME=$(node -e '
const r = require("node:module").createRequire(process.argv[1]);
try {
  const f = r.resolve("@deepseek-ai/dsh-client-ui-settings-models/package.json").replace(/package\.json$/, "lib/types/onboarding-copy.d.ts");
  const m = /WELCOME_NOTICE_VERSION = "([^"]+)"/.exec(require("node:fs").readFileSync(f, "utf8"));
  process.stdout.write(m ? m[1] : "");
} catch {}
' "$RDT_DSH_PKG")

node -e '
const fs = require("node:fs");
const path = require("node:path");
const { pathToFileURL } = require("node:url");

const [patchFile, plugin, repo, pdir, welcome] = process.argv.slice(1);
const q = (s) => JSON.stringify(s);
const lines = [
  "# 实机测试隔离配置：停用真实模型，会话与存储写入独立 profile 目录，mock provider 由末尾 insert 加载。",
  `- id: ${plugin}`,
  "  config:",
  "    prefix: rdt",
  "- id: hmr",
  "  config:",
  `    root: [${q(path.join(repo, "dist").replace(/\\/g, "/"))}]`,
  "- id: agent-default-model",
  "  config:",
  "    provider: mock",
  "    model: mock-model",
  "- id: llm-deepseek",
  "  disabled: true",
  "- id: llm-deepseek-account",
  "  disabled: true",
  "- id: llm-pi-ai",
  "  disabled: true",
  "- id: session-title-llm",
  "  disabled: true",
  "- id: session-persistence-jsonl",
  "  config:",
  `    root: ${q(path.join(pdir, "test-sessions").replace(/\\/g, "/"))}`,
  "    compression: none",
  "- id: storage-json",
  "  config:",
  `    root: ${q(path.join(pdir, "test-storage").replace(/\\/g, "/"))}`,
  "- id: credentials",
  "  config:",
  `    path: ${q(path.join(pdir, "test-credentials.yaml").replace(/\\/g, "/"))}`,
];
if (welcome) {
  lines.push(
    "- id: ui-settings-general",
    "  config:",
    `    welcomeNoticeVersion: ${q(welcome)}`,
  );
}
const mockUrl = pathToFileURL(path.resolve(pdir, "mock-provider.mjs")).href;
lines.push(
  "- insert:",
  "    - id: rdt-mock",
  `      name: ${q(mockUrl)}`,
  "",
);
fs.writeFileSync(patchFile, lines.join("\n"), "utf8");
' "$PDIR/cordis.patch.yml" "$PLUGIN" "$REPO" "$PDIR" "$WELCOME"

mkdir -p "$PDIR_U/test-sessions" "$PDIR_U/test-storage" "$PDIR_U/shots"
cp "$SCRIPTS_DIR/mock-provider.mjs" "$SCRIPTS_DIR/run-test.mjs" "$PDIR_U/"

log "== 6/6 创建并注册专用隔离测试工作区"
rm -rf "$WORKSPACE_U"
mkdir -p "$WORKSPACE_U/notes"
cat >"$WORKSPACE_U/README.md" <<'EOF'
# Real Device Test Workspace

Isolated sample workspace for template plugin end-to-end verification.
EOF
cat >"$WORKSPACE_U/notes/hello.txt" <<'EOF'
isolated workspace sample text
EOF

RDT_PRIMARY_REPO="$PRIMARY_REPO" node "$SCRIPTS_DIR/register-workspace.mjs" "$PDIR" "$WORKSPACE_HOST" "$REPO" >&2

EXPORTS=$(cat <<EOF
export PATH="$LOCAL_U/node_modules/.bin:\$PATH"
export DSH_HOME="$DSH_HOME_HOST"
export RDT_DSH_PKG="$RDT_DSH_PKG"
export RDT_PROFILE="$PROFILE"
export RDT_PROFILE_DIR="$PDIR"
export RDT_REPO="$REPO"
export RDT_WORKSPACE="$WORKSPACE_HOST"
export RDT_RUN_ROOT="$(to_host_path "$RUN_ROOT_U")"
EOF
)

if [ "$EXPORT_MODE" = "1" ]; then
  printf '%s\n' "$EXPORTS"
else
  printf '\n隔离环境就绪。依次执行：\n%s\n' "$EXPORTS"
  printf '  (cd "%s" && node run-test.mjs)\n' "$PDIR_U"
  printf '  eval "$("%s/gui-up.sh" "%s")"\n' "$SCRIPTS_DIR" "$PROFILE"
  printf '  (cd "%s" && node "%s/browser-test.mjs")\n' "$REPO_U" "$SCRIPTS_DIR"
  printf '  "%s/gui-down.sh" --clean "%s"\n' "$SCRIPTS_DIR" "$PROFILE"
fi
