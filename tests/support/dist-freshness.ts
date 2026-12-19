// 产物新鲜度检查：从 tsdown.config.ts 与 package.json exports 派生全部宿主入口、类型声明与浏览器产物，校验缺失与过期。
import { readdirSync, readFileSync, statSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { CLIENT_BUNDLE_FILES, HOST_ENTRIES } from '../../tsdown.config.ts';

/** 参与构建的固定文件（相对仓库根）。 */
export const BUILD_INPUT_FILES = [
  'tsdown.config.ts',
  'tsconfig.json',
  'tsconfig.build.json',
  'package.json',
] as const;

/** 参与构建的源码目录（相对仓库根）。 */
export const BUILD_INPUT_DIRS = ['src'] as const;

/** 仓库根目录（tests/support 的上两级）。 */
const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');

/** 把 src/*.ts 入口路径映射为 tsconfig.build.json 生成的 dist/*.d.ts 路径。 */
function declarationPathForSource(sourcePath: string): string {
  return sourcePath.replace(/^src\//, 'dist/').replace(/\.tsx?$/, '.d.ts');
}

/** 递归提取 package.json exports 字段中所有指向 dist/ 的非通配路径（规范化去掉前导 ./）。 */
export function exportDistTargets(exportsField: unknown): string[] {
  const out = new Set<string>();
  const visit = (value: unknown): void => {
    if (typeof value === 'string') {
      const normalized = value.replace(/^\.\//, '');
      if (normalized.startsWith('dist/') && !normalized.includes('*')) {
        out.add(normalized);
      }
      return;
    }
    if (value !== null && typeof value === 'object') {
      for (const child of Object.values(value as Record<string, unknown>)) {
        visit(child);
      }
    }
  };
  visit(exportsField);
  return [...out].sort();
}

/** 从指定仓库根读取 package.json 的 exports 字段并提取 dist 目标路径。 */
function readPackageExportDistTargets(root: string): string[] {
  const raw = JSON.parse(readFileSync(path.join(root, 'package.json'), 'utf8')) as {
    exports?: unknown;
  };
  return exportDistTargets(raw.exports);
}

/** 派生全部应生成的构建产物清单（宿主 .mjs、全部对应 .d.ts、package.json exports 声明目标与全部浏览器产物）。 */
export function expectedBuildProducts(root: string = ROOT): string[] {
  const set = new Set<string>([
    ...Object.keys(HOST_ENTRIES).map((name) => `dist/${name}.mjs`),
    ...Object.values(HOST_ENTRIES).map(declarationPathForSource),
    ...CLIENT_BUNDLE_FILES.map((fileName) => `dist/${fileName}`),
    ...readPackageExportDistTargets(root),
  ]);
  return [...set].sort();
}

/** 递归列出目录下的文件，返回相对仓库根的路径。 */
function listFiles(root: string, relativeDir: string): string[] {
  const absolute = path.join(root, relativeDir);
  const files: string[] = [];
  for (const entry of readdirSync(absolute, { withFileTypes: true })) {
    const relative = path.posix.join(relativeDir, entry.name);
    if (entry.isDirectory()) files.push(...listFiles(root, relative));
    else if (entry.isFile()) files.push(relative);
  }
  return files;
}

/** 读取文件的修改时间（毫秒）；文件不存在时返回 undefined。 */
function mtimeOf(root: string, relative: string): number | undefined {
  try {
    return statSync(path.join(root, relative)).mtimeMs;
  } catch {
    return undefined;
  }
}

/** 判断产物是否新鲜：全部产物存在，且没有构建输入晚于最旧产物。 */
export function assertFreshDist(
  root: string = ROOT,
  products: readonly string[] = expectedBuildProducts(ROOT),
): void {
  const entries = products.map((relative) => ({
    relative,
    mtime: mtimeOf(root, relative),
  }));
  const missing = entries.filter((entry) => entry.mtime === undefined);
  const present = entries.filter((entry) => entry.mtime !== undefined);
  if (present.length === 0) throw new Error(formatIssue(missing, []));

  const oldestProduct = Math.min(...present.map((entry) => entry.mtime as number));
  const inputs = [...BUILD_INPUT_DIRS.flatMap((dir) => listFiles(root, dir)), ...BUILD_INPUT_FILES];
  const stale = inputs.filter((relative) => {
    const modified = mtimeOf(root, relative);
    return modified !== undefined && modified > oldestProduct;
  });
  if (missing.length === 0 && stale.length === 0) return;
  throw new Error(formatIssue(missing, stale));
}

/** 组装失败信息：列出缺失与过期文件，给出修复命令。 */
function formatIssue(missing: Array<{ relative: string }>, stale: string[]): string {
  const lines = ['产物缺失或已过期：'];
  if (missing.length > 0) lines.push(`- 缺失：${missing.map((item) => item.relative).join('、')}`);
  if (stale.length > 0) lines.push(`- 晚于产物：${stale.join('、')}`);
  lines.push('请运行 pnpm build：该命令重建产物，并在末尾运行 test:dist。');
  return lines.join('\n');
}
