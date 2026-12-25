# Implementation Plan: 脚本调用示例改为直接执行

**Branch**: `docs/041-direct-script-invocation` | **Date**: 2026-12-25 | **Spec**: [spec.md](./spec.md)

**Note**: This template is filled in by the `/speckit-plan` command; its definition describes the execution workflow.

## Summary

移除文档示例、脚本提示与脚本内部调用中的 `bash` 前缀，统一直接执行仓库 `.sh` 脚本；为被直接调用的 6 个脚本补齐 Git 可执行位。变更不涉及插件运行时代码。

## Technical Context

**Language/Version**: Markdown、Bash、JavaScript (Node.js ESM)

**Primary Dependencies**: 无新增依赖

**Storage**: N/A

**Testing**: 不新增单元测试。原则 II 禁止测试 shell 脚本与静态文案；使用 `git grep`、`git ls-files -s`、直接执行脚本与 `pnpm format && pnpm run full-check` 验证

**Target Platform**: Windows Git Bash、Linux、macOS

**Project Type**: DSH 插件模板仓库

**Performance Goals**: N/A

**Constraints**: 保持 shebang、Markdown 代码块语言标记、历史脚本路径与脚本业务逻辑；脚本行尾保持 LF；脚本索引 mode 为 `100755`

**Scale/Scope**: 17 处历史 spec quickstart 示例、14 处 `.dsh/skills/real-device-test/` 文档与提示示例、2 处脚本内部调用、6 个脚本可执行位

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 | 结论 | 说明 |
| --- | --- | --- |
| I. 宿主依赖版本 | N/A | 不修改依赖。 |
| II. 测试原则 | PASS | 范围：仅改脚本调用文本与可执行位，不新增插件行为。单测：不新增，遵循禁止测试 shell 脚本与静态文案。确定性：不涉及。实机验证：不涉及前端 UI、交互、DOM、宿主装载或前后端 HTTP 通信。发布回归：不修改进包资产与构建产物，`package-pack` 与 `dist-freshness` 由 `full-check` 回归。 |
| III. 文档结构 | PASS | 仅调整既有文档与脚本提示中的调用形式，信息归属不变。 |
| IV. 质量门禁 | PASS | 交付前运行 `pnpm format && pnpm run full-check`。 |
| V. 公开引用 | PASS | 仅使用仓库相对路径与 `./` 相对调用。 |
| VI. 前端 UI 风格 | N/A | 无界面变更。 |
| VII. 脚本输出克制 | PASS | 脚本提示保持单行，不增加输出周期或全表刷新。 |

**函数边界清单**: 无插件函数变更；仅 `gui-up.sh` 两处内部调用改为直接执行 `gui-down.sh`。

**隔离实机场景**: 无。

## Project Structure

### Documentation (this feature)

```text
specs/041-direct-script-invocation/
├── spec.md
├── research.md
├── plan.md
├── quickstart.md
└── tasks.md
```

### Source Code (repository root)

```text
.dsh/skills/real-device-test/
├── SKILL.md
├── references/pitfalls.md
└── scripts/
    ├── browser-test.mjs
    ├── gui-down.sh
    ├── gui-up.sh
    └── setup-env.sh

.dsh/skills/release/scripts/
├── wait-ci-run.sh
└── wait-npm-version.sh

.specify/scripts/
├── sync-baseline.sh
├── wait-pr-checks.sh
└── wait-pr-merge.sh

specs/
├── 005-upgrade-dsh-deps/quickstart.md
├── 008-web-client-example/quickstart.md
├── 011-plugin-config-panel/quickstart.md
├── 013-i18n-metadata/quickstart.md
├── 020-hot-plugin-update/quickstart.md
├── 033-gui-port-fallback/quickstart.md
├── 036-tests-and-scripts/quickstart.md
└── 040-release-skill-paths/quickstart.md
```

**Structure Decision**: 只编辑现有文档与脚本调用行，并调整脚本 Git mode；不新增源码模块、测试或构建配置。

## Complexity Tracking

无。
