// 打包报告解析的纯函数输入输出与边界测试：覆盖数组、对象、多包合并、非法元素与非法根形状。
import { describe, expect, it } from 'vitest';

import { packedFilePaths } from './support/pack-report.ts';

/** 单个包的报告样例。 */
const PACK_REPORT = {
  name: 'demo-pkg',
  version: '1.0.0',
  files: [{ path: 'dist/index.mjs' }, { path: 'README.md' }],
};

describe('packedFilePaths', () => {
  it('接受 npm 11 的数组形状并合并多个包条目', () => {
    const second = { name: 'pkg-b', files: [{ path: 'dist/client.js' }] };
    expect(packedFilePaths([PACK_REPORT, second])).toEqual([
      'dist/index.mjs',
      'README.md',
      'dist/client.js',
    ]);
  });

  it('接受 npm 12 的对象形状并合并多个包条目', () => {
    const second = { name: 'pkg-b', files: [{ path: 'locale/en.json' }] };
    expect(packedFilePaths({ a: PACK_REPORT, b: second })).toEqual([
      'dist/index.mjs',
      'README.md',
      'locale/en.json',
    ]);
  });

  it('空数组与空对象返回空列表', () => {
    expect(packedFilePaths([])).toEqual([]);
    expect(packedFilePaths({})).toEqual([]);
  });

  it('跳过缺少 files 字段或含非法元素的条目', () => {
    const mixed = {
      name: 'mixed',
      files: [{ path: 'ok.js' }, null, {}, { path: 123 }, 'raw-string'],
    };
    expect(packedFilePaths([null, { name: 'empty' }, { files: 'not-array' }, mixed])).toEqual([
      'ok.js',
    ]);
  });

  it.each([null, undefined, '[]', 42, true])('拒绝非法根输入 %p 并抛出 TypeError', (input) => {
    expect(() => packedFilePaths(input)).toThrow(TypeError);
  });
});
