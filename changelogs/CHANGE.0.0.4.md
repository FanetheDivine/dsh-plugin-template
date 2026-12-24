# Changelog

## [0.0.4] - 2026-12-24

## Unreleased

### Changed

- `pnpm build` 与 `pnpm dev` 为 `tsdown` 传入 `--logLevel warn`，抑制正常构建与热重建的 info 级冗余输出，保留警告与错误
- 新增 `.dsh/skills/release/scripts/wait-npm-version.sh` 轮询 npm 上的包版本直到与 `package.json` 一致；`wait-ci-run.sh` 移入 `.dsh/skills/release/scripts/`，`release` skill 统一使用仓库根相对路径 `.dsh/skills/release/scripts/` 调用两个脚本
- 补齐 Spec Kit skill 安全护栏与研究产物约定：`speckit-worktree-finish` 增加主工作区拦截、deliver 模式禁止强删与重启交付复用已有 PR；8 个依赖特性分支的 skill 统一校验分支格式并拦截缺失前置产物；`speckit-implement` 补读 `spec.md`、落实分阶段 commit 并禁止提交环境变量文件与密钥等敏感凭证；新增 `.specify/templates/research-template.md` 统一两阶段 `research.md` 结构，并在 `speckit-specify` 与 `speckit-plan` 中要求外部缓存遵循宪章原则 V；`AGENTS.md` 步骤提交规则限定为产生文件变更的步骤
- 升级项目宪章至 v3.0.0：重定义原则 II（五项测试原则）、原则 IV 交付门禁统一为 `pnpm format && pnpm run full-check`、新增原则 VII（脚本输出克制）并在 Governance 补充 Spec 阶段测试门禁表，同步更新模板、技能与文档
- 重构测试套件：移除 7 个非插件脚本、静态元数据、前端伪渲染与产物模拟测试文件，精简 `tests/helpers.ts` 与 `tests/support/primitives.ts`，由 `tsdown.config.ts` 与 `package.json` `exports` 单一事实源派生全量构建产物并回归 `package-pack`，`dependency-versions.test.ts` 改用 `yaml` 解析
- 重构 `.dsh/skills/real-device-test/` 强制四重隔离（同版本独立 `@deepseek-ai/dsh`、独立 `DSH_HOME`、独立 profile 与独立非仓库 `test-workspace`），新增 `gui-down.sh`、补强浏览器控制台零报错断言并修复 `run-test.mjs` 异常分支重复执行缺陷
- 调整 `package.json` 的 `release` 脚本顺序为先 `pnpm format && pnpm run full-check` 再 `npm version patch`
- 精简全部 `speckit-*` skill，删除 `speckit-checklist`、`checklist-template.md` 与 `checklists/requirements.md`；将 `speckit-clarify` 改造为通用提问规则（提问前查本地并带行号引用上下文，不限题数与轮次，禁止条件依赖问题，选择题先选项表后推荐），由 `speckit-specify` 与 `speckit-plan` 引用；`speckit-specify` 新增 `research.md` 探索与 `references/` 外部文档/UI 缓存；主流程精简为 7 步，检查点设在 `specify`、`plan` 与 `implement` 完成后，同步更新 `AGENTS.md`、`docs/development.md`、`docs/template-conversion.md` 与 `plan-template.md`
- 9 个核心 Spec Kit skill 与 5 个产物模板对齐官方 Spec Kit `1.5.2.dev0` 主流程（含 `tasks` / `analyze` 的 `data-model.md` 受约束字段引用与漂移检测及 `plan-template.md` 相对链接），保留去 CLI 外壳、去 hooks 与按分支定位的本地形态；人工检查点收敛为 `speckit-clarify` 完成后与 `speckit-implement` 完成后两处；`speckit-intake` 精简为纯记录与分流 skill 并从其余 11 个 skill 中解耦；同步精简 `AGENTS.md` 与 `docs/development.md`
- 实机测试 `gui-up.sh` 在期望端口被占用时不再终止占用进程，改为由系统分配空闲端口并从启动日志导出实际端口为 `RDT_GUI_PORT`；新增 `tests/gui-up.test.ts`，同步 `real-device-test` skill 的端口说明
- `AGENTS.md` 主流程新增「关于 `speckit-intake` 的说明」，intake 触发覆盖用户、子代理汇报与自行发现并说明 `issues.md`；`speckit-analyze` 触发条件删除 issue 次数与 `issues.md` 总数阈值，只保留用户要求与变更范围广两条
- 精简 `.specify/`：只保留宪章、5 个产物模板、6 个 worktree 脚本与 `worktree-config.yml`，布局改为 `constitution.md`、`worktree-config.yml`、`templates/`、`scripts/`；删除 hook 配置、上游 bash 脚本、integration 清单、workflow 与 `init-options.json`
- `.dsh/skills/speckit-*` 删除 extension hook 检查段，改由当前分支定位 `specs/<NNN>-<name>/` 并直接读取模板与宪章；`speckit-specify` 要求在特性 worktree 中执行
- `AGENTS.md` 主流程以 `speckit-worktree-create` 为步骤 1，原步骤顺延为 2–8
- 明确规划文档与实施阶段的提交分离规则：规划与跟踪文档在 spec 审查通过、plan/tasks 就绪与中途 intake 更新三处门禁节点形成独立 commit；实施阶段每阶段对应一个 commit（含本阶段 `tasks.md` 的 `[X]` 勾选）
- `speckit-plan`、`speckit-tasks`、`speckit-implement` 与 `speckit-intake` 协同中途变更：已提交阶段冻结，未执行旧阶段可更新且任务 ID 单调递增，明确废弃或回退任务的四级处置规则
- 重写 `speckit-intake` 为英文并统一 `issues.md` 英文分类与状态枚举（`Open`/`Routed`/`Resolved`/`Waived`/`Withdrawn`）；精简 `AGENTS.md` 开发流程并把 `Open` issue 门禁、任务废弃回退与 `[P]` 子代理并行规则下沉到对应 skill，明确 `speckit-analyze` 触发阈值
- 宪章升到 v2.2.0：新增原则 VI（前端 UI 风格），要求涉及前端 UI 的变更符合 DSH 原生视觉与交互风格，优先在原有组件上微调并引用 DSH 自带前端组件与 CSS，偏离时在 Complexity Tracking 记录；`docs/development.md` 的「前端构建」增加原则 VI 链接
- 新增 `/speckit-intake`：把流程途中提出的缺陷与新需求记为 `issues.md` 中的 issue，缺陷按「实现不符合 spec」与「spec 不符合预期」分流，并支持改判、撤回与豁免
- `speckit-specify` 支持就地更新已有 spec，只改受影响章节并保留审查记录
- `AGENTS.md` 增加流程途中报告的触发条件，以及在任务生成、实现与收尾三处的 issue 门禁
- `demo_echo` 的参数声明改为手写普通 JSON 常量，`parameters` 经 `as const satisfies` 受 zod 推出的类型约束；新增 `tests/tool-schema.test.ts` 与 `tests/support/lossless-json.ts` 校验全部工具声明的无损 JSON 与手写声明和 zod 投影的一致性
- `docs/how-it-works.md` 增加工具参数声明小节：`parameters` MUST 是宿主可克隆的无损 JSON，`z.toJSONSchema` 的输出因不可枚举且不可删除的 `~standard` 键暂不可用
- `docs/development.md` 新增「依赖升级」小节：核对宿主能否直接接受 zod 输出，以及接受后的简化步骤
- `@deepseek-ai/dsh-*` 依赖升级到 `0.2.2-rc.5`
- `README.md` 面向插件用户，只写简介与功能列表，开头带 npm 版本徽标
- 宪章升到 v2.1.0：文档分为用户文档与技术文档，`README.md` 为唯一用户文档，不计入单一归属；原则 III 增加 README 规则
- 模板转化的发布设置增加一步：把 `package.json` 的 `repository` 设为新插件的仓库 URL
- `/speckit-worktree-finish` 放弃模式关闭分支的 open PR 并删除远程分支；gh 不可用或无 PR 时跳过，PR 或远程步骤失败时保留本地清理结果并以 5 退出
- Spec Kit 主流程在探索后按依赖分批访谈，规格与计划经用户批准或豁免后推进，任务与实现复核未决项
- 实机测试驱动按插件页的 `data-plugin-package` 与元数据标题定位插件，配置保存改为轮询补丁文件
- 实机测试改为链接安装并启用 HMR：构建后同一 GUI 实例自动替换插件，前后端都无需刷新或重启，每轮结束删除 profile
- 前端入口不再声明必需服务，`locale`、`slots`、`configForms` 按功能用 `ctx.inject` 分组加载，缺失时跳过对应功能
- `pnpm check` 的 lint 只报告 error 级诊断，`test:code` 换用 `minimal` reporter 并隐藏通过用例的日志
- `pnpm build` 的 `test:dist` 换用 `minimal` reporter 并隐藏通过用例的日志
- 宪章升到 v2.0.0，只保留宿主依赖版本、测试同步、文档结构、质量门禁、公开引用五条原则：
  - 原则 I 宿主依赖版本：全部 `@deepseek-ai/*` 依赖以同版本 `@deepseek-ai/dsh` 为准，`dsh-*` 锁定同一确切版本并列入 `minimumReleaseAgeExclude`
  - 宿主契约、依赖归属、严格配置移入 `docs/how-it-works.md`，国际化约束移入 `docs/i18n.md`
- `AGENTS.md` 新增模板说明节，链接模板转化文档
- `AGENTS.md` 主工作区节：主工作区位于 `main` 且干净，允许 `git fetch`、`git pull` 与可恢复的操作，任何变更在 worktree 中进行
- `/speckit-worktree-create` 在创建 worktree 前、`/speckit-worktree-finish` 在交付或放弃的清理前，把主工作区 `main` 快进到 `origin/main`
- `/speckit-worktree-create` 创建 spec 时同步远程全部分支并推送占号分支，同号时按分支名自动改号；`/speckit-worktree-finish` 在推送与 PR 前校验编号唯一
- `publish` job 改用 Node 24 自带的 npm，删除 `npm install -g npm@latest` 步骤
- `docs/development.md` 增加前端 UI 链接规则：`a` 标签的 `href` 使用完整 URL，相对链接在 Desktop 中打不开目标
- `/speckit-worktree-finish` 的 CI 等待改为 15 秒一次；合并等待前 5 分钟每 10 秒轮询，之后每 30 秒
- `/speckit-worktree-finish` 检测到合并后先切主工作区、运行 `sync-main.sh --prepare` 同步 `main`，再删除 worktree 与分支；放弃模式同样先同步
- `sync-main.sh --prepare` 先 stash 未提交变更、切回 `main`、把未推送提交保存在 `wip/...` 分支，再快进 `main`

### Fixed

- 包内容测试解析 `npm pack --json` 的两种形状：npm 11 的数组与 npm 12 的以包名为键的对象

### Added

- `.specify/scripts/wait-pr-checks.sh`、`wait-pr-merge.sh`：非 TTY 安全的克制输出轮询脚本，替代 `gh pr checks --watch` 与 `gh run watch`
- `.dsh/skills/real-device-test/scripts/gui-down.sh`：按 `gui.pid` 精确停止隔离实机 GUI 进程树
- `docs/template-conversion.md`：变更类别、模板变更要求与模板转化步骤
- `tests/dependency-versions.test.ts`：回归 `dsh-*` 依赖版本一致与 `minimumReleaseAgeExclude` 条目
- `.specify/scripts/sync-main.sh`：检查主工作区并快进 `main` 到 `origin/main`
- `tests/sync-main.test.ts`：覆盖 `sync-main.sh` 的同步与拒绝场景
- `sync-main.sh --prepare`：交付与放弃前整理主工作区，`tests/sync-main.test.ts` 覆盖分支切换、stash、临时分支与 detached HEAD
- `.specify/scripts/spec-number-lib.sh`：spec 编号解析与同号分支匹配
- `.specify/scripts/check-spec-number.sh`：交付前的编号唯一性校验
- `tests/worktree-extension.test.ts`：占号、自动改号、远程分支同步与交付前校验用例
- `tests/support/pack-report.ts`：把 `npm pack --json` 的报告归一为文件路径列表
- `tests/pack-report.test.ts`：覆盖打包报告的数组与对象形状、缺 `files` 与非法形状
