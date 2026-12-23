# Quickstart: 验证 build 与 dev 输出收紧

## 前置条件

- 位于特性 worktree 根目录（`chore/038-quiet-build-dev` 分支）。
- 已执行 `pnpm install` 安装依赖。

## 1. 验证 `pnpm build` 正常构建零 `tsdown` 噪音

```sh
pnpm run build
```

预期结果：

- 退出码为 `0`。
- 输出中不包含 `tsdown` 的 `ℹ` / `✔` 例行信息（版本号、配置路径、入口清单、产物大小表、`Build complete`）。
- 保留 `pnpm run test:dist --reporter=minimal --silent=passed-only` 的既有输出。
- `dist/index.mjs`、`dist/client.js`、`dist/index.d.ts` 与 `dist/client/index.d.ts` 正常生成。

## 2. 验证 `pnpm dev` 启动与重建安静

```sh
pnpm run dev
```

在后台或另一终端启动后，等待首次产物生成并触碰一次 `src/constants.ts`（保存后还原），随后停止进程。

预期结果：

- 启动与有效源码重建阶段均无 `tsdown` 启动横幅、配置摘要、产物大小表与清屏序列。
- `dist/index.mjs` 与 `dist/client.js` 的修改时间随源码变更更新。

## 3. 验证构建错误可见

临时在 `src/constants.ts` 写入一处语法错误后运行 `pnpm run build`（验证后立即还原文件）：

预期结果：

- 终端完整输出 `tsdown` 构建错误信息。
- `pnpm run build` 以非零退出码中止。

## 4. 全量质量门禁

```sh
pnpm format && pnpm run full-check
```

预期结果：

- 退出码为 `0`，类型检查、lint、`test:code`、构建与 `test:dist` 全部通过。
