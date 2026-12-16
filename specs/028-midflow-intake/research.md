# Research: 流程途中的报告接收与分流

## 1. 记录载体与执行者

**Decision**: 本地 skill `speckit-intake` 维护 `specs/<NNN>-<name>/issues.md`，是唯一写入方。

**Rationale**: 记录与 spec、plan、tasks 同目录，收尾检查直接读；DSH 按目录加载 skill，无需注册文件；不引入 `specify` CLI 依赖。

**Alternatives Considered**:

- 上游 `bug` 扩展（`.specify/bugs/<slug>/`）：需 `specify extension add bug` 并按 dsh 重新渲染 skill，模板下游多一步手工安装。
- 只在 `AGENTS.md` 写规则：没有固定格式与状态维护，无法按编号追溯。

## 2. 就地更新 spec 需要补丁

**Finding**: 上游 `templates/commands/specify.md` 与本地 `.dsh/skills/speckit-specify/SKILL.md` 都只有「`mkdir -p` 目录 + 把模板写成 `spec.md`」一条路径，没有「文件已存在则增量更新」的分支。显式传 `SPECIFY_FEATURE_DIRECTORY` 能让目录指向当前 spec，正文仍会覆盖 `spec.md`。

**Decision**: 在该 skill 的建目录步骤加入就地更新分支：文件已存在时读取现有内容，只改受影响章节，状态置 `Draft`，保留其余章节与审查记录。

**Rationale**: 与上游差异最小，上游刷新后易合并。

**Risk**: 修改核心 skill 必须更新 `.specify/integrations/dsh.manifest.json` 中该 skill 的 SHA-256。

## 3. converge 的可达性

**Finding**: `speckit-converge` 只把 spec、plan、tasks 当作意图来源，读不到 `issues.md`。issue 若不能映射到需求或任务，converge 会报 converged，缺陷不会进任务清单。

**Decision**: 判定为「实现不符合 spec」时，issue 必须写出落点（受影响的 FR、SC、US-AC 或任务编号）；执行 converge 时把落点作为输入。落点写不出来时，判定退回「需求新增」或当场提问。

**Rationale**: 保证缺陷能进入 `tasks.md`，衔接实现阶段。

**Risk**: spec 文字含糊时映射失败，需要提问。

## 4. 触发点

**Decision**: `AGENTS.md` 开发流程节新增「流程途中收到报告」小节，只写触发条件与指向，判定规则与记录格式留在 skill。

**Alternatives Considered**: 写进每个阶段 skill。触发条件会在多份文档重复，引用的 skill 一改就漂移。

## 5. 门禁位置

**Decision**: 门禁只写进 `AGENTS.md` 开发流程表的「执行条件与要求」列，与现有步骤门禁同源；不改 `speckit-tasks` 与 `speckit-worktree-finish` 的正文。

**Alternatives Considered**: 改 `speckit-tasks` 与 `speckit-worktree-finish` 的正文。前者需同步 manifest 哈希，后者来自 worktree 扩展，改 `commands/` 后还要手工同步渲染结果。

## 6. 误判与撤回的处置

**Decision**: issue 原地改判，备注记录原判定与理由；`speckit-implement` 执行前读 issue 最终状态，跳过已撤回或改判为无需实现的任务并在报告中列出，`tasks.md` 不改写；已就地修改的 spec 由用户选择保留或再次经 `speckit-specify` 回退。

**Rationale**: `tasks.md` 归 `tasks` 与 `converge` 管理，`implement` 只读，避免两处写入打架；跳过而不是删除，保证已发生的动作可复盘。

**Alternatives Considered**: 改判另开 issue（一个现象占两个编号）；撤回删除行（丢失轨迹，违反 FR-013）。

## 7. 术语

**Decision**: 记录单位为 issue，字段为判定、去向、落点、状态；文件 `issues.md`，编号 `I-001`。与上游 `bug` 扩展的目录名、命令名不冲突。
