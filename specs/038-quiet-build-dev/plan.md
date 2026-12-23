# Implementation Plan: 收紧 build 与 dev 脚本输出噪音

**Branch**: `chore/038-quiet-build-dev` | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

## Summary

在 `package.json` 的 `dev` 与 `build` 脚本中为 `tsdown` 增加 `--logLevel warn`，消除正常构建与热重建的 `info` 级别冗余日志和清屏动作，同时保留警告、错误输出与 `test:dist` 既有行为，并同步更新 `CHANGELOG.md`。

## Technical Context

**Language/Version**: TypeScript / Node.js >= 24.9.0，pnpm 11

**Primary Dependencies**: `tsdown` (`^0.22.14`)、`typescript` (`^6.0.3`)、`vitest` (`^4.1.10`)、`@biomejs/biome` (`^2.5.8`)

**Storage**: N/A

**Testing**: 既有 Vitest 套件（`pnpm test:code`、`pnpm test:dist`）与 `pnpm format && pnpm run full-check`；命令输出与错误可见性按 `quickstart.md` 实测验证

**Target Platform**: Node.js CLI（本地终端、非 TTY 管道、Agent 后台会话与 GitHub Actions CI）

**Project Type**: DSH 插件模板仓库（Node 宿主入口 + 浏览器闭包产物）

**Performance Goals**: 保持构建耗时不劣化，`pnpm build` 中 `tsdown` 阶段正常输出降为 0 行

**Constraints**: 保持 `dist/` 产物范围与退出码语义不变；仅修改 `package.json` 脚本与 `CHANGELOG.md`

**Scale/Scope**: 2 条 npm 脚本（`dev`、`build`）与 1 条 `CHANGELOG.md` 记录

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 | Phase 0 前 | Phase 1 后 | 说明 |
| --- | --- | --- | --- |
| I. 宿主依赖版本 | PASS | PASS | 依赖保持原样，`@deepseek-ai/*` 锁定版本与 `pnpm-workspace.yaml` 维持一致 |
| II.1 测试范围 | PASS | PASS | 变更仅限脚本参数与文档，保留全部现有测试 |
| II.2 单元测试 | PASS | PASS | 函数边界清单：无新增或修改插件函数（N/A）；现有 `pnpm test:code` 全部保持通过 |
| II.3 确定性 | PASS | PASS | 全部现有测试维持确定性运行 |
| II.4 实机验证 | PASS | PASS | 隔离实机场景：无前端 UI、DOM、宿主装载或前后端通信变更（N/A） |
| II.5 发布回归与升级提醒 | PASS | PASS | `pnpm build` 末尾继续运行 `test:dist`（`package-pack` + 全量产物新鲜度），`dsh` 版本保持不变 |
| III. 文档结构 | PASS | PASS | `CHANGELOG.md` 记录变更；`docs/development.md` 维持单一归属 |
| IV. 质量门禁 | PASS | PASS | 交付前执行 `pnpm format && pnpm run full-check` 并确保退出码为 0 |
| V. 公开引用 | PASS | PASS | 全部跟踪文件仅使用仓库相对路径 |
| VI. 前端 UI 风格 | PASS | PASS | 不涉及前端界面（N/A） |
| VII. 脚本输出克制 | PASS | PASS | 收紧 `build` 与 `dev` 在终端与非 TTY 管道下的冗余输出，保留警告与错误 |

## Project Structure

### Documentation (this feature)

```text
specs/038-quiet-build-dev/
├── spec.md              # Feature specification (/speckit-specify)
├── research.md          # Exploration & technical decisions (/speckit-specify, /speckit-plan)
├── plan.md              # This file (/speckit-plan)
├── quickstart.md        # Runnable validation steps (/speckit-plan)
└── tasks.md             # Task breakdown (/speckit-tasks)
```

### Source Code (repository root)

```text
package.json             # 调整 scripts.dev 与 scripts.build，为 tsdown 添加 --logLevel warn
CHANGELOG.md             # 在 Unreleased -> Changed 下记录本次变更
```

**Structure Decision**: 本变更直接修改仓库根目录的 `package.json`（第 53–54 行）与 `CHANGELOG.md`，省略 `data-model.md` 与 `contracts/`。

## Complexity Tracking

无宪章偏离项。
