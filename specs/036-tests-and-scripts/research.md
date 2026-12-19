# Research: 模板测试体系、实机隔离与工作流脚本优化

## External References

| Source | URL | Cached Path |
| --- | --- | --- |
| dsh-plugin-practical-tool-bundle PR #59 | https://github.com/FanetheDivine/dsh-plugin-practical-tool-bundle/pull/59 | `specs/036-tests-and-scripts/references/pr-59-summary.md` |

## Repository Findings

### 1. 现有测试清单（`tests/`）

| 文件 | 当前内容 | 问题与处置方向 |
| --- | --- | --- |
| `tests/gui-up.test.ts` | 测试 `gui-up.sh` shell 脚本 | 非插件脚本测试，删除 |
| `tests/sync-main.test.ts` | 测试 `sync-main.sh` shell 脚本 | 非插件脚本测试，删除 |
| `tests/worktree-extension.test.ts` | 测试 worktree shell 脚本 | 非插件脚本测试，删除 |
| `tests/release-archive.test.mjs` | 测试 `scripts/release-archive.mjs` | 非插件脚本测试，删除 |
| `tests/metadata.test.ts` | 校验 `locale/*.json` 键集、标题换行、禁用字符 | 静态文本与元数据检查，删除 |
| `tests/client-bundle.test.ts` | 用 `vm` 执行 `dist/client.js` 并桩掉 `react`/primitives | 产物加载契约由隔离 DSH 实机验证，删除 |
| `tests/client.test.ts` | 混合前端 `ctx.inject` 可选服务接线、中英字典键集与 `renderToStaticMarkup` 静态 HTML 渲染 | 已确认（Q1 → B）：整文件连同 `makeClientCtx` 一并删除，前端入口装载与交互由隔离 DSH 实机验证 |
| `tests/plugin.test.ts` | `Config`、`readConfig`、`resolveConfig`、`parseEchoArgs`、`buildDemoTool`、`apply` 接线与热重载 | 保留并补强边界输入与 `isRecord` 纯函数覆盖 |
| `tests/config-form.test.ts` | `PluginConfigForm` 草稿、空白校验、保存写入、恢复默认、放弃、只读与卸载 | 保留并补强边界（如非法布尔文本、保存失败状态、多字段并发编辑） |
| `tests/tool-schema.test.ts` | 已注册工具参数无损 JSON 与 `ECHO_PARAMETERS` 和 zod 投影一致性 | 守护宿主无损 JSON 限制的纯函数与契约测试，保留 |
| `tests/package-pack.test.ts` | `npm pack --dry-run` 进出包校验 + `dist/client.js` 源码字符串断言 | 移除 `dist/client.js` 字符串断言，改由单一事实源动态派生全量产物与 exports 目标 |
| `tests/dependency-versions.test.ts` | 校验 `@deepseek-ai/dsh-*` 锁定版本与 `minimumReleaseAgeExclude` | 当前使用手写行正则解析 `pnpm-workspace.yaml`，可升级为标准 YAML 解析并兼容 `peerDependencies` |
| `tests/dist-freshness.test.ts` | 校验 `assertFreshDist` 新鲜/过期/缺失状态 | 当前硬编码产物清单，改为复用单一事实源 `expectedBuildProducts()` 并补强嵌套源码与配置文件过期用例 |
| `tests/pack-report.test.ts` | 校验 `packedFilePaths` 解析 npm 11/12 报告 | 保留并补强空输入、多包合并、非法元素过滤边界 |
| `tests/helpers.ts` | `makeCtx`、`volatile`、`makeClientCtx`、`makeConfigFormScope` 及未使用的 `makeMessage`/`textBlock` | 清理零引用死代码 `makeMessage`、`textBlock`，按 `tests/client.test.ts` 结论精简 |
| `tests/support/dist-freshness.ts` | 硬编码 4 个 `BUILD_PRODUCTS` | 从 `tsdown.config.ts` 与 `package.json` `exports` 派生 `expectedBuildProducts()` |
| `tests/support/primitives.ts` | 指向 `@deepseek-ai/dsh-client-ui-primitives/src/*` | `config-form.test.ts` 依赖真实 `SettingsFormModel`，保留所需源码重导出并清理无渲染组件导出 |

### 2. 现有实机测试脚本（`.dsh/skills/real-device-test/`）

- `setup-env.sh`：当前默认读写用户 `$HOME/.dsh`、优先复用全局 `dsh`、把插件仓库本身 `$REPO` 注册为测试工作区、依赖 MSYS `cygpath` 且不支持 `--export`。
- `gui-up.sh`：当前使用 Windows 专用的 `netstat -ano`、直接调用全局/PATH `dsh`、未校验 `DSH_HOME` 隔离性、未记录真实 `gui.pid`、未剥离 ANSI 转义序列、失败时不清理进程。
- 缺少 `gui-down.sh`：停止进程需手动查 `netstat` 并执行 `taskkill`。
- `register-workspace.mjs`：当前无隔离校验，直接把传入仓库路径写为工作区且硬编码反斜杠转换。
- `mock-provider.mjs`：当前允许回退到 `npm root -g` 的全局 `@deepseek-ai/dsh`。
- `run-test.mjs`：
  - 允许回退到全局 `@deepseek-ai/dsh`。
  - `create()` 中将 `meta.cwd` 设为 `REPO`（把插件仓库当工作区）。
  - `catch` 块（L242-L264）存在复制粘贴缺陷：异常时重复执行一遍 B5 用例。
- `browser-test.mjs`：未校验隔离环境不变量，未采集并断言浏览器 `console.error` 与 `pageerror` 为零。

### 3. 持续输出垃圾信息的脚本与工作流脚本缺陷

1. **`.dsh/skills/speckit-worktree-finish/SKILL.md` 第 6 步（直接触发用户反馈的问题）**：
   - 使用 `gh pr checks "<PR>" --watch --fail-fast --interval 15`。
   - 在非 TTY 环境（代理后台任务/重定向输出）中，`gh` 无法清屏覆盖，每 15 秒重复输出完整检查表与 `Refreshing checks status every 15 seconds. Press Ctrl+C to quit.`。
   - 若 PR 刚创建、GitHub Actions 尚未注册检查，`gh pr checks --watch` 可能过早报错退出。
   - 同文件第 1 步与第 2 步门禁仍写 `pnpm format && pnpm check`，未升级为 `pnpm format && pnpm run full-check`。
2. **`.dsh/skills/release/SKILL.md` 第 4 步（同类问题）**：
   - 使用 `gh run watch <run-id> --exit-status`，在非 TTY 环境下同样持续输出周期性刷新提示。
3. **`package.json` `release` 脚本**：
   - 当前为 `pnpm check && pnpm format && npm version patch && node scripts/release-archive.mjs && git push && git push --tags`。
   - `pnpm format` 排在 `pnpm check` 之后、`npm version patch` 之前，若格式化改动文件会导致 `npm version patch` 因工作区脏而失败；且发布前未执行 `full-check`（含构建与产物测试）。

### 4. 宪章、模板与文档同步面

- `.specify/constitution.md`：当前 v2.2.0，原则 II 仍强制「单元测试 MUST 使用 `tests/helpers.ts` 的模拟 `ctx`」，原则 IV 仍为 `pnpm check`，缺少 Governance Spec 阶段测试门禁表。
- `.specify/templates/tasks-template.md`：第 12、83、109、131、157、182、202 行含 `Tests are OPTIONAL` 与宪章冲突的表述。
- `.dsh/skills/speckit-tasks/SKILL.md`：第 23 行写 `when the spec or user requests tests`，与宪章原则 II 冲突。
- `docs/development.md`、`docs/i18n.md`、`docs/known-risks.md`：含已删测试文件引用、旧门禁命令与 `~/.dsh-local` 旧实机路径说明。
- `docs/template-conversion.md`：要求本仓库作为模板保持 `demo_echo` 示例、README 与测试可用，每个 spec 声明变更类别。

### 5. 现有其他工作区状态观察

- 主仓库存在未提交的旧 worktree `worktrees/035-template-test-quality`（分支 `test/035-template-test-quality`），本次新建独立 worktree `worktrees/036-tests-and-scripts`（分支 `refactor/036-tests-and-scripts`），不影响该旧 worktree。
