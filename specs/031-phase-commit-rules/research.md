# Research: 阶段提交规则与中途变更的产物协同

## 1. 现有流程冲突盘点

- **Decision**: 在 `speckit-plan`、`speckit-tasks`、`speckit-implement` 增加最小化本地补丁，并在 `AGENTS.md` 统一收口提交边界与任务四级处置规则。
- **Rationale**:
  - `speckit-converge` 已具备 `APPEND-ONLY, NEVER REWRITE` 约束，每次仅在末尾追加 `## Phase N: Convergence`，与「每实施阶段一个 commit」天然一致。
  - `speckit-specify` 已具备本地补丁，在 `spec.md` 已存在时就地更新受影响章节并保留 `Review Record`。
  - `setup-plan.sh` 会在 `plan.md` 已存在时跳过模板复制，但 `speckit-plan/SKILL.md` 未明确告知 Agent 就地增量更新。
  - `speckit-tasks/SKILL.md` 仍按模板生成完整 `tasks.md`，中途重跑会重写已提交阶段编号或向旧阶段插任务，直接破坏阶段与 commit 的 1:1 映射。
  - `speckit-implement/SKILL.md` 仅要求逐阶段执行并打 `[X]`，未读取 `issues.md` 过滤失效的原始/追加任务，也未把阶段 commit 包含 `[X]` 勾选的约定落到执行规则里。
- **Alternatives Considered**:
  - 仅修改 `AGENTS.md` 而不补丁 skill：被否决，因为每次调用 skill 时 Agent 会直接遵循对应 `SKILL.md` 的显式指令，若 `speckit-tasks` 仍要求整份重写，会与 `AGENTS.md` 发生指令冲突。
  - 把规划文档合并进实施阶段 commit：被用户明确否决（要求规划文档独立 commit），且混入规划文档会导致代码回退时误伤 `spec.md` 与 `issues.md`。

## 2. 整阶段 `git revert` 与 `[X]` 勾选的交互

- **Decision**: 实施阶段 commit 包含本阶段代码产出与 `tasks.md` 的 `[X]` 勾选；整阶段回退时 MUST 使用 `git revert --no-commit <sha>`，先恢复 `tasks.md` 原已完成阶段的 `[X]` 历史记录以及任何 `issues.md`/`spec.md` 记录，再提交独立回退 commit。
- **Rationale**: 若直接运行 `git revert <sha>`，Git 会同时撤销 `tasks.md` 中的 `[X]` 勾选，与 D-004「`tasks.md` 原已完成阶段保留历史记录」矛盾。使用 `--no-commit` 既保留了 Git 原生 revert 语义，又确保文档与任务历史完整。
- **Alternatives Considered**:
  - 将 `[X]` 勾选拆成独立规划 commit：被 D-002 否决，因为会让每个实施阶段产生两个 commit，破坏 1:1 映射。

## 3. 核心 skill 补丁与 manifest 维护

- **Decision**: 仅对 `speckit-plan`、`speckit-tasks`、`speckit-implement` 三个受管核心 skill 施加最小局部补丁，保留 front matter，用 `sha256sum` 更新 `.specify/integrations/dsh.manifest.json`，并在 `docs/development.md` 登记全部 4 处本地补丁（含既有 `speckit-specify`）。
- **Rationale**: 遵循 `docs/development.md` 的「维护 Spec Kit 核心流程」约定，降低上游 Spec Kit 刷新时的合并成本。
- **Alternatives Considered**:
  - 修改 `.specify/templates/` 模板文件：无需修改，现有模板已满足结构需求，避免额外维护 `.specify/integrations/speckit.manifest.json`。
