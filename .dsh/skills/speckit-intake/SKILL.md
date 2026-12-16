---
name: speckit-intake
description: 把用户提出的缺陷与新需求记为 issue，判定后分流到 speckit-converge 或 speckit-specify。流程途中收到报告、需要改判或撤回时使用。
compatibility: Requires spec-kit project structure with .specify/ directory
metadata:
  author: dsh-plugin-template
  source: local
---

# Issue Intake

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Prerequisite

Run `.specify/scripts/bash/check-prerequisites.sh --json --paths-only` from the repository root and take `FEATURE_DIR`. The record file is `FEATURE_DIR/issues.md`.

## Steps

1. **拆分**：把用户的消息拆成缺陷与新需求。一条消息含两类时拆成两条 issue，各占一个编号。
2. **记录**：先写 `FEATURE_DIR/issues.md`，再改代码或 spec。
   - 文件不存在时创建，首行写明本文件由 `speckit-intake` 维护，其他命令只读。
   - 表格列：编号、日期、来源阶段、现象、期望、判定、去向、落点、状态、备注、关联产物。
   - 编号取现有最大值加一，三位补零，形如 `I-001`，只增不减。
   - 同一现象与同一落点重复上报时合并到既有 issue，更新日期，保留编号。
   - 正文只写仓库内相对路径与公网 URL。
3. **判定**：取一个值。
   - 实现不符合 spec：行为与 spec 文字不一致。
   - spec 不符合预期：行为与 spec 一致，用户认为 spec 本身不符合需求。
   - 需求新增：spec 未提及该能力。
   - 范围外：报告与当前 feature 无关。
   - 缺陷只在「实现不符合 spec」与「spec 不符合预期」之间取值。
   - 判不出来时记「待确认」，向用户提问一次。
4. **落点**：写受影响的 FR、SC、US-AC 或任务编号。报告导致 `tasks.md` 中尚未执行的原始任务失效时，落点 MUST 包含受影响的原始任务编号。落点写不出来时回到第 3 步重新判定。
5. **分流**：按判定执行对应命令，把 issue 编号与落点作为输入。
   - 实现不符合 spec：执行 `speckit-converge`，追加任务的描述 MUST 引用 issue 编号。
   - spec 不符合预期：执行 `speckit-specify` 修改既有需求与场景，落点写受影响的章节与需求编号；更新后依次经过 clarify、plan、tasks。
   - 需求新增：执行 `speckit-specify` 在当前 spec 追加用户故事与功能需求，不新建 spec 目录或分支；更新后依次经过 clarify、plan、tasks。
   - 两条 specify 路线分开：改既有需求用「spec 不符合预期」，追加需求用「需求新增」。判定与写法对不上时先改判定。
   - 范围外：记录归属与处理意向，排期由用户当次决定。
6. **状态**：记录后为「待处理」，分流后为「已分流」，任务完成或规格审查通过后为「已解决」。
7. **改判**：编号不变，重写判定与去向，备注追加「<日期> 改判：原判定 → 新判定，理由」，状态回到「待处理」后重新分流。
8. **撤回**：状态改为「已撤回」，备注写日期与理由，保留原行。
9. **已改的 spec**：由用户选择「保留」或「回退」。回退时再次执行 `speckit-specify`，选择与结果写入备注。
10. **整阶段回退留痕**：仅当已提交阶段整体作废且无后续依赖并执行 `git revert --no-commit <sha>` 时，确认保留 `tasks.md` 原已完成阶段勾选与 `issues.md`、`spec.md` 记录后提交独立回退 commit，并在对应 issue 的备注与关联产物中记下原 commit 与回退 commit。
11. **写入边界**：本 skill 是 `issues.md` 的唯一写入方，其他命令只读。写入落在路由之前，路由失败或用户暂缓时状态停在「待处理」。

## 豁免

用户豁免某条 issue 时，状态改为「已豁免」，备注写日期与理由。

## 收尾核对

被要求核对时，输出待处理 issue 的编号、判定与落点。

## Output

报告新增或更新的 issue 编号、判定与去向。
