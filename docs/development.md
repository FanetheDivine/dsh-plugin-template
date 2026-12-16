# 开发

## 本地加载

1. 运行 `pnpm dev`，tsdown 监听 `src/` 并重建 `dist/index.mjs` 与 `dist/client.js`。
2. 在 profile 的 `cordis.patch.yml` 中加入：

```yaml
- insert:
    - id: dsh-plugin-template-dev
      name: file:///<repo>/dist/index.mjs
```

前端部分不需要额外的插件行。宿主读到包的 `dsh.client` 声明后加载 `dist/client.js`。改动前端代码后重建并刷新页面。

## 热更新

在同一文件启用 `hmr` 并监听 `dist`：

```yaml
- id: hmr
  disabled: false
  config:
    root: ["<repo>/dist"]
    ignored: ["**/node_modules"]
```

- 修改补丁后无需重启 DSH，运行中的 profile 会重新应用补丁。
- 插件行指向新路径时同时修改 `id`，确保宿主加载新路径的模块。
- 仓库路径含 `.dsh` 等点目录时，去掉默认的 `**/.*` 忽略规则。

## 前端构建

`tsdown.config.ts` 有两组构建：

| 构建组 | 入口 | 产物 |
| --- | --- | --- |
| 宿主 | `src/index.ts` | `dist/index.mjs` |
| 浏览器 | `src/client/index.ts` | `dist/client.js` |

- 浏览器组用 banner/footer/intro 包成 `window.__ModuleLoader__.load({ id, factory })` 闭包工厂。
- `PLATFORM_MODULES` 列出宿主冻结模块表提供的模块，构建时保持 external。
- 新增或升级宿主客户端依赖时，核对平台种子表与宿主版本。
- 类型声明由 `tsc -p tsconfig.build.json` 生成到 `dist/client/`。
- 前端 UI 风格与组件复用约束见[宪章](../.specify/memory/constitution.md)原则 VI。

## 前端 UI 链接

前端 UI 里 `a` 标签的 `href` MUST 使用完整 URL：

- 完整 URL 含协议与主机，例如 `https://github.com/FanetheDivine/dsh-plugin-template`。
- Desktop 用应用内地址加载前端页面。`href` 写成相对路径时，点击后指向应用地址，打不开目标。

## 环境要求

- Node.js 24.9 及以上，与 DSH 的运行要求一致；CI 使用 Node 24。
- pnpm 11。

## 命令

| 命令 | 作用 |
| --- | --- |
| `pnpm dev` | 监听并构建 |
| `pnpm build` | 打包、生成类型声明并运行 `test:dist` |
| `pnpm check` | 依次运行类型检查、lint 和 `test:code` |
| `pnpm typecheck` | 类型检查 |
| `pnpm lint` | biome 检查 |
| `pnpm lint:fix` | biome 检查并自动修复 |
| `pnpm format` | biome 格式化 |
| `pnpm test:code` | 只运行源码测试 |
| `pnpm test:dist` | 只运行产物测试，要求 `dist` 新鲜 |
| `pnpm run release` | 检查并发布新版本 |

代码质量门禁是 `pnpm check`；`test:code` 与 `test:dist` 用于局部验证。

## CI

`.github/workflows/ci.yml` 有两个 job：

| Job | 触发 | 内容 |
| --- | --- | --- |
| `check` | PR、打 tag | Node 24 上运行 `pnpm run full-check` |
| `publish` | 默认禁用 | 打 tag 时发布 npm，用 OIDC 换取发布令牌 |

- `full-check` 依次运行 `check` 与 `build`：`check` 不读取 `dist`，产物测试在 `build` 末尾执行。
- `publish` 用 Node 24 自带的 npm 发布：Trusted Publishing（OIDC）要求 npm ≥ 11.5.1，Node 24 的安装包已满足，工作流不单独安装 npm。
- `publish` 由 `if: false` 禁用，原触发条件以注释保留；`pnpm run release` 推送的 tag 不会在 npm 产生新版本。
- 模板转化时解禁，步骤见 [template-conversion.md](./template-conversion.md)。

## 测试

| 文件 | 覆盖内容 |
| --- | --- |
| `tests/plugin.test.ts` | 配置校验、热重载、demo 工具、`apply` 接线 |
| `tests/config-form.test.ts` | 配置页草稿、空白前缀拒绝、保存、恢复默认与放弃 |
| `tests/release-archive.test.mjs` | CHANGELOG 归档计划 |
| `tests/client.test.ts` | 前端服务声明、字典与槽位注册、示例行与配置页渲染 |
| `tests/client-bundle.test.ts` | `dist/client.js` 的注册契约与导出（产物测试） |
| `tests/package-pack.test.ts` | npm 包只含发布所需文件，含前端产物与元数据资源（产物测试） |
| `tests/pack-report.test.ts` | `npm pack --json` 的数组与对象两种报告形状都能解析 |
| `tests/metadata.test.ts` | 插件元数据的结构、键集、禁用字符与清单声明 |
| `tests/dependency-versions.test.ts` | `dsh-*` 依赖版本一致，并以同版本列入 `minimumReleaseAgeExclude` |
| `tests/dist-freshness.test.ts` | 产物新鲜度判定的三种状态 |
| `tests/worktree-extension.test.ts` | worktree 扩展的创建、复用与清理 |
| `tests/sync-main.test.ts` | 主工作区 `main` 快进到 `origin/main`；`--prepare` 整理其他分支、未提交变更、未推送提交与 detached HEAD |
| `tests/tool-schema.test.ts` | 全部已注册工具的声明为无损 JSON；手写声明与 zod 投影一致 |
| `tests/helpers.ts` | 模拟宿主与客户端 `ctx`，记录注册、事件监听与日志 |
| `tests/support/lossless-json.ts` | 按宿主规则校验无损 JSON，通过时返回深拷贝 |
| `tests/support/primitives.ts` | 把平台组件包解析到源码，避开已发布产物内联的依赖 |

测试要求见[宪章](../.specify/memory/constitution.md)原则 II。文案与元数据的规范见 [i18n.md](./i18n.md)。

vitest 拆成 `code` 与 `dist` 两个 project。产物测试读取 `dist`，由 `build` 末尾的 `test:dist` 执行；`test:code` 不读取 `dist`。产物缺失或早于构建输入时，产物测试失败并提示运行 `pnpm build`。

纯文档流程变更不新增测试文件时，仍须运行质量门禁。专项验收步骤记录在对应 spec 的 `quickstart.md`。

浏览器用例由仓库内的 `playwright` 驱动无头 Chrome。`vitest.config.ts` 把 `@deepseek-ai/dsh-client-ui-primitives` 指向包的源码：已发布的 `lib` 内联了 shiki、katex 等未声明的依赖，源码只依赖 react、clsx 与 `dsh-client-store`。

## 依赖升级

`@deepseek-ai/dsh-*` 的版本规则见[宪章](../.specify/memory/constitution.md)原则 I。

升级步骤：

1. 把 `package.json` 的 `dsh-*` 与 `pnpm-workspace.yaml` 的 `minimumReleaseAgeExclude` 改为同一确切版本。
2. 运行 `pnpm install` 更新锁文件，再运行 `pnpm full-check`。
3. 在真实宿主上做一次实机测试，版本号写进报告。

升级后核对工具声明：

- 检查宿主能否接受 `z.toJSONSchema` 的输出。`tests/tool-schema.test.ts` 断言它当前通不过无损 JSON 校验。
- 宿主接受后，删除 `src/demo-tool.ts` 的 `ECHO_PARAMETERS`、类型断言与 `tests/support/lossless-json.ts`，把 `parameters` 改为 `z.toJSONSchema(ECHO_ARGS_SCHEMA)` 剔除 `$schema` 的结果。
- 同时删除 `tests/tool-schema.test.ts` 里的一致性断言与原始输出断言。

## Spec Kit 流程

DSH 从 `.dsh/skills/` 加载 `speckit-*` skill，在对话框输入 `/` 调用。

- 执行条件见 [AGENTS.md](../AGENTS.md#开发流程) 的开发流程节。
- 分支与 worktree 规则见 `/speckit-worktree-create`。

| 步骤 | 命令 | 产出 |
| --- | --- | --- |
| 1 | `/speckit-specify <需求描述>` | 主工作区 `main` 同步到 `origin/main`，占号分支、worktree、规格草稿与待确认决策 |
| 2 | `/speckit-clarify` | 探索结果、分批访谈记录、更新后的 spec，以及完整规格的 `Approved` 或 `Waived` 审查记录 |
| 3 | `/speckit-plan` | `plan.md` 与设计产物、实现细节访谈记录，以及完整计划的 `Approved` 或 `Waived` 审查记录 |
| 4 | `/speckit-tasks` | 通过规格与计划门禁后生成或增量更新的 `tasks.md` |
| 5 | `/speckit-analyze` | 跨产物一致性报告 |
| 6 | `/speckit-implement` | 复核门禁、按 `issues.md` 过滤并按实施阶段提交的实现；新未决项返回对应访谈 |
| — | `/speckit-intake <报告>` | `issues.md` 中的 issue 记录、判定与去向；流程途中收到报告时先执行这一步 |
| 7 | `/speckit-worktree-finish` | 基线同步、编号校验、PR、无上限等待 CI 与合并、合并后同步主工作区 `main` 并清理，或以 `abandon` 放弃：删除 worktree 与本地分支，关闭 PR 并删除远程分支；两种模式都在清理前同步 `main` |

- `base_ref` 默认为 `origin/main`，必须已包含 `.specify/` 与 `.dsh/skills/`。
- 创建 spec 时，`create-worktree.sh` 先同步远程全部分支，再推送 `<type>/<NNN>-<name>` 占号，最后创建 worktree。
- 同号分支按完整分支名排序，保留第一个，其余自动改号；占号失败时中止，不留下分支与 worktree。
- `/speckit-worktree-finish` 在推送与 PR 前运行 `check-spec-number.sh`，发现同号时停止。
- `worktrees/` 已加入 `.gitignore`，biome 与 vitest 也会跳过它。
- 记录与分流规则见 [speckit-intake](../.dsh/skills/speckit-intake/SKILL.md)，触发条件见 [AGENTS.md](../AGENTS.md#主流程)。

## 维护 Spec Kit 核心流程

核心 `.dsh/skills/speckit-*/SKILL.md` 由 Spec Kit integration 生成，仓库没有对应的本地命令渲染源。修改这些文件时：

1. 保留 front matter。
2. 更新 `.specify/integrations/dsh.manifest.json` 中被修改 skill 的 SHA-256。
3. 修改 `.specify/templates/` 或 `.specify/scripts/` 时，同步更新 `.specify/integrations/speckit.manifest.json` 中对应条目。
4. 上游 Spec Kit 刷新后重新审查并应用本地流程定制。

可用以下命令计算候选文件哈希，再仅更新实际修改的 manifest 条目：

```sh
sha256sum .dsh/skills/speckit-*/SKILL.md .specify/templates/*.md
```

spec 与 plan 模板包含状态、待确认决策、澄清记录和审查记录。访谈与审查的完整执行规则归属对应 skill：

- [speckit-clarify](../.dsh/skills/speckit-clarify/SKILL.md)：需求探索、分批需求访谈与完整规格审查。
- [speckit-plan](../.dsh/skills/speckit-plan/SKILL.md)：技术探索、分批实现细节访谈与完整计划审查。
- [speckit-tasks](../.dsh/skills/speckit-tasks/SKILL.md)：任务生成前的规格与计划门禁。
- [speckit-implement](../.dsh/skills/speckit-implement/SKILL.md)：实现前复核与新未决项处理。
- [speckit-intake](../.dsh/skills/speckit-intake/SKILL.md)：issue 记录、判定与分流。本 skill 由本仓库手写，不来自 integration。

核心 skill 本地补丁，同步上游时逐项保留：

- `speckit-specify`：`spec.md` 已存在时就地更新，只改受影响章节。
- `speckit-plan`：`plan.md` 已存在时就地增量更新，保留有效技术决策与 `Review Record`。
- `speckit-tasks`：`tasks.md` 已存在时冻结已提交阶段，仅更新待执行阶段并递增任务 ID；生成前核对 `issues.md` 中的 `Open` issue。
- `speckit-implement`：只读读取 `issues.md` 过滤失效任务，`[P]` 任务允许使用子代理并行完成，并按实施阶段提交含 `[X]` 勾选的 commit。

## 维护 worktree 扩展

扩展源码在 `.specify/extensions/worktree/`，`.dsh/skills/speckit-worktree-*` 由它渲染生成。

修改 `commands/` 或 `extension.yml` 后重新渲染：

1. 把扩展目录复制到仓库外的临时目录，删除其中的 `.specify-dev/`。
2. 运行 `specify extension add --dev <临时目录> --force`。

脚本行为由 `tests/worktree-extension.test.ts` 与 `tests/sync-main.test.ts` 覆盖。

- `scripts/bash/spec-number-lib.sh`：编号解析与同号分支匹配。
- `scripts/bash/check-spec-number.sh`：交付前的编号唯一性校验。
- 修改 `commands/` 后同步 `.dsh/skills/speckit-worktree-*/SKILL.md` 的正文，保留 front matter。

## 文件地图

```text
cordis.patch.yml            # 插件行，dsh plugin add 时插入 profile
src/
├── index.ts                # 打包入口，导出 name、inject、apply、Config
├── config.ts               # Config schema、默认值、严格校验与热重载读取
├── constants.ts            # 共享常量
├── demo-tool.ts            # demo_echo 工具
├── events.ts               # agent 事件监听示例
├── types.ts                # 宿主类型再导出
├── utils.ts                # 零依赖工具函数
└── client/
    ├── index.ts            # 浏览器入口：注册字典、示例行与配置页
    ├── config-form.ts      # 配置页草稿模型与行键常量
    ├── config-page.tsx     # 配置页的 summary 与 page 视图
    ├── demo-dock.tsx       # 前端示例行组件
    └── locales.ts          # 中英文字典与命名空间
dist/
├── index.mjs               # 宿主产物
├── client.js               # 浏览器产物（闭包工厂）
├── index.d.ts              # 宿主类型声明
└── client/                 # 前端类型声明
scripts/release-archive.mjs # 发布时归档 CHANGELOG
locale/                     # 插件元数据资源，规范见 i18n.md
tests/                      # vitest 单元测试
changelogs/                 # 各版本的 CHANGELOG 归档
docs/                       # 开发者文档
specs/<NNN>-<name>/         # 每个需求的 spec、plan、tasks 与 issues.md
.dsh/skills/
└── speckit-*/              # Spec Kit 流程 skill，speckit-intake 为本仓库手写
.specify/
├── memory/constitution.md  # 项目宪章
├── templates/              # Spec Kit 产物模板与审查区块
├── integrations/           # 受管 skill、脚本与模板的 SHA-256 清单
├── scripts/bash/           # Spec Kit 脚本
├── extensions.yml          # 扩展钩子
└── extensions/worktree/    # 本地 worktree 扩展
.github/workflows/ci.yml    # CI：check（Node 24）与默认禁用的 publish
```
