<!-- 本文件只由 speckit-intake 维护，其他命令只读。 -->

| ID | Date | Phase | Observed | Expected | Classification | Route | Target | Status | Notes | Artifacts |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| I-001 | 2026-12-17 | Implement | subagent 审查汇报了 7 处问题，未先按主流程执行 speckit-intake；`AGENTS.md` 主流程对 `speckit-intake` 的触发描述只覆盖用户直接提出的报告 | 任意来源的缺陷、新需求与需求更正都先进入 `speckit-intake`，包括用户、子代理汇报与 Agent 自行发现 | Spec Mismatch | /speckit-specify | FR-021 | Resolved | 2026-12-17 初次记录；Phase 6 T021–T023 已完成 | `AGENTS.md` |
| I-002 | 2026-12-17 | Implement | `AGENTS.md` 的 `speckit-analyze` 触发条件含「用户提出 issue 达到 3 次」与「`issues.md` 中 issue 总数大于 10」；前者只写用户提出，后者阈值不合适 | 只保留前两条触发条件（用户要求、变更范围广）；删除 issue 次数与 `issues.md` 总数阈值；如保留 issue 计数则子代理汇报与自行发现也计入 | New Requirement | /speckit-specify | FR-022 | Resolved | 2026-12-17 初次记录；Phase 6 T021、T024 已完成 | `AGENTS.md` |
