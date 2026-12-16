# Quickstart: 流程途中的报告接收与分流

本功能只改文档与 skill，没有自动化测试。按下列场景手工验收，最后运行质量门禁。

## 前置

- 在 feature worktree 内：`worktrees/028-midflow-intake`。
- `pnpm i` 已完成。

## 场景 1：缺陷判定为实现不符合 spec

1. 在一个处于 `implement` 阶段的 feature 中提出：「配置页保存后不刷新，spec 里写了保存后应显示最新值」。
2. 期望 `issues.md` 新增一条 issue：判定「实现不符合 spec」，去向 `speckit-converge`，落点指向对应 FR 或任务编号，状态「已分流」。
3. 运行 `/speckit-converge`，期望追加的任务描述含该 issue 编号。

## 场景 2：缺陷判定为 spec 不符合预期

1. 提出：「保存后是否刷新 spec 没写清，我要的是刷新」。
2. 期望判定「spec 不符合预期」，执行 `/speckit-specify`。
3. 期望 `spec.md` 增加或修改对应需求，`Status` 回到 `Draft`，未涉及章节与审查记录保留。

## 场景 3：新需求

1. 提出：「再加一个导出功能」。
2. 期望判定「需求新增」，`spec.md` 追加用户故事与功能需求，`specs/` 下没有新增目录，也没有新分支。

## 场景 4：收尾门禁

1. 留一条状态为待处理的 issue，执行 `/speckit-worktree-finish`。
2. 期望流程停止并列出待处理编号。
3. 记录用户豁免后重试，期望 issue 写明豁免且收尾继续。

## 场景 5：改判与撤回

1. 把一条已分流的 issue 从「实现不符合 spec」改判为「需求新增」。
2. 期望编号不变，备注出现原判定与改判理由，状态回到待处理后再分流。
3. 撤回另一条 issue，期望状态为已撤回，备注有日期与理由。
4. 让 `implement` 运行到被撤回 issue 关联的任务，期望跳过该任务并在报告中列出编号，`tasks.md` 未被改写。

## 场景 6：质量门禁

```sh
pnpm format && pnpm check
```

期望通过。只改文档与 skill 时也必须运行。

## 预期失败信号

- `issues.md` 未创建，或编号重复、跳号。
- spec 就地更新后 `Status` 仍为 `Approved`。
- converge 报告 converged，而已知缺陷没有进入 `tasks.md`。
- 新需求产生了新的 spec 目录或分支。
