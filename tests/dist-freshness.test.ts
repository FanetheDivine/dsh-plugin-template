// 产物新鲜度检查的纯函数与隔离临时目录边界测试：覆盖清单派生、新鲜、过期与缺失场景。
import { mkdirSync, mkdtempSync, rmSync, utimesSync, writeFileSync } from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { afterEach, describe, expect, it } from 'vitest';

import {
  assertFreshDist,
  BUILD_INPUT_FILES,
  expectedBuildProducts,
  exportDistTargets,
} from './support/dist-freshness.ts';

/** 输入的默认时间戳（秒），早于产物。 */
const INPUT_SECONDS = 1_700_000_000;

/** 产物的默认时间戳（秒），晚于输入。 */
const PRODUCT_SECONDS = 1_700_000_100;

/** 用例创建的临时目录，结束时统一清理。 */
const createdDirs: string[] = [];

afterEach(() => {
  for (const dir of createdDirs.splice(0)) rmSync(dir, { recursive: true, force: true });
});

/** 写入文件并设置修改时间。 */
function write(root: string, relative: string, seconds: number, content = '// fixture\n'): void {
  const file = path.join(root, relative);
  mkdirSync(path.dirname(file), { recursive: true });
  writeFileSync(file, content);
  utimesSync(file, seconds, seconds);
}

/** 在隔离临时目录构造构建输入与全部产物齐全的项目。 */
function createProject(options: {
  inputSeconds?: number;
  productSeconds?: number | null;
  products?: readonly string[];
  inputs?: readonly string[];
}): string {
  const root = mkdtempSync(path.join(os.tmpdir(), 'dsh-dist-freshness-'));
  createdDirs.push(root);
  const allProducts = options.products ?? expectedBuildProducts();
  for (const relative of options.inputs ?? ['src/client/index.ts', ...BUILD_INPUT_FILES]) {
    write(root, relative, options.inputSeconds ?? INPUT_SECONDS);
  }
  if (options.productSeconds !== null) {
    for (const relative of allProducts) {
      write(root, relative, options.productSeconds ?? PRODUCT_SECONDS);
    }
  }
  return root;
}

describe('expectedBuildProducts', () => {
  it('覆盖全部宿主入口、对应声明文件、package.json exports 目标与全部浏览器产物', () => {
    const products = expectedBuildProducts();
    expect(products).toContain('dist/index.mjs');
    expect(products).toContain('dist/index.d.ts');
    expect(products).toContain('dist/client.js');
    expect(products).toContain('dist/client/index.d.ts');
    expect(new Set(products).size).toBe(products.length);
  });

  it('exportDistTargets 仅提取 package.json exports 中非通配 dist 目标并自动去重', () => {
    expect(exportDistTargets(undefined)).toEqual([]);
    expect(exportDistTargets(null)).toEqual([]);
    expect(
      exportDistTargets({
        '.': { types: './dist/index.d.ts', import: './dist/index.mjs' },
        './client': { types: './dist/client/index.d.ts', default: './dist/client.js' },
        './dup': './dist/index.mjs',
        './glob': './dist/*.mjs',
        './locale/*.json': './locale/*.json',
      }),
    ).toEqual(['dist/client.js', 'dist/client/index.d.ts', 'dist/index.d.ts', 'dist/index.mjs']);
  });
});

describe('assertFreshDist', () => {
  it('全部产物存在且晚于构建输入时通过', () => {
    const root = createProject({});
    expect(() => assertFreshDist(root)).not.toThrow();
  });

  it('嵌套源码文件晚于产物时失败并指出具体文件与修复命令', () => {
    const root = createProject({});
    write(root, 'src/client/nested/mod.ts', PRODUCT_SECONDS + 50);
    expect(() => assertFreshDist(root)).toThrow(/src\/client\/nested\/mod\.ts/);
    expect(() => assertFreshDist(root)).toThrow(/pnpm build/);
  });

  it('固定构建配置文件晚于产物时失败', () => {
    const root = createProject({});
    write(root, 'tsdown.config.ts', PRODUCT_SECONDS + 50);
    expect(() => assertFreshDist(root)).toThrow(/tsdown\.config\.ts/);
  });

  it('产物全部缺失时失败并列出修复命令', () => {
    const root = createProject({ productSeconds: null });
    expect(() => assertFreshDist(root)).toThrow(/dist\/client\.js/);
    expect(() => assertFreshDist(root)).toThrow(/pnpm build/);
  });

  it('缺少任一产物时失败并指出缺失项', () => {
    const all = expectedBuildProducts();
    const target = 'dist/client/index.d.ts';
    const root = createProject({ products: all.filter((item) => item !== target) });
    expect(() => assertFreshDist(root)).toThrow(/dist\/client\/index\.d\.ts/);
  });
});
