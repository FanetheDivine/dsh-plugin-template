# Implementation Plan: 模板测试体系、实机隔离与工作流脚本优化

**Branch**: `refactor/036-tests-and-scripts` | **Date**: 2026-12-20 | **Spec**: [spec.md](./spec.md)

## Summary

参考 `dsh-plugin-practical-tool-bundle` PR #59 重构模板项目的测试体系与四重隔离实机测试，新增 `.specify/scripts/` 克制输出轮询脚本以彻底消除非 TTY 刷屏输出，修复 `release` 脚本执行顺序，并将 `.specify/constitution.md` 升级至 v3.0.0（重构原则 II、升级原则 IV、新增原则 VII「脚本输出克制」、补充 Governance Spec 阶段测试门禁表），同步更新模板、技能与文档。

## Technical Context

**Language/Version**: TypeScript 6.0 / Node.js >= 24.9 / Bash（`.specify/scripts/` 与 `.dsh/skills/real-device-test/scripts/`）

**Primary Dependencies**: Vitest 4.1（纯 Node 环境，零 DOM 模拟库）、Playwright 1.65（实机浏览器端到端）、`yaml` ^2.9.1、`@deepseek-ai/dsh-*` `0.2.2-rc.5`、`gh` CLI

**Storage**: 单元测试使用按用例隔离的临时目录并在 `afterEach` 清理；实机测试使用隔离临时 `DSH_HOME` 与独立 `test-workspace`

**Testing**:
- `pnpm test:code`：纯 Node 函数输入输出与边界单元测试 + `dependency-versions.test.ts`
- `pnpm test:dist`：`package-pack.test.ts` + 单一事实源派生的 `dist-freshness.ts`
- `.dsh/skills/real-device-test/`：四重隔离同版本 `@deepseek-ai/dsh` 端到端实机验证
- 非 TTY 轮询脚本验证：以模拟 `WORKTREE_GH` 桩脚本验证 `wait-pr-checks.sh`、`wait-pr-merge.sh`、`wait-ci-run.sh` 的输出契约与退出码

**Target Platform**: 跨平台（Windows Git Bash / Linux / macOS），单元测试零平台与宿主机环境假设

**Project Type**: DSH 插件模板（单宿主入口 `dist/index.mjs` + 单浏览器入口 `dist/client.js`）

**Performance Goals**: 移除 shell 子进程测试与 React 静态渲染后，`pnpm test:code` 迅速且确定性执行；轮询脚本在未变化周期内 0 行输出

**Constraints**:
- 变更类别为「模板变更」：保持 `demo_echo` 示例、前端示例行、配置页与 `README.md` 完整可用
- 不升级 `@deepseek-ai/dsh-*` 锁定版本（保持 `0.2.2-rc.5`）
- 不引入任何 DOM/浏览器模拟依赖
- 实机测试强制四重隔离：同版本独立 `@deepseek-ai/dsh`、独立 `DSH_HOME`、独立 profile 与独立样本 `test-workspace`、禁止触碰 `~/.dsh` 与项目仓库/worktree

**Scale/Scope**: 删除 7 个低价值/非插件/伪渲染测试文件，强化 6 个核心单测与 3 个测试支持文件，新增 3 个轮询脚本与 1 个 `gui-down.sh`，重构 6 个实机脚本，更新宪章、模板、技能与 5 份文档

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| 原则 / 条款 | Phase 0 前核查 | Phase 1 设计后复核 | 说明 |
| --- | --- | --- | --- |
| I. 宿主依赖版本 | PASS | PASS | 保持全部 `@deepseek-ai/dsh-*` 为 `0.2.2-rc.5`；新增 `yaml` 为非 `@deepseek-ai/*` devDependency；`dependency-versions.test.ts` 升级为标准 YAML 解析巩固本原则 |
| II.1 只测试插件行为（现行 2.2.0 → 升级为 3.0.0） | DEVIATION（见 Complexity Tracking） | DEVIATION（见 Complexity Tracking） | 移除 7 个非插件脚本/静态文本/前端伪渲染测试，仅保留插件逻辑单测与最小发布防线，同步修订宪章 |
| II.2 函数单测聚焦输入输出与边界 | PASS | PASS | 补强 `plugin`、`config-form`、`tool-schema`、`pack-report`、`dist-freshness` 边界输入与异常路径，零 `renderToStaticMarkup` 与假前端 `ctx` |
| II.3 零环境假设 | PASS | PASS | 纯 Node 确定性运行，临时目录在 `afterEach` 清理，`vitest.config.ts` 启用 `clearMocks`/`restoreMocks` |
| II.4 前端与前后端通信实机验证 | PASS | PASS | 重构 `.dsh/skills/real-device-test/` 满足四项硬性隔离约束并跑通模板端到端验证 |
| II.5 发布内容回归与宿主升级提醒 | PASS | PASS | `package-pack.test.ts` 与 `dist-freshness.ts` 从 `tsdown.config.ts` 与 `package.json` `exports` 派生全量产物清单 |
| III. 文档结构 | PASS | PASS | 按 `data-model.md` 单一归属映射同步更新，技术文档间仅用链接引用，不互复述；交付前更新 `CHANGELOG.md` |
| IV. 质量门禁 | PASS | PASS | 实施交付前执行 `pnpm format && pnpm run full-check`；同步将原则 IV 交付门禁升级为 `full-check` |
| V. 公开引用 | PASS | PASS | 所有脚本、文档、宪章与 spec 仅使用公网 URL、仓库相对路径、占位符路径或 `127.0.0.1:<port>` |
| VI. 前端 UI 风格 | N/A | N/A | 本次不修改插件前端 UI 视觉或交互实现 |
| VII. 脚本输出克制（本次新增） | PASS | PASS | 新增 `wait-pr-checks.sh`、`wait-pr-merge.sh`、`wait-ci-run.sh` 与改造后 `setup-env.sh` 均遵守三点克制输出契约 |

## Project Structure

### Documentation (this feature)

```text
specs/036-tests-and-scripts/
├── spec.md                    # 已批准的完整规格
├── research.md                # 现状核查与 Phase 0 技术决策
├── references/
│   └── pr-59-summary.md       # 外部参考 PR #59 摘要缓存
├── plan.md                    # 本实现计划
├── data-model.md              # 测试分层、轮询契约、实机隔离拓扑与文档归属映射
├── quickstart.md              # 门禁、轮询脚本与隔离实机端到端验证步骤
└── tasks.md                   # 待 /speckit-tasks 生成
```

### Source Code & Governance Files (repository root)

```text
.specify/
├── constitution.md            # 升级至 v3.0.0（原则 II、IV、VII 与 Governance 阶段测试门禁表）
├── templates/
│   └── tasks-template.md      # 清除 Tests are OPTIONAL 冲突表述
└── scripts/
    ├── wait-pr-checks.sh      # 新增：克制输出等待 PR CI 检查（fast-fail、初始空窗、重试）
    ├── wait-pr-merge.sh       # 新增：克制输出等待 PR 合并或评审反馈
    └── wait-ci-run.sh         # 新增：克制输出等待 GitHub Actions workflow run

.dsh/skills/
├── speckit-tasks/SKILL.md     # 清除按需写测试冲突表述
├── speckit-worktree-finish/SKILL.md # 门禁引用宪章原则 IV/II，改调 wait-pr-checks.sh 与 wait-pr-merge.sh
├── release/SKILL.md           # 门禁改为 full-check，改调 wait-ci-run.sh
└── real-device-test/
    ├── SKILL.md               # 更新四重隔离流程与命令
    ├── references/
    │   ├── cases.md           # 同步隔离实机用例与报告结构
    │   └── pitfalls.md        # 清除旧 ~/.dsh-local 与 netstat 说明，同步隔离排障项
    └── scripts/
        ├── setup-env.sh       # 重构：--export、锁定同版本独立 dsh、独立 DSH_HOME/profile/workspace、克制输出
        ├── register-workspace.mjs # 硬校验拒绝 ~/.dsh 与仓库/worktree 重叠，跨平台路径
        ├── gui-up.sh          # 硬校验隔离 DSH_HOME/dsh、跨平台端口探测、gui.pid、ANSI 剥离、失败清理
        ├── gui-down.sh        # 新增：按 gui.pid 安全停止隔离 GUI 进程树
        ├── mock-provider.mjs  # 强制 RDT_DSH_PKG，禁止回退全局 dsh，保留 ECHO_CASE
        ├── run-test.mjs       # 强制 RDT_DSH_PKG/RDT_WORKSPACE、隔离不变量断言、修复 catch 重复 B5 缺陷
        └── browser-test.mjs   # 隔离校验、模板 C1-C5 用例、console.error / pageerror 零报错断言

package.json                   # 新增 devDependency yaml，修复 release 脚本为先 format && full-check
tsdown.config.ts               # 导出 HOST_ENTRIES 与 CLIENT_BUNDLE_FILES 单一事实源
vitest.config.ts               # DIST_TESTS 仅含 package-pack.test.ts，启用 clearMocks/restoreMocks
tests/
├── helpers.ts                 # 移除 makeClientCtx、makeMessage、textBlock，保留 makeCtx、volatile、makeConfigFormScope
├── support/
│   ├── dist-freshness.ts      # 从 tsdown.config.ts 与 package.json exports 动态派生全量产物
│   ├── primitives.ts          # 仅保留 SettingsFormModel 及表单类型导出
│   ├── lossless-json.ts       # 保留
│   └── pack-report.ts         # 保留
├── plugin.test.ts             # 保留并补强 isRecord / 配置 / demo 工具边界
├── config-form.test.ts        # 保留并补强表单解析、保存失败、多字段编辑边界
├── tool-schema.test.ts        # 保留
├── dist-freshness.test.ts     # 复用单一事实源，补强 exportDistTargets 与嵌套源码/配置过期边界
├── pack-report.test.ts        # 补强多包合并、空输入、非法元素过滤边界
├── dependency-versions.test.ts # 改用 yaml 解析 pnpm-workspace.yaml 与 pnpm-lock.yaml，兼容可选 peerDependencies
└── package-pack.test.ts       # 精简：纯进出包清单 + 单一事实源全量产物，移除 dist/client.js 字符串断言

docs/
├── development.md             # 同步测试分层、命令、脚本清单与文件地图
├── i18n.md                    # 移除已删 metadata.test.ts / client.test.ts 失效引用
└── known-risks.md             # 移除 ~/.dsh-local 过时说明，同步隔离实机说明
```

**Structure Decision**: 保持现有扁平的 `tests/`、`.specify/scripts/` 与 `.dsh/skills/real-device-test/scripts/` 布局，新增脚本归入对应既有目录，不引入额外子目录或测试框架依赖。

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
| --- | --- | --- |
| 偏离现行宪章 2.2.0 原则 II「单元测试 MUST 使用 `tests/helpers.ts` 的模拟 `ctx`」 | 用户明确要求参考 PR #59 重构测试体系，删除前端假 `ctx` 与非插件/伪渲染测试，仅测纯函数输入输出与边界，并同步将宪章升级至 v3.0.0 | 继续强制模拟 `ctx` 会保留 `makeClientCtx` 等失真模拟与低质量测试，违背五项测试原则 |
