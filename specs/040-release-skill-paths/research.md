# Research: 统一 release skill 脚本调用路径

## Repository Findings

- `.dsh/skills/release/SKILL.md` 第 9 行要求在 `main` 分支的主工作区（仓库根目录）执行，`git pull`、`pnpm i` 与 `pnpm run release` 均以仓库根目录为工作目录；第 28 行与第 34 行在 `sh` 代码块中分别使用 `./scripts/wait-ci-run.sh <run-id>` 与 `./scripts/wait-npm-version.sh`。
- 实际脚本位于 `.dsh/skills/release/scripts/wait-ci-run.sh` 与 `.dsh/skills/release/scripts/wait-npm-version.sh`，且仓库根目录存在同名的 `scripts/` 目录（含 `scripts/release-archive.mjs`）。
- 加载 skill 时，DSH 注入 `<skill_resources>` 提示 `Resolve relative paths mentioned by this skill against the base directory before using them.`，基目录为 `.dsh/skills/<name>`；在 `sh` 代码块中写 `./scripts/...` 易被直接当成仓库根目录下的 `./scripts/...` 执行而找不到文件。
- 仓库其余包含脚本调用的 skill 均在 `sh` 代码块中使用仓库根目录相对路径：
  - `.dsh/skills/speckit-worktree-create/SKILL.md` 与 `.dsh/skills/speckit-worktree-finish/SKILL.md` 使用 `.specify/scripts/...`。
  - `.dsh/skills/real-device-test/SKILL.md` 在 `sh` 代码块中使用 `.dsh/skills/real-device-test/scripts/...`，仅在 Markdown 文档链接中使用相对 skill 基目录的 `references/cases.md` 与 `references/pitfalls.md`。
- `CHANGELOG.md` 第 8 行（`## Unreleased`）当前记载为「`release` skill 通过相对路径 `./scripts/` 调用两个脚本」，需要同步更新以保持文档描述与实际一致。
- 约束核对（`.specify/constitution.md`）：
  - 原则 II：禁止测试仓库或工作流 shell 脚本、静态文案；本变更仅涉及 skill 文档与 `CHANGELOG.md`，不改动插件源码或脚本逻辑，交付门禁为原则 IV 的 `pnpm format && pnpm run full-check`。
  - 原则 V：仓库内全部路径使用仓库相对路径，禁止本机绝对路径。
  - 原则 VII：`.dsh/skills/*/SKILL.md` 属于规范范围，命令片段保持简洁可读。

## Technical Decisions

### Decision 1: `release` skill 命令块路径基准

- **Decision**: 在 `.dsh/skills/release/SKILL.md` 的 `sh` 代码块中使用仓库根目录相对路径 `.dsh/skills/release/scripts/wait-ci-run.sh <run-id>` 与 `.dsh/skills/release/scripts/wait-npm-version.sh`，同步更新 `CHANGELOG.md` 第 8 行。
- **Rationale**: 与仓库内 `speckit-worktree-create`、`speckit-worktree-finish` 及 `real-device-test` 的 `sh` 命令块约定一致；命令在主工作区根目录执行时无需切换目录或人工改写，也避免了与仓库根目录 `scripts/` 混淆。
- **Alternatives considered**:
  - 维持 `./scripts/...` 并在文档中补充「先 `cd` 到 skill 目录或自行改写路径」：仍与其余 skill 的仓库根基准冲突，且易直接报错。
  - 将两个脚本迁回 `.specify/scripts/`：两脚本仅为 `release` skill 专用，保留在 `.dsh/skills/release/scripts/` 内聚性更好。
