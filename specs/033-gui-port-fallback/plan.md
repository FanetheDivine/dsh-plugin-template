# 实现计划：GUI 端口占用时的系统分配回退

**分支**：`fix/033-gui-port-fallback` | **日期**：2026-12-18 | **规格**：[spec.md](./spec.md)

**输入**：`specs/033-gui-port-fallback/spec.md`

**状态**：Approved

## 待确认决策

无。

## 澄清记录

### 2026-12-18 会话

- [D-001] 问：指定端口与系统分配的优先级？ -> 答：指定端口空闲时优先使用，占用时回退系统分配。
- [D-002] 问：端口被占用时是否终止占用进程？ -> 答：不终止，GUI 改用系统分配端口。
- [D-003] 问：实际端口如何传给后续步骤？ -> 答：导出为 `RDT_GUI_PORT`，`RDT_GUI_URL` 使用实际端口。

## 审查记录

- 2026-12-18 | 决策：批准 | 范围：当前完整计划 | 未决项：无 | 风险：旧版宿主日志无访问地址且以 `--port 0` 启动时无法确定端口，脚本将失败并提示日志

## 摘要

`gui-up.sh` 不再终止占用目标端口的进程。目标端口空闲时沿用原端口；被占用时以 `--port 0` 启动，由宿主分配空闲端口。脚本从 `gui-run.log` 中的访问地址解析实际端口，导出为 `RDT_GUI_PORT` 并据此生成 `RDT_GUI_URL`。同步更新 `real-device-test` skill 说明，并用 PATH 桩新增 `gui-up.sh` 行为测试。

## 技术背景

**语言与版本**：skill 脚本为 Bash；测试为 TypeScript + vitest。

**主要依赖**：Git Bash 的 `cygpath`、`netstat`；宿主 `dsh --port` 支持 `0` 由系统分配端口（`run-test.mjs` 已使用）。

**存储**：profile 目录下的 `gui-run.log`。

**测试**：仓库门禁 `pnpm format && pnpm check`；新增 `tests/gui-up.test.ts` 以桩命令 `dsh`、`netstat`、`cygpath` 运行脚本，不依赖真实宿主。

**目标平台**：Windows + Git Bash 为脚本目标环境；测试在 Windows 与 Linux CI 均可运行，桩脚本用 POSIX sh。

**项目类型**：DSH 插件模板，含实机测试 skill 与脚本。

**约束**：不改动插件源码与发布内容；占用检测沿用 `netstat -ano` 输出匹配；不删除清理阶段终止 GUI 进程的说明。

**规模**：改动 `gui-up.sh`、`SKILL.md`，新增一个测试文件。

## 宪法检查

*门禁：研究前通过；设计完成后再次核对。*

| 原则 | 结论 | 依据 |
| --- | --- | --- |
| I 宿主依赖版本 | 通过 | 不新增或升级 `@deepseek-ai/*` 依赖 |
| II 测试同步 | 通过 | 新增 `tests/gui-up.test.ts` 验证端口回退与实际端口导出 |
| III 文档结构 | 通过 | 端口行为与 `RDT_GUI_PORT` 归属 `real-device-test` skill；不复制到其它文档 |
| IV 质量门禁 | 通过 | 提交前运行 `pnpm format && pnpm check` |
| V 公开引用 | 通过 | 测试与文档只使用临时目录、回环地址与仓库内路径 |
| VI 前端 UI 风格 | 通过 | 不涉及前端 UI |

结论：逐条通过，无复杂度追踪项。

## 实现方案

### 1. 启动脚本

`.dsh/skills/real-device-test/scripts/gui-up.sh`：

1. 删除按端口查找并 `taskkill` 占用进程的两行。
2. 期望端口非 `0` 且 `netstat -ano` 显示该端口处于 `LISTENING` 时，将启动端口改为 `0`。
3. 启动后从 `gui-run.log` 的 `http://127.0.0.1:<端口>` 地址解析实际端口：
   - 地址存在时取地址中的端口。
   - 地址缺失且期望端口非 `0` 时取期望端口并拼接旧版宿主的访问地址。
   - 无法确定实际端口或地址与 token 都缺失时，打印日志路径并以非零码退出。
4. 导出实际端口为 `RDT_GUI_PORT`，`RDT_GUI_URL` 与实际端口一致。
5. 更新脚本顶部注释说明占用回退行为。

### 2. skill 文档

1. `SKILL.md` 环境变量表：`RDT_GUI_PORT` 说明改为「指定期望端口，默认 `3210`；被占用时由系统分配，实际端口以导出的值为准」。
2. 阶段 3 说明端口占用时 GUI 使用系统分配端口。
3. 阶段 2 迭代与阶段 5 清理中按 GUI 端口找进程号时使用导出的 `RDT_GUI_PORT`。

### 3. 测试

新增 `tests/gui-up.test.ts`：

1. 在临时目录创建 profile 与桩命令目录，把桩目录放在 `PATH` 首位。
2. 桩 `dsh` 记录参数并写 `gui-run.log`；`--port 0` 时模拟系统分配的端口。
3. 覆盖场景：
   - 端口空闲：使用期望端口，导出该端口。
   - 端口占用：传入 `--port 0`，导出系统分配端口，脚本不调用 `taskkill`（桩 `taskkill` 记录调用）。
   - 未指定端口：依次取 `RDT_GUI_PORT`，再取 `3210`。
   - 日志缺少地址与 token：脚本非零退出。

### 4. 变更记录

`CHANGELOG.md` 在推送前补一条。

## 验证

1. `pnpm format && pnpm check`。
2. 检查 `tests/gui-up.test.ts` 全部通过。
3. 需要实机确认时，先占用 3210 再执行 `gui-up.sh`，确认占用进程存活且导出的 `RDT_GUI_PORT` 为新端口。

## 项目结构

### 文档（本功能）

```text
specs/033-gui-port-fallback/
├── plan.md
├── research.md
├── quickstart.md
└── tasks.md
```

### 仓库文件

```text
.dsh/skills/real-device-test/
├── SKILL.md
└── scripts/
    └── gui-up.sh
tests/
└── gui-up.test.ts
CHANGELOG.md
```

**结构决策**：沿用现有 skill 目录与 `tests/` 顶层测试布局。

## 复杂度追踪

无宪法偏离。
