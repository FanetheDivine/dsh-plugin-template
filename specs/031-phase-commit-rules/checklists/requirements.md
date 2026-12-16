# Requirements Checklist: 阶段提交规则与中途变更的产物协同

**Purpose**: 检查规格是否完整、可验证、内部一致，能否直接支撑计划与任务生成
**Created**: 2026-12-17
**Feature**: [spec.md](../spec.md)

**Note**: 本清单由 `/speckit-specify` 初评，`/speckit-clarify` 与用户复审后更新。
**Review Ownership**: 本清单属于复审方。只有复审方判定条目满足时才标记 `[x]`。
**Marker Semantics**: `[x]` 表示需求质量条目已审查通过，不表示实现完成。

## 覆盖完整

- [x] CHK001 规格已声明变更类别（模板变更）
- [x] CHK002 规划文档 commit 与实施阶段 commit 的分离在用户故事与需求中完整覆盖（US1、FR-001 至 FR-003）
- [x] CHK003 已提交阶段冻结与未执行阶段更新覆盖 `speckit-plan` 与 `speckit-tasks`（US2、FR-004 至 FR-007）
- [x] CHK004 四种状态的废弃/回退任务均有明确处置规则（US3、FR-008 至 FR-011）
- [x] CHK005 中途变更导致的原始任务失效有落点记录与 implement 过滤要求（US4、FR-012）

## 可验证

- [x] CHK006 每条功能需求表述为可核验的流程或文档要求
- [x] CHK007 每条成功标准均可在当前仓库与会话内验证（含质量门禁与 manifest 哈希）

## 决策闭合

- [x] CHK008 规划文档 commit 的触发时机与粒度（D-001）已由用户确认并写入 FR-002
- [x] CHK009 实施阶段完成时 `tasks.md` 勾选更新的提交归属（D-002）已由用户确认并写入 FR-003
- [x] CHK010 重跑 `speckit-tasks` 时未执行旧阶段的处理方式（D-003）已由用户确认并写入 FR-006
- [x] CHK011 整阶段 `git revert` 的记录与同步方式（D-004）已由用户确认并写入 FR-009
- [x] CHK012 完整规格已通过用户审查并获得 `Approved` 或 `Waived`

## Notes

- 本清单在 `/speckit-clarify` 访谈与审查过程中增量更新。
