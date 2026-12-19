# Issues

| ID | Date | Summary | Classification | Route | Status | Notes |
| --- | --- | --- | --- | --- | --- | --- |
| I-001 | 2026-12-20 | Windows Git Bash 下 `gui-up.sh` 通过 `nohup ... &` 与 `/proc/$PID/winpid` 记录的 PID 未指向真实 `node` 子进程，导致 `gui-down.sh` 未能终止后台隔离 GUI 进程且运行目录残留锁句柄 | Implementation Gap | `/speckit-converge` | Resolved | 已改为通过 Node `child_process.spawn` 直接启动隔离 `@deepseek-ai/dsh` CLI 入口并记录真实 `child.pid`，`gui-down.sh` 用 `process.kill(pid, 0)` 校验退出；复验 6/6 通过且 `$RDT_RUN_ROOT` 立即删除成功 |
| I-002 | 2026-12-20 | 按 `AGENTS.md` 写作规范优化 `.specify/constitution.md`（去除 Sync Impact Report 变更过程注释、拆分长句与括号补充、改用肯定句与紧凑列表） | Implementation Gap | `/speckit-converge` | Resolved | 已逐条按写作规范重写 `.specify/constitution.md` 并通过门禁 |
