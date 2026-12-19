// 注册专用隔离测试工作区：重写 profile 的 test-storage/workspace.json。
// 用法：node register-workspace.mjs <profile目录> <测试工作区绝对路径> <插件仓库绝对路径>
// 硬性约束：严禁写入用户 ~/.dsh，严禁将插件仓库或其子目录/父目录注册为测试工作区。
import { existsSync, mkdirSync, readdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { basename, join, resolve } from 'node:path';

const [pdir, workspaceIn, repoIn] = process.argv.slice(2);
const repoCheck = repoIn ?? process.env.RDT_REPO;
if (!pdir || !workspaceIn || !repoCheck) {
  console.error(
    '用法: node register-workspace.mjs <profile目录> <测试工作区绝对路径> <插件仓库绝对路径>',
  );
  process.exit(1);
}

/** 规范化路径用于重叠比较。 */
function normalizeForCompare(target) {
  const normalized = resolve(target).replace(/\\+/g, '/').replace(/\/+$/, '');
  return process.platform === 'win32' ? normalized.toLowerCase() : normalized;
}

/** 判断两个目录是否存在包含或相等关系。 */
function overlaps(a, b) {
  return a === b || a.startsWith(`${b}/`) || b.startsWith(`${a}/`);
}

const pdirAbs = resolve(pdir);
const workspaceAbs = resolve(workspaceIn);
const repoAbs = resolve(repoCheck);
const primaryRepoAbs = process.env.RDT_PRIMARY_REPO ? resolve(process.env.RDT_PRIMARY_REPO) : '';
const userDsh = normalizeForCompare(join(homedir(), '.dsh'));
const pdirNorm = normalizeForCompare(pdirAbs);
const wsNorm = normalizeForCompare(workspaceAbs);
const repoRoots = [normalizeForCompare(repoAbs)];
if (primaryRepoAbs) {
  const primaryNorm = normalizeForCompare(primaryRepoAbs);
  if (!repoRoots.includes(primaryNorm)) repoRoots.push(primaryNorm);
}

if (overlaps(pdirNorm, userDsh)) {
  console.error(`拒绝注册：profile 目录 (${pdirAbs}) 严禁与用户目录 (${userDsh}) 重叠`);
  process.exit(1);
}
for (const rootNorm of repoRoots) {
  if (overlaps(pdirNorm, rootNorm)) {
    console.error(`拒绝注册：profile 目录 (${pdirAbs}) 严禁与插件仓库 (${rootNorm}) 重叠`);
    process.exit(1);
  }
  if (overlaps(wsNorm, rootNorm)) {
    console.error(
      `拒绝注册测试工作区：${workspaceAbs} 与插件仓库 ${rootNorm} 重叠，严禁使用项目自身作为测试工作区`,
    );
    process.exit(1);
  }
}

mkdirSync(workspaceAbs, { recursive: true });
const wsId = 'aaaaaaaa-bbbb-4ccc-8ddd-eeeeeeeeeeee';
const storedPath = process.platform === 'win32' ? workspaceAbs.replace(/\//g, '\\') : workspaceAbs;
const now = new Date().toISOString();

// 收集该测试工作区已有的会话 id
const ids = [];
const sessRoot = join(pdirAbs, 'test-sessions');
if (existsSync(sessRoot)) {
  for (const slug of readdirSync(sessRoot)) {
    if (!slug.includes(basename(workspaceAbs))) continue;
    const dir = join(sessRoot, slug);
    if (!statSync(dir).isDirectory()) continue;
    for (const s of readdirSync(dir)) ids.push(s);
  }
}

const storageDir = join(pdirAbs, 'test-storage');
mkdirSync(storageDir, { recursive: true });
const file = join(storageDir, 'workspace.json');
let doc = {
  unit: { name: 'workspace', version: 2 },
  global: { initialized: true, workspaceIds: [], archivedSessionIds: [], pinnedSessionIds: [] },
  tables: { workspaces: {} },
};
if (existsSync(file)) {
  try {
    doc = JSON.parse(readFileSync(file, 'utf8'));
  } catch {
    // 文件为空或损坏时重建
  }
}
doc.unit = { name: 'workspace', version: 2 };
delete doc.version;
doc.global ??= { workspaceIds: [] };
doc.global.initialized = true;
doc.tables ??= { workspaces: {} };
doc.tables.workspaces ??= {};
doc.global.workspaceIds = [wsId];
delete doc.global.defaultWorkspaceId;
doc.tables.workspaces = {};
doc.tables.workspaces[wsId] = {
  path: storedPath,
  title: basename(workspaceAbs),
  sessionIds: ids,
  createdAt: now,
  updatedAt: now,
};
writeFileSync(file, JSON.stringify(doc, null, 2));
console.log(`已注册隔离测试工作区 ${wsId} ${storedPath}，包含 ${ids.length} 个会话`);
