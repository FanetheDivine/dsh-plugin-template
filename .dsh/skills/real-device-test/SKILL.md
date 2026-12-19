---
name: real-device-test
description: 在完全隔离的同版本真实 DSH 宿主上端到端测试本插件，验证前端交互、宿主装载与对话链路时使用。
---

# real-device-test

单元测试（`pnpm test:code`）仅验证插件纯函数的输入输出与边界。前端 UI 展示、用户交互、宿主装载与真实对话链路均由本 skill 在完全隔离的真实 DSH 中加载当前插件验证。

## 四项硬性隔离约束（不可协商）

1. **采用与插件依赖同版本的 `@deepseek-ai/dsh`**：自动从仓库 `package.json` 锁定的 `@deepseek-ai/dsh-*` 解析目标版本，并在隔离临时缓存目录独立安装，绝不复用或修改本机全局 `dsh`。
2. **不得影响用户电脑内的 DSH**：强制使用独立临时 `DSH_HOME`，严禁读写用户 `~/.dsh` 及其配置与数据目录。
3. **建立专用测试 profile 与专用测试 workspace**：每次实机测试在隔离运行目录下创建独立 profile 与预置样本文件的 `test-workspace`。
4. **严禁将本项目仓库（含 worktree）作为测试工作区**：`setup-env.sh`、`register-workspace.mjs`、`run-test.mjs` 与 `browser-test.mjs` 均强制校验工作区路径不与仓库或主仓库重叠，违背即拒绝执行。

## 四类验证内容

| 类别 | 验证内容 |
| --- | --- |
| A 宿主装载 | 四重隔离不变量、版本对齐、插件激活、已安装 dist 与仓库一致 |
| B 后端链路 | mock 模型驱动真实对话、`demo_echo` 工具调用、配置热更新、配置错误恢复 |
| C 前端交互 | 对话工具卡片、输入区前端示例行交互、插件页启用状态、配置页保存与非法前缀拦截、控制台零报错 |
| D 宿主漂移 | 宿主接口或行为与插件假设不一致 |

用例随功能变化。推导方法与报告结构见 [cases.md](references/cases.md)。

## 阶段 0：准备

1. 在仓库运行 `pnpm format && pnpm run full-check`，确保 `dist/` 新鲜且源码与产物检查全通。
2. 确认本机已安装 Chrome（Playwright 使用 `channel: 'chrome'`）。

## 阶段 1：搭建完全隔离环境

```sh
eval "$(bash .dsh/skills/real-device-test/scripts/setup-env.sh --export "$(pwd)" "rdt-$(date +%Y%m%d-%H%M%S)")"
```

脚本依次完成：

1. 校验四重隔离路径不变量（`DSH_HOME` 与宿主缓存不与 `~/.dsh` 重叠，`test-workspace` 不与仓库或主仓库重叠）。
2. 解析 `package.json` 锁定的 `@deepseek-ai/dsh-*` 确切版本，在临时缓存目录（默认 `<tmpdir>/dsh-rdt-host/dsh-<版本>`）独立安装同版本 `@deepseek-ai/dsh`。
3. 检查 `dist/index.mjs` 存在。
4. 在独立 `DSH_HOME` 下创建专用隔离 profile。
5. 以链接方式安装当前插件仓库，启用 HMR 监听仓库 `dist` 并加载 mock provider。
6. 创建预置样本文件的专用 `test-workspace` 并注册到该隔离 profile。

## 阶段 2：后端用例（A、B）

```sh
(cd "$RDT_PROFILE_DIR" && node run-test.mjs)
```

| 用例 | 断言 |
| --- | --- |
| A1 隔离装载 | 隔离不变量与宿主版本对齐，插件已激活，版本和 `dist/index.mjs` 哈希与仓库一致 |
| B1 工具调用 | 请求携带 `demo_echo`，工具结果为 `[rdt] (session <id>) hello` |
| B2 热更新 | 修改 `prefix` 后回显使用新前缀，插件实例不变 |
| B3 关闭工具 | `demoEnabled: false` 时请求不含 `demo_echo` |
| B4 配置错误 | 未知配置键使插件加载失败，恢复后重新激活 |
| B5 热重载不重启 | 改 `prefix`、关开 `demoEnabled` 后 `fiber.uid` 不变，工具说明随新前缀重新注册 |

结果写入 `$RDT_PROFILE_DIR/results.json`，全通退出码为 0。

## 阶段 3：启动隔离 GUI 并执行浏览器用例（C）

```sh
eval "$(bash .dsh/skills/real-device-test/scripts/gui-up.sh "$RDT_PROFILE")"
node .dsh/skills/real-device-test/scripts/browser-test.mjs
```

| 用例 | 操作 | 断言 |
| --- | --- | --- |
| C1 对话冒烟 | 在隔离工作区输入 `ECHO_CASE:gui` 并发送 | 回复含 `mock：工具返回 [`，展开本轮后出现 `demo_echo` 工具卡片 |
| C2 插件页 | 打开插件页 | 已安装插件列出被测插件，启用开关为开 |
| C3 前端示例 | 在已打开的会话中查看输入区上方 | 示例行可见，点击按钮后计数递增 |
| C4 配置页保存 | 插件页 → 包详情 → 行「配置」，改前缀并保存，再新建会话发送 `ECHO_CASE:<新前缀>` | `cordis.patch.yml` 写入新前缀，回显使用新前缀，GUI 不重启 |
| C5 非法前缀 | 在配置页输入空白前缀 | 提示非法前缀，保存按钮禁用，配置不变 |
| C6 控制台零报错 | 全程监听 `console.error` 与 `pageerror` | 报错条数为 0 |

结果写入 `$RDT_PROFILE_DIR/browser-results.json`，截图写入 `$RDT_PROFILE_DIR/shots/`。

## 阶段 4：停止隔离 GUI 并清理

```sh
bash .dsh/skills/real-device-test/scripts/gui-down.sh "$RDT_PROFILE"
```

- `gui-down.sh` 按 `$RDT_PROFILE_DIR/gui.pid` 精确停止本次测试 GUI 进程树并清理 `gui.pid`。
- 保存报告与截图后删除本次运行目录：`rm -rf "$RDT_RUN_ROOT"`。

## 迭代与排障

- 实例运行期间修改插件代码后执行 `pnpm build`（或保持 `pnpm dev`），HMR 自动替换插件，无需重装或重启。
- 常见宿主漂移与排障方法见 [pitfalls.md](references/pitfalls.md)。

## 环境变量

| 变量 | 默认值 | 用途 |
| --- | --- | --- |
| `DSH_HOME` | 由 `setup-env.sh --export` 设置 | 独立临时 DSH 数据目录 |
| `RDT_HOST_CACHE` | `<tmpdir>/dsh-rdt-host` | 隔离同版本 `@deepseek-ai/dsh` 安装缓存目录 |
| `RDT_RUN_ROOT` | `<tmpdir>/dsh-rdt-runs/<profile>` | 本轮隔离运行根目录（含 `dsh-home` 与 `test-workspace`） |
| `RDT_REPO` | 由 `setup-env.sh --export` 设置 | 插件仓库绝对路径 |
| `RDT_WORKSPACE` | `<RDT_RUN_ROOT>/test-workspace` | 独立隔离测试工作区路径 |
| `RDT_PROFILE` | `rdt-<时间戳>` | 隔离 profile 名 |
| `RDT_PROFILE_DIR` | `<DSH_HOME>/profiles/<profile>` | 隔离 profile 目录 |
| `RDT_DSH_PKG` | 隔离宿主 `package.json` | 隔离 `@deepseek-ai/dsh` 入口路径 |
| `RDT_GUI_PORT` | `0`（自动分配空闲端口） | 期望 GUI 端口；被占用时自动改由系统分配 |
| `RDT_GUI_WAIT` | `90` | 等待 GUI 启动的秒数 |
| `RDT_GUI_URL` | 由 `gui-up.sh` 导出 | 带 token 的隔离 GUI 地址 |
| `RDT_GUI_PID` | 由 `gui-up.sh` 导出 | 隔离 GUI 真实进程号 |
| `RDT_SHOTS` | `<RDT_PROFILE_DIR>/shots` | 截图目录 |
| `RDT_HEADLESS` | 无头 | 设为 `0` 时显示浏览器 |
| `RDT_KEEPALIVE` | 无 | 设为 `1` 时 `run-test.mjs` 结束后保留运行时 |
