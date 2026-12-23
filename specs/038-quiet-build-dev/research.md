# Research: 收紧 build 与 dev 脚本输出噪音

## Repository Findings

- `package.json` 第 53–56 行定义核心构建与校验脚本：
  - `dev`: `tsdown --watch`
  - `build`: `tsdown && tsc -p tsconfig.build.json && pnpm run test:dist --reporter=minimal --silent=passed-only`
  - `check`: `pnpm run typecheck && pnpm run lint --diagnostic-level=error && pnpm run test:code --reporter=minimal --silent=passed-only`
  - `full-check`: `pnpm run check && pnpm run build`
- 现状实测 `pnpm run build` 输出三段内容：
  1. `tsdown`（v0.22.14，默认 `logLevel: info`）输出 15 行 `ℹ` / `✔` 日志，包含版本号、配置文件路径、host/client 两组入口/目标/tsconfig、`Build start`、`Cleaning`、产物大小表与 `Build complete`；`pnpm dev`（`tsdown --watch`）启动时输出同样 15 行，且每次重建会清屏并打印变更文件、大小表与重建耗时。
  2. `tsc -p tsconfig.build.json` 正常执行时输出 0 行。
  3. `pnpm run test:dist --reporter=minimal --silent=passed-only` 输出 pnpm 嵌套脚本回显（`$ vitest run --project dist ...`）与 Vitest 5 行 `minimal` 摘要；该配置在历史提交 `cd0d6623` 中与 `check` 的 `test:code` 对齐。
- 检查 `node_modules/tsdown/dist/run.mjs`、`build-D_enfyvD.mjs` 与 `logger-Das7E2bJ.mjs` 确认以下机制：
  - `LogLevels` 为 `silent: 0`、`error: 1`、`warn: 2`、`info: 3`；`logger.success` 与 `ReportPlugin`（体积报告）均在 `info` 级别输出，watch 模式的清屏（`clearScreen("info")`）、`Found ... changed, rebuilding...` 与 `Rebuilt in ...ms` 同样在 `info` 级别输出。
  - `globalLogger.level` 在 CLI 入口按 `flags.logLevel || "info"` 初始化；仅在 `tsdown.config.ts` 设置 `logLevel` 会让 `globalLogger` 保持 `info`，版本横幅、配置文件路径、`Build start` 与 `Cleaning` 仍会打印。通过 CLI 参数 `--logLevel <level>` 可同时作用于 `globalLogger` 与各构建组 `logger`。
  - 实测 `pnpm exec tsdown --logLevel warn` 与 `pnpm exec tsdown --logLevel error` 在当前仓库正常构建时均输出 0 行且退出码为 0。
  - `pnpm -s run test:dist --reporter=minimal --silent=passed-only` 可消除嵌套的 `$ vitest ...` 命令回显，保留 Vitest 5 行 minimal 摘要。
- 项目约束（`.specify/constitution.md`）：
  - 原则 II：测试范围限于插件自身行为、`package-pack` 与 `dependency-versions`，禁止为静态文案或工作流脚本字面值编写无意义测试；本变更不涉及前端 UI 或前后端通信，无需实机测试。
  - 原则 III：`docs/development.md` 归属命令说明；变更后同步维护 `CHANGELOG.md`。
  - 原则 IV：交付前通过 `pnpm format && pnpm run full-check`。
  - 原则 V：跟踪文件仅使用仓库内相对路径或公网 URL。
  - 原则 VII：命令与脚本保持克制、非 TTY 安全的输出，正常执行减少噪音，失败时保留关键错误信息。
- 本变更属于 `docs/template-conversion.md` 定义的「模板变更」，保持 `demo_echo` 示例、`README.md` 与现有测试完整可用。

## Technical Decisions

### Decision 1: 在 `package.json` 的 `dev` 与 `build` 脚本通过 CLI 传入 `--logLevel warn`

- **Decision**: 将 `package.json` 中 `dev` 改为 `tsdown --watch --logLevel warn`，`build` 中的 `tsdown` 改为 `tsdown --logLevel warn`。
- **Rationale**: `tsdown` 在 CLI 入口按 `flags.logLevel || "info"` 初始化 `globalLogger.level`，仅在 `tsdown.config.ts` 中配置 `logLevel` 仍会输出版本横幅、配置文件路径、`Build start` 与 `Cleaning` 行。通过 CLI 传 `--logLevel warn` 同时作用于全局日志器与各构建组日志器，正常构建与 watch 重建输出 0 行，同时保留打包警告与错误，并保持 `tsdown.config.ts` 仅描述构建配置本身。
- **Alternatives considered**:
  - 仅在 `tsdown.config.ts` 设置 `logLevel: 'warn'`：无法抑制 `globalLogger` 的启动与清理信息。
  - 使用 `--logLevel error` 或 `--logLevel silent`：会掩盖打包警告（用户已确认选 `warn`）。

### Decision 2: 保持 `build` 中的 `test:dist` 参数不变

- **Decision**: `build` 末尾保留 `pnpm run test:dist --reporter=minimal --silent=passed-only`。
- **Rationale**: 与用户确认结论一致，且与 `check` 中的 `test:code` 参数保持统一口径。
- **Alternatives considered**:
  - 改为 `pnpm -s run test:dist ...` 或完全静音：用户明确要求保持现状。

### Decision 3: 文档与变更记录同步范围

- **Decision**: 在 `CHANGELOG.md` 的 `Unreleased` 下记录 `dev` 与 `build` 收紧 `tsdown` 日志级别为 `warn`；`docs/development.md` 的命令表已准确描述两个命令职责，保持原样。
- **Rationale**: 遵守宪章原则 III（单一文档归属与按分支维护 `CHANGELOG.md`）。
- **Alternatives considered**:
  - 在 `docs/development.md` 重复展开 CLI 参数细节：会与 `package.json` 形成双写，违背原则 III。
