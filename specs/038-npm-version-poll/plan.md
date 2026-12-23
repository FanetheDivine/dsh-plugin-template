# Implementation Plan: 发布流程轮询 npm 版本

**Branch**: `chore/038-npm-version-poll` | **Date**: 2026-12-23 | **Spec**: [spec.md](./spec.md)

## Summary

新增 `.specify/scripts/wait-npm-version.sh`，从仓库 `package.json` 读取包名与目标版本，轮询 `npm view <package> version` 直到版本一致、超时或连续查询失败。脚本按宪章原则 VII 保持克制输出。`.dsh/skills/release/SKILL.md` 第 5 步改为调用该脚本，同步更新 `docs/development.md` 脚本清单与 `CHANGELOG.md`。

## Technical Context

**Language/Version**: Bash（Windows Git Bash / Linux / macOS）+ Node.js >= 24.9（仅用于解析 `package.json`）

**Primary Dependencies**: `npm` CLI、`node`、`package.json`

**Storage**: N/A

**Testing**: 按宪章原则 II 不为仓库 shell 脚本编写单元测试；通过 `args`/桩 `npm` 手动执行脚本验证四类场景，交付前运行 `pnpm format && pnpm run full-check`

**Target Platform**: 跨平台、非 TTY 管道安全

**Project Type**: 仓库工作流脚本与 skill 文档

**Performance Goals**: 未变化周期零输出；默认 10 秒轮询，5 分钟超时

**Constraints**:
- 变更类别为「模板变更」，保持 `demo_echo` 示例、README 与测试可用
- 脚本不硬编码包名，默认读取 `package.json` 并支持 `--package`、`--version` 覆盖
- 环境变量 `NPM_BIN` 可覆盖 npm 命令，便于用桩脚本校验
- 遵循宪章原则 VII 的输出契约与原则 V 的公开引用

**Scale/Scope**: 新增 1 个 shell 脚本，修改 1 个 skill、2 份文档

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 / 条款 | Phase 0 前核查 | Phase 1 设计后复核 | 说明 |
| --- | --- | --- | --- |
| I. 宿主依赖版本 | PASS | PASS | 不改依赖 |
| II. 测试原则 | PASS | PASS | 不为 shell 脚本新增单元测试，不涉及前端或通信，无需实机测试 |
| III. 文档结构 | PASS | PASS | `docs/development.md` 维护脚本清单，skill 只写调用片段，`CHANGELOG.md` 记录变更 |
| IV. 质量门禁 | PASS | PASS | 交付前执行 `pnpm format && pnpm run full-check` |
| V. 公开引用 | PASS | PASS | 仅使用仓库相对路径与公网 URL |
| VI. 前端 UI 风格 | N/A | N/A | 不涉及前端 UI |
| VII. 脚本输出克制 | PASS | PASS | 启动行、状态变化行、终态行与错误原因；未变化周期零输出 |

## Project Structure

### Documentation (this feature)

```text
specs/038-npm-version-poll/
├── spec.md
├── research.md
├── plan.md
├── data-model.md
├── quickstart.md
└── tasks.md
```

### Source Code & Governance Files (repository root)

```text
.specify/scripts/
└── wait-npm-version.sh        # 新增：轮询 npm 版本与 package.json 一致

.dsh/skills/release/
└── SKILL.md                   # 第 5 步改为调用 wait-npm-version.sh，更新失败处理

docs/
└── development.md             # 脚本清单增加 wait-npm-version.sh

CHANGELOG.md                   # Unreleased 增加条目
```

**Structure Decision**: 新脚本与现有轮询脚本同放 `.specify/scripts/`，供 `release` skill 以仓库相对路径直接调用。

## Complexity Tracking

无宪章偏离。
