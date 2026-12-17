# Requirements Checklist: 精简 `.specify/` 外壳，沉淀自有开发工作流

**Purpose**: 检查规格是否完整、可验证、内部一致，能否直接支撑计划与任务生成
**Created**: 2026-12-17
**Feature**: [spec.md](../spec.md)

**Note**: 本清单由 `/speckit-specify` 初评，`/speckit-clarify` 与用户复审后更新。
**Review Ownership**: 本清单属于复审方。只有复审方判定条目满足时才标记 `[x]`。
**Marker Semantics**: `[x]` 表示需求质量条目已审查通过，不表示实现完成。

## 覆盖完整

- [x] CHK001 任务背景的四类问题各有需求覆盖：hook（FR-005、FR-010、FR-012）、上游脚本（FR-002、FR-006、FR-007）、账本与双份源（FR-002、FR-013）、提示词冗长（FR-005）
- [x] CHK002 保留资产与删除清单各有需求（FR-001、FR-002），两者合起来覆盖 `.specify/` 现有全部跟踪文件
- [x] CHK003 文档、测试与 `.gitignore` 的同步各有需求（FR-013 至 FR-016、FR-018）

## 可验证

- [x] CHK004 每条成功标准都能用一条命令或一次阅读判定
- [x] CHK005 每条功能需求写出可观察的结果
- [x] CHK010 I-001、I-002 对应的 FR-021、FR-022 与 SC-007 可验证（含 intake 说明节）

## 一致与边界

- [x] CHK006 分支名不合约定、不在 worktree 时的行为有结论（FR-011、Edge Cases）
- [x] CHK007 历史记录的排除范围在需求与成功标准中一致（SC-002）
- [x] CHK008 `src/` 不变的约束有对应成功标准（FR-017、SC-005）

## 决策闭合

- [x] CHK009 D-004 至 D-008 与默认假设已在 clarify 中确认，D-001 至 D-003 标注作废，`Open Decisions` 无遗留条目

## Notes

- 全部条目已通过。
