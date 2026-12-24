# Implementation Plan: 统一 release skill 脚本调用路径

**Branch**: `fix/040-release-skill-paths` | **Date**: 2026-12-24 | **Spec**: [spec.md](./spec.md)

## Summary

将 `.dsh/skills/release/SKILL.md` 中步骤 4 与步骤 5 的脚本调用从 `./scripts/wait-ci-run.sh <run-id>`、`./scripts/wait-npm-version.sh` 改为仓库根目录相对路径 `.dsh/skills/release/scripts/wait-ci-run.sh <run-id>` 与 `.dsh/skills/release/scripts/wait-npm-version.sh`，并同步修正 `CHANGELOG.md` 的对应条目，使全部 skill 的 `sh` 命令块统一以仓库根目录为基准。

## Technical Context

**Language/Version**: Markdown（skill 文档与变更日志）

**Primary Dependencies**: 无新增依赖；沿用 `.dsh/skills/release/scripts/` 现有 Bash 脚本

**Storage**: N/A

**Testing**: `pnpm format && pnpm run full-check`（含 biome、tsc、vitest 与构建产物校验）

**Target Platform**: DSH 插件模板仓库（Windows Git Bash / Linux / macOS）

**Project Type**: DSH 插件模板（模板变更）

**Performance Goals**: N/A

**Constraints**: 遵守 `.specify/constitution.md` 原则 II–V 与 VII，不修改脚本运行逻辑与输出契约

**Scale/Scope**: 修改 `.dsh/skills/release/SKILL.md` 与 `CHANGELOG.md` 共 2 个文件

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 | 检查结果 | 说明 |
| --- | --- | --- |
| I. 宿主依赖版本 | PASS | 不改动 `package.json` 与 `pnpm-workspace.yaml` |
| II. 测试原则（范围） | PASS | 原则 II 明确禁止测试仓库/工作流 shell 脚本与静态文案；本次不新增对应测试，保留全部现有插件单测与打包防线 |
| II. 测试原则（单元测试） | PASS | 本次无插件后端或前端函数变更，函数边界清单为 N/A |
| II. 测试原则（确定性） | PASS | 不影响 `tests/` 确定性套件 |
| II. 测试原则（实机验证） | PASS | 不涉及前端 UI、DOM、宿主装载或前后端通信变更，隔离实机场景为 N/A |
| II. 测试原则（发布回归与升级提醒） | PASS | `.dsh/` 与 `scripts/` 均在 npm 发布排除列表内，`package-pack` 与 `full-check` 保持通过 |
| III. 文档结构 | PASS | 同步修正 `CHANGELOG.md` 中 `## Unreleased` 的过时描述 |
| IV. 质量门禁 | PASS | 交付前执行 `pnpm format && pnpm run full-check` |
| V. 公开引用 | PASS | 仅使用仓库内相对路径，无本机绝对路径 |
| VI. 前端 UI 风格 | PASS | 不涉及前端 UI |
| VII. 脚本输出克制 | PASS | 保持 `SKILL.md` 命令片段简洁可读，不改动脚本输出契约 |

Phase 1 设计复核：无新增违例，无需填写 Complexity Tracking。

## Project Structure

### Documentation (this feature)

```text
specs/040-release-skill-paths/
├── spec.md              # Feature specification (/speckit-specify)
├── research.md          # Exploration & technical research (/speckit-specify, /speckit-plan)
├── plan.md              # This file (/speckit-plan command output)
├── quickstart.md        # Phase 1 validation guide (/speckit-plan command)
└── tasks.md             # Task breakdown (/speckit-tasks command)
```

### Source Code (repository root)

```text
.dsh/skills/release/
├── SKILL.md                      # 修改：步骤 4、5 改用仓库根相对路径
└── scripts/
    ├── wait-ci-run.sh            # 保持不变
    └── wait-npm-version.sh       # 保持不变

CHANGELOG.md                      # 修改：同步 ## Unreleased 条目描述
```

**Structure Decision**: 保持两个专用脚本位于 `.dsh/skills/release/scripts/`，仅将 `SKILL.md` 命令块中的调用路径与 `CHANGELOG.md` 描述统一为仓库根目录相对路径。

## Complexity Tracking

无偏离，不适用。
