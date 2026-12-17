# Research: 精简 `.specify/` 外壳

## R-001 上游脚本的实际作用

- Decision: 用 skill 内联步骤替代 `check-prerequisites.sh`、`setup-plan.sh`、`setup-tasks.sh`、`resolve-template.sh`。
- Rationale: 这些脚本只做三件事：由分支或 `feature.json` 推出 feature 目录、列出已有文档、读取模板。`common.sh` 的模板解析栈面向 preset 与 override，本仓库不使用。
- Alternatives Considered: 保留精简版 `common.sh`。仍需在 Windows 上运行 bash，收益小。

## R-002 worktree 脚本的路径依赖

- Decision: 只改 `create-worktree.sh` 的两处：`CONFIG_FILE` 改为 `$SCRIPT_DIR/../worktree-config.yml`；base ref 校验改查 `.specify/scripts/create-worktree.sh`。
- Rationale: 其余脚本只通过 `$SCRIPT_DIR/spec-number-lib.sh` 互相引用，同目录移动后无需改动。
- Alternatives Considered: 校验 `.specify/constitution.md`。宪章存在不代表脚本可用。

## R-003 测试对布局的依赖

- Decision: `worktree-extension.test.ts` 把 `.specify/scripts/` 与 `.specify/worktree-config.yml` 复制进临时仓库，不再写 `init-options.json`；`sync-main.test.ts` 只改 `SCRIPT` 路径。
- Rationale: 临时仓库需要满足新的 base ref 校验，且脚本从相对路径 `.specify/scripts/<name>` 运行。

## R-004 skill 中的 hook 文本

- Decision: 删除 `Pre-Execution Checks`、`Mandatory Post-Execution Hooks`、编号步骤中的 `Check for extension hooks` 段，以及 Done When 中的钩子条目。
- Rationale: DSH 没有 hook 运行时；`before_specify` 的建 worktree 改为主流程步骤 1，`after_implement` 的收尾已在主流程步骤 8。
