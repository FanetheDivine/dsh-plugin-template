# Research: 发布流程轮询 npm 版本

## Repository Findings

- `.dsh/skills/release/SKILL.md` 第 5 步当前只执行一次 `npm view dsh-plugin-template version`，要求人工比对 `package.json`；失败处理表写明「npm 版本未更新：npm 同步有延迟，等待一分钟后重查」。
- `.specify/scripts/` 已有同构轮询脚本：`wait-ci-run.sh`、`wait-pr-checks.sh`、`wait-pr-merge.sh`。统一模式为：`--interval`、`--max-errors` 等参数，启动行、状态变化行、终态行，状态未变化周期零输出，连续错误超限中止，退出码表达结果。
- `.dsh/skills/release/SKILL.md` 第 4 步已经调用 `.specify/scripts/wait-ci-run.sh <run-id>`，新脚本放在同一目录可保持释放流程调用方式一致。
- `.specify/constitution.md` 原则 VII（脚本输出克制）要求轮询脚本输出启动行、状态变化行、终态结论与错误原因，未变化周期零输出，并在非 TTY 管道下安全。
- `.specify/constitution.md` 原则 II（测试原则）禁止为仓库工作流 shell 脚本编写单元测试；本变更只涉及 `.specify/scripts/`、`.dsh/skills/release/SKILL.md`、`docs/development.md` 与 `CHANGELOG.md`。
- `docs/development.md` 的脚本清单逐项列出 `.specify/scripts/` 中的轮询脚本，需同步补充新脚本。
- `package.json` 的 `name` 为 `dsh-plugin-template`，`version` 为发布前的当前版本；`pnpm run release` 通过 `npm version patch` 递增它并推送 tag。

## Technical Decisions

### Decision 1: 脚本位置与命名

- **Decision**: 新增 `.specify/scripts/wait-npm-version.sh`，与现有 `wait-ci-run.sh` 等轮询脚本同目录。
- **Rationale**: 发布 skill 已从 `.specify/scripts/` 调用轮询脚本；该目录是仓库工作流脚本的既有归属。
- **Alternatives considered**: 放在 `.dsh/skills/release/scripts/`（仅 release skill 使用，但打破现有轮询脚本集中管理的约定）。

### Decision 2: 目标包与版本来源

- **Decision**: 脚本默认从仓库根目录 `package.json` 读取 `name` 与 `version`；支持 `--package <name>` 与 `--version <version>` 覆盖。
- **Rationale**: 发布流程只需直接运行脚本，零参数即比对当前仓库版本；参数覆盖便于手动排查和在模板转化后的插件仓库复用。
- **Alternatives considered**: 由 skill 调用时传入包名与版本（调用片段更长，且容易与 `package.json` 脱节）。

### Decision 3: 轮询与超时行为

- **Decision**: 默认 `--interval 10`、`--timeout 300`、`--max-errors 5`。每轮执行 `npm view <package> version`，解释器可用环境变量 `NPM_BIN` 覆盖（默认 `npm`，与现有脚本的 `WORKTREE_GH` 约定一致）；输出与目标版本相等即成功退出 0；超过总等待时长退出非 0 并打印最后观测到的版本；连续查询失败或输出为空超过 `--max-errors` 时中止。
- **Rationale**: npm 发布后同步通常在数秒到数分钟，5 分钟兜底避免发布流程无限挂起；连续错误上限区分临时网络抖动与持续故障。
- **Alternatives considered**: 固定循环次数（无法直接表达 5 分钟等时长语义）；无限等待（CI 异常时 release 流程无法结束）。

### Decision 4: 输出格式

- **Decision**: 遵循 `wait-ci-run.sh` 风格：启动行 `[wait-npm-version] waiting for <package>@<version> (interval=<n>s, timeout=<n>s)`；观测版本变化时输出一行 `[wait-npm-version] current=<version>`；未变化周期零输出；到达目标输出版本一致结论行并退出 0；超时或错误输出带原因的行并以非 0 退出。
- **Rationale**: 与现有轮询脚本一致，符合原则 VII。
- **Alternatives considered**: 每轮打印 `npm view` 结果（会刷屏）。
