# Tasks: 精简 `.specify/` 外壳，沉淀自有开发工作流

**Input**: `specs/032-drop-specify-shell/` 中的 spec、plan、research、quickstart

**Tests**: 只更新现有脚本测试的路径，不新增测试文件。

每个阶段对应一个 commit。

## Phase 1: Setup（`.specify/` 打薄与脚本测试）

- [x] T001 用 `git mv` 移动 `.specify/memory/constitution.md` → `.specify/constitution.md`、`.specify/extensions/worktree/worktree-config.yml` → `.specify/worktree-config.yml`、`.specify/extensions/worktree/scripts/bash/*.sh` → `.specify/scripts/`
- [x] T002 用 `git rm` 删除 FR-002 列出的全部文件，包括 `.specify/scripts/bash/`、`extensions/`、`integrations/`、`workflows/`、`extensions.yml`、`init-options.json`、`integration.json`、`memory/.constitution-template.json` 与 `.specify/.gitignore`
- [x] T003 更新 `.specify/scripts/create-worktree.sh`：`CONFIG_FILE` 指向 `$SCRIPT_DIR/../worktree-config.yml`；base ref 校验改查 `.specify/scripts/create-worktree.sh` 并更新错误文案
- [x] T004 [P] 更新 `tests/worktree-extension.test.ts`：头注释、脚本路径 `.specify/scripts/<name>`、临时仓库复制 `.specify/scripts/` 与 `.specify/worktree-config.yml`、删除 `init-options.json`、创建后断言 `.specify/scripts/create-worktree.sh` 存在
- [x] T005 [P] 更新 `tests/sync-main.test.ts` 的头注释与 `SCRIPT` 路径
- [x] T006 [P] 更新 `.gitignore`：删除 `.specify/extensions/*/.specify-dev/` 与注释中的 Spec Kit 字样
- [x] T007 运行 `pnpm format && pnpm check`，确认两个脚本测试通过

## Phase 2: User Story 1 - 显式主流程入口 (P1)

**Goal**: 入口为 `speckit-worktree-create`，skill 不含 hook 文本。

**Independent Test**: quickstart 第 3、6 步。

- [x] T008 [P] [US1] 更新 `.dsh/skills/speckit-worktree-create/SKILL.md`：front matter 按 P-003；脚本路径改为 `.specify/scripts/`；删除 `before_specify` 文案；交接段改为切换到 `WORKTREE_PATH` 后执行 `/speckit-specify`
- [x] T009 [P] [US1] 更新 `.dsh/skills/speckit-worktree-finish/SKILL.md`：front matter 按 P-003；脚本路径改为 `.specify/scripts/`；宪章路径改为 `.specify/constitution.md`；删除 `after_implement` 文案
- [x] T010 [P] [US1] 重写 `.dsh/skills/speckit-specify/SKILL.md` 的定位与创建步骤：删除 hook 段、编号解析、`init-options.json` 与 `feature.json`；按 P-001 定位并要求在特性 worktree 中执行；直接读取 `.specify/templates/spec-template.md` 与 `checklist-template.md`；宪章路径改为 `.specify/constitution.md`；front matter 按 P-003
- [x] T011 [US1] 更新 `AGENTS.md`：主流程表步骤 1 为 `speckit-worktree-create`，其余顺延为 2–8，`speckit-intake` 保留无编号行；节首句入口改为 `speckit-worktree-create`；文档索引中 development.md 的说明改为「worktree 脚本维护」

## Phase 3: User Story 2 - 各 skill 直接定位与读取 (P1)

**Goal**: 其余 9 个 skill 不调用上游脚本、不含 hook 文本。

**Independent Test**: quickstart 第 2、3、7 步。

- [x] T012 [P] [US2] 更新 `.dsh/skills/speckit-clarify/SKILL.md` 与 `.dsh/skills/speckit-plan/SKILL.md`：删除 hook 段；按 P-001 定位；plan 缺失时复制 `.specify/templates/plan-template.md`（P-004）；宪章路径；front matter
- [x] T013 [P] [US2] 更新 `.dsh/skills/speckit-tasks/SKILL.md` 与 `.dsh/skills/speckit-implement/SKILL.md`：删除 hook 段与 Done When 钩子条目；按 P-001 定位并列出已有设计文档；直接读取 `.specify/templates/tasks-template.md`；implement 的 Completion Report 指向 `/speckit-worktree-finish`（P-006）；宪章路径；front matter
- [x] T014 [P] [US2] 更新 `.dsh/skills/speckit-analyze/SKILL.md`、`.dsh/skills/speckit-converge/SKILL.md` 与 `.dsh/skills/speckit-checklist/SKILL.md`：删除 hook 段；按 P-001 定位；checklist 直接读取 `.specify/templates/checklist-template.md`；宪章路径；front matter
- [x] T015 [P] [US2] 更新 `.dsh/skills/speckit-intake/SKILL.md` 与 `.dsh/skills/speckit-constitution/SKILL.md`：intake 按 P-001 定位；constitution 读写 `.specify/constitution.md`、直接读取 `.specify/templates/constitution-template.md`、删除 hook 段；front matter

## Phase 4: User Story 3 - 文档与变更记录 (P2)

**Goal**: 维护说明只描述一份自有资产。

**Independent Test**: quickstart 第 1、2 步。

- [x] T016 [US3] 更新 `docs/development.md`：宪章链接；Spec Kit 流程表加入步骤 1 并顺延；`base_ref` 说明；「维护 Spec Kit 核心流程」删除 manifest 哈希与补丁清单（P-005）；「维护 worktree 扩展」改为「维护 worktree 脚本」；文件地图
- [x] T017 [P] [US3] 更新 `docs/how-it-works.md`、`docs/known-risks.md`、`docs/template-conversion.md` 的宪章链接为 `../.specify/constitution.md`
- [x] T018 [P] [US3] 更新 `CHANGELOG.md`：`Unreleased` 中 3 处旧脚本路径改为 `.specify/scripts/`；`Changed` 增加本次条目

## Phase 5: Polish

- [x] T019 按 `quickstart.md` 第 1–4 步搜索与核对，修正遗漏
- [x] T020 运行 `pnpm format && pnpm full-check`，退出码为 0

## Phase 6: Intake I-001 与 I-002

**Goal**: 任意来源的问题先走 `speckit-intake`；`speckit-analyze` 只保留两条触发条件。

**Independent Test**: 阅读 `AGENTS.md` 主流程、说明节与 `speckit-intake` skill。

- [x] T021 [US4] 更新 `AGENTS.md`：intake 行覆盖任意来源；主流程表下新增 `## 关于 speckit-intake 的说明`，写明 `specs/<NNN>-<name>/issues.md` 与维护方；`speckit-analyze` 说明节删除后两条阈值
- [x] T022 [P] [US4] 更新 `.dsh/skills/speckit-intake/SKILL.md`：description 与 Workflow 覆盖用户、子代理汇报与自行发现
- [x] T023 [P] [US4] 更新 `docs/development.md` 流程表 intake 行覆盖任意来源
- [x] T024 [P] [US4] 更新 `CHANGELOG.md` 增加本次条目
- [x] T025 运行 `pnpm format && pnpm check`，并把 `issues.md` 中 I-001、I-002 标为 `Resolved`


## Dependencies

- Phase 1 先行：后续 skill 与文档引用的新路径由它产生。
- Phase 2、3、4 互不依赖，按顺序提交。
- Phase 5 最后。

## Implementation Strategy

- MVP：Phase 1 与 Phase 2，主流程入口与脚本即可工作。
- Phase 3 的 [P] 任务交给子代理并行。
