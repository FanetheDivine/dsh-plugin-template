# Feature Specification: 收紧 build 与 dev 脚本输出噪音

**Feature Branch**: `chore/038-quiet-build-dev`

**Created**: 2026-12-23

**Status**: Draft

**变更类别**: 模板变更

**Input**: User description: "`package.json` 的 `build`（`tsdown && tsc -p tsconfig.build.json && pnpm run test:dist --reporter=minimal --silent=passed-only`）与 `dev`（`tsdown --watch`）输出噪音太多"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - `pnpm build` 正常构建保持克制输出且失败时暴露完整诊断 (Priority: P1)

开发者与 Agent 运行 `pnpm build` 或 `pnpm run full-check` 时，构建过程跳过打包器的例行信息日志，保持终端与工具输出简洁；遇到打包异常、类型错误或产物测试失败时完整输出错误信息并以非零退出码中止。

**Why this priority**: `pnpm build` 是每次本地验收、CI 与 `full-check` 的必经步骤，冗余日志会淹没真实报错并消耗 Agent 上下文。

**Independent Test**: 在工作区执行 `pnpm build`，观察正常构建时打包阶段无例行 `ℹ`/`✔` 日志输出且产物完整生成；人为引入源码语法或类型错误时能看到明确错误并以非零退出码退出。

**Acceptance Scenarios**:

1. **Given** 源码与配置均有效，**When** 执行 `pnpm build`，**Then** `tsdown` 打包阶段无例行信息日志（版本号、配置路径、入口清单、体积表与完成提示），`dist/index.mjs`、`dist/client.js` 与类型声明正常生成，命令退出码为 0。
2. **Given** 源码存在打包错误、类型错误或产物测试失败，**When** 执行 `pnpm build`，**Then** 错误信息完整输出到终端，命令以非零退出码退出。
3. **Given** 源码与配置均有效，**When** 执行 `pnpm format && pnpm run full-check`，**Then** 全量门禁通过且退出码为 0。

---

### User Story 2 - `pnpm dev` 监听构建保持安静且异常可见 (Priority: P1)

开发者运行 `pnpm dev` 监听 `src/` 并热重建产物时，启动与正常重建过程跳过冗余横幅、体积表与清屏刷新，只保留必要的诊断信息，确保日志清晰可读且适合后台任务或非 TTY 环境。

**Why this priority**: `pnpm dev` 长期运行在开发终端或后台面板中，频繁全量输出与清屏会干扰调试日志观察。

**Independent Test**: 启动 `pnpm dev` 完成首次构建并触发一次源码保存，确认无启动横幅、配置列表与重复体积报告，且产物按最新源码重建；源码出错时立即输出错误诊断。

**Acceptance Scenarios**:

1. **Given** 源码有效，**When** 启动 `pnpm dev` 并完成首次构建，**Then** 打包器跳过启动横幅、入口清单与体积报告，`dist/index.mjs` 与 `dist/client.js` 正常产出。
2. **Given** `pnpm dev` 正在监听，**When** 修改 `src/` 下有效源码并保存，**Then** 产物自动重建，终端保持安静且不清屏刷屏。
3. **Given** `pnpm dev` 正在监听，**When** 保存包含语法错误的源码，**Then** 终端输出明确的打包错误信息。

---

### Edge Cases

- 打包器产生告警（如过时配置或依赖解析告警）时，`build` 与 `dev` 均按 `warn` 级别正常输出警告信息。
- 在非 TTY 管道或 Agent 后台执行环境中运行 `pnpm build` 或 `pnpm dev` 时，输出须保持可读且不依赖终端清屏控制序列。
- `pnpm build` 内部的 `pnpm run test:dist --reporter=minimal --silent=passed-only` 保持现状，与 `pnpm check` 的 `test:code` 口径一致。
- 本变更为脚本参数与文档维护，保持 `src/` 示例、`README.md` 与现有测试完整通过；验证方式为命令实测与全量门禁，符合宪章原则 II。

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: `package.json` 的 `build` 脚本 MUST 抑制 `tsdown` 在正常构建时的例行 `info` 级别输出（版本横幅、配置文件路径、入口/目标/tsconfig 列表、`Build start`、`Cleaning`、产物大小表与 `Build complete`）。
- **FR-002**: `package.json` 的 `dev` 脚本 MUST 抑制 `tsdown --watch` 在启动与正常重建时的例行 `info` 级别输出与终端清屏动作。
- **FR-003**: `build` 与 `dev` 的打包日志级别 MUST 设为 `warn`，并覆盖打包器的全局日志器与各构建组日志器，确保正常构建零输出、警告与错误完整输出且构建失败时 `build` 返回非零退出码。
- **FR-004**: `build` 脚本中的 `pnpm run test:dist --reporter=minimal --silent=passed-only` MUST 保持现状，在失败时保留失败用例详情与非零退出码。
- **FR-005**: `build` 与 `dev` 的产物产出范围（`dist/index.mjs`、`dist/client.js` 及类型声明）与构建语义 MUST 保持不变，现有 `package-pack` 与产物新鲜度测试全部通过。
- **FR-006**: `CHANGELOG.md` MUST 记录本次 `build` 与 `dev` 输出收紧变更；若命令说明有变动，同步更新 `docs/development.md`。

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: 正常执行 `pnpm build` 时，`tsdown` 阶段的输出行数从 15 行降为 0 行。
- **SC-002**: 正常启动 `pnpm dev` 及触发单次源码重建时，`tsdown` 阶段无启动横幅、配置摘要、产物大小表与清屏序列输出。
- **SC-003**: `pnpm build` 与 `pnpm dev` 在源码存在语法或构建错误时 100% 输出错误信息，且 `pnpm build` 返回非零退出码；存在打包告警时按 `warn` 级别正常输出。
- **SC-004**: `pnpm format && pnpm run full-check` 退出码为 0，全部源码测试与产物测试通过。

## Assumptions

- 变更范围限于 `package.json` 脚本、`CHANGELOG.md` 与必要的 `docs/development.md` 同步，源码与 `tsdown.config.ts` 保持原样。
- `pnpm check` 维持现有输出策略。
- 单独运行 `pnpm test:dist` 维持默认完整 Vitest 输出；收紧参数只作用于 `build` 与 `dev` 脚本。

## Clarifications

### Session 2026-12-23

- Q: `build` 与 `dev` 中的 `tsdown` 日志级别应设为哪一档？ → A: Option A，`build` 与 `dev` 统一使用 `--logLevel warn`（正常构建/重建零输出，保留警告与错误）。
- Q: `build` 脚本中的 `test:dist` 输出应如何处理？ → A: Option B，保持 `pnpm run test:dist --reporter=minimal --silent=passed-only` 现状，仅收紧 `tsdown`。
