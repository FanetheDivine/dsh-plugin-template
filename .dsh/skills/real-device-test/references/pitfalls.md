# 常见问题

按「现象、原因、处理」排列。写断言或排查前先看一遍。

## 环境

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| `setup-env.sh` 报版本锁定错误 | `package.json` 的 `@deepseek-ai/dsh-*` 版本不唯一，或 `RDT_DSH_VERSION` 与其不一致 | 确保 `package.json` 全部 `@deepseek-ai/dsh-*` 锁定同一确切版本，并移除不匹配的 `RDT_DSH_VERSION` |
| `setup-env.sh` 或 `register-workspace.mjs` 报隔离校验失败 | `DSH_HOME` 指向 `~/.dsh`，或测试工作区与插件仓库/worktree 重叠 | 使用 `setup-env.sh --export` 生成的默认临时目录，勿将仓库目录作为工作区 |
| 本地宿主启动报 `user patch-layer watching requires the Cordis HMR service` | 旧版宿主的依赖按 caret 范围解析到之后发布的不兼容版本 | `setup-env.sh` 用 `npm i --before=<宿主发布时间>` 安装。手动安装时同样加这个参数 |
| 驱动报 `RDT_DSH_PKG 必填` 或 TypeError | 未导入隔离环境变量 | 先执行 `eval "$(bash .dsh/skills/real-device-test/scripts/setup-env.sh --export "$(pwd)")"` |
| 启动报 `.credentials.yaml must be a string` | 旧版宿主读取了新版宿主写的凭据文件 | 隔离配置把 `credentials.path` 指向独立 profile 目录 |
| 旧版宿主报 `profile does not exist` | 旧版没有 `--from-default-profile` | `setup-env.sh` 按 web 模板写 profile 的 `package.json` |
| mock provider 加载失败 | 旧版 loader 不接受裸路径 | 插件行的 `name` 用 `file:///` 开头的 URL |
| GUI 期望端口被占用 | 其他进程正在监听该端口 | `gui-up.sh` 用 Node 检测占用后自动改为 `--port 0`，以导出的 `$RDT_GUI_PORT` 为准 |
| 首次隔离宿主安装耗时较长 | 宿主依赖数百个包 | 首次在临时缓存目录安装需等待拉取，同版本后续复用 `<RDT_HOST_CACHE>/dsh-<版本>` |

## 宿主契约

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| mock 识别不到用户消息里的标记 | 宿主在用户消息后追加一条运行时上下文消息 | 读取最后一条 assistant 之后的全部用户消息 |
| mock 识别不到工具结果 | 旧版宿主把工具结果放进 `user` 消息的 `tool-result` 块 | 按消息内的 `tool-result` 块判断，忽略角色 |
| `agent.session.snapshotEvents is not a function` | 旧版宿主只有 `session.events` 属性 | 驱动同时兼容 `snapshotEvents()` 与 `events` |
| mock 把工具结果当普通消息，回复「mock：已收到」 | 宿主把工具结果放进 `role: 'tool'` 的消息，内容仍是 text 块 | 判断 `last.role === 'tool'`，再回退到 `tool-result` 块 |
| 修改 mock 后 GUI 行为不变 | GUI 进程持有已加载的模块 | 重新运行 `gui-up.sh` 再刷新页面 |
| `fiber.assertActive()` 在 `apply` 抛错时仍通过 | 它只检查插件是否已卸载 | 用 `entry.fiber.state` 判断：`2` 已激活，`3` 加载失败 |
| 工作区报 `missing or foreign unit header`，会话控制器等服务一直等待 | `workspace.json` 的 `version` 写在了顶层 | 写成 `unit: { name: 'workspace', version: 2 }` |
| GUI 停在「正在加载工作区」 | `workspace.json` 的路径或时间戳格式错误 | `path` 用反斜杠 Windows 路径，时间戳用 ISO 字符串 |
| 多次运行报 `SessionAlreadyExistsError` | 固定 sessionId 与上轮落盘会话冲突 | `run-test.mjs` 启动时清理 `test-sessions` |
| 驱动找不到 `lib/profile-boot.js` | 旧版宿主只提供带 hash 的文件名 | `run-test.mjs` 按导出的 `runProfile` 查找 |

## 热更新

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| 构建后插件行为不变 | profile 不是链接安装，或 `cordis.patch.yml` 缺 `hmr` 条目 | 确认 `node_modules/<插件>` 指向仓库；确认补丁含 `- id: hmr` 与 `root: ["<repo>/dist"]` |
| 构建后插件不可用 | 新产物导入或启动失败 | 修正代码后重新构建，HMR 会再次导入并恢复 |
| 构建后毫无变化 | 只改了 `src`，没有构建 | 运行 `pnpm build` 或保持 `pnpm dev` 运行 |
| 前端改动不生效 | 宿主轮询产物有延迟，或 `dist/client.js` 未更新 | 等待数秒；确认构建产物已更新 |
| 仓库在点目录下时监听不到 | HMR 默认忽略 `**/.*` | 把仓库放在不含点目录的路径，或在 `hmr` 配置中调整 `ignored` |
| 同一轮里手工改过 `cordis.patch.yml` | 宿主按补丁重新组合，可能重载插件 | 补丁改动后按新配置重跑用例 |

## 浏览器

`browser-test.mjs` 用 Playwright 驱动无头 Chrome。界面标签随宿主语言变化，脚本按中英文两套标签依次尝试。定位依据：

| 元素 | 定位方式 |
| --- | --- |
| 输入框 | `textarea` 或 `[contenteditable="true"]` 的第一个 |
| 发送按钮 | `getByRole('button', { name: '发送消息' })` |
| 本轮折叠行 | 文本匹配 `已完成` |
| 工具分组 | `getByRole('button', { name: '已调用工具' })` |
| 插件启用开关 | `getByRole('switch', { name: '启用 <插件名>' })`，状态读 `aria-checked` |

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| 打开 GUI 先出现「预览版说明」或「内测声明」弹窗 | 欢迎弹窗只在配置的版本号与宿主常量完全一致时隐藏 | `setup-env.sh` 从宿主读取该常量写入配置；`browser-test.mjs` 会自动点「继续」 |
| 工具卡片看不到 `demo_echo` | 工具调用折叠在「已完成，用时 N」与「已调用工具」两层展开项里 | 脚本先展开这两层再断言 |
| 插件页没有插件详情入口 | 部分宿主版本只提供行内启用开关与提示气泡 | 断言「已安装插件」列出插件、开关为开 |
| 插件页按包名找不到插件 | 插件页显示元数据里的标题，不显示包名 | 卡片用 `data-plugin-package="<包名>"` 定位；按钮标签按语言从 `locale/<语言>.json` 的 `meta.title` 拼出，缺失时回落包名 |
| 保存配置后 `cordis.patch.yml` 未更新 | 宿主异步写盘，2 秒内可能未落盘 | 轮询读取补丁文件，最多 15 秒 |
| 旧版宿主没有插件页 | 插件管理在「设置」中 | 跳过 C2 用例 |
| GUI 每次启动 token 不同 | token 每次轮换 | 用 `gui-up.sh` 导出的 `RDT_GUI_URL` |
| 旧版宿主日志里没有 token | 旧版默认不启用访问令牌 | `gui-up.sh` 直接使用日志中的地址 |
| 打开页面返回 401 | 未带 token 访问 | 使用 `RDT_GUI_URL` 的完整地址 |
| 冷启动超过 30 秒 | 首次启动加载较多插件 | 调大 `RDT_GUI_WAIT` |
| 启动报 `URL.canParse is not a function` | Playwright 在旧版 Node 下的内部调用 | 使用 Node 22.19 及以上 |
