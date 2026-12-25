# Research: 脚本调用示例改为直接执行

## Repository Findings

- 仓库命令示例中仍有 17 处 `bash <path>.sh` 形式，分布在 8 个历史 spec 的 `quickstart.md`：`specs/005-upgrade-dsh-deps/quickstart.md`、`specs/008-web-client-example/quickstart.md`、`specs/011-plugin-config-panel/quickstart.md`、`specs/013-i18n-metadata/quickstart.md`、`specs/020-hot-plugin-update/quickstart.md`、`specs/033-gui-port-fallback/quickstart.md`、`specs/036-tests-and-scripts/quickstart.md`、`specs/040-release-skill-paths/quickstart.md`。
- `.dsh/skills/real-device-test/` 下有 14 处用户可见的 `bash` 调用示例：
  - `SKILL.md` 3 处。
  - `references/pitfalls.md` 1 处。
  - `scripts/browser-test.mjs` 错误提示 1 处。
  - `scripts/gui-down.sh` 用法注释与参数错误 2 处。
  - `scripts/gui-up.sh` 用法注释与参数错误 2 处。
  - `scripts/setup-env.sh` 顶部用法 2 处、参数错误 1 处、输出命令 2 处。
- `.dsh/skills/real-device-test/scripts/gui-up.sh` 第 61、100 行在脚本内部以 `bash "$SCRIPTS_DIR/gui-down.sh"` 调用清理逻辑。
- `.dsh/skills/` 中的 `speckit-worktree-create` 与 `speckit-worktree-finish` 已使用 `.specify/scripts/<name>.sh` 直接调用；`.dsh/skills/release/SKILL.md` 已使用 `.dsh/skills/release/scripts/<name>.sh` 直接调用。
- 直接调用依赖 shebang 与 git 可执行位。下列 6 个脚本在索引中的 mode 为 `100644`：`.dsh/skills/real-device-test/scripts/gui-down.sh`、`.dsh/skills/release/scripts/wait-ci-run.sh`、`.dsh/skills/release/scripts/wait-npm-version.sh`、`.specify/scripts/sync-baseline.sh`、`.specify/scripts/wait-pr-checks.sh`、`.specify/scripts/wait-pr-merge.sh`。
- 全部 `.sh` 脚本均带 shebang。`.gitattributes` 设置 `* text=auto eol=lf`，脚本行尾保持 LF。
- 仓库根目录示例统一使用仓库相对路径，例如 `.dsh/skills/real-device-test/scripts/setup-env.sh` 与 `.specify/scripts/sync-main.sh`。脚本用法注释使用仓库相对路径，参数错误提示使用实际调用路径 `$0`，从仓库根目录可直接复制执行。
- `specs/036-tests-and-scripts/quickstart.md` 的 `wait-ci-run.sh` 示例引用已失效的 `.specify/scripts/wait-ci-run.sh`，实际脚本位于 `.dsh/skills/release/scripts/wait-ci-run.sh`。
- `specs/036-tests-and-scripts/quickstart.md` 的示例使用环境变量前缀 `WORKTREE_GH="<mock-gh>" <script> ...`，去掉 `bash` 后仍保持 POSIX 环境变量赋值语法。
- 约束核对（`.specify/constitution.md`）：
  - 原则 II：禁止测试仓库或工作流 shell 脚本、静态文案；本次变更不新增单元测试，通过全仓 grep 与直接执行脚本验证。
  - 原则 V：示例路径保持仓库内相对路径，不引入本机绝对路径。
  - 原则 VII：`.dsh/skills/*/SKILL.md` 属于规范范围，直接调用保持命令片段简洁。
- `changelogs/CHANGE.0.0.4.md` 中的「上游 bash 脚本」是历史描述，`.specify/templates/tasks-template.md` 与各 spec 中的 ```bash 是 Markdown 代码块标记，均不属于脚本调用示例。

## Technical Decisions

### Decision 1: 直接调用的路径写法

- **Decision**: 文档与输出中原有仓库相对路径保持不变，仅移除 `bash ` 前缀；脚本用法注释使用仓库相对路径，参数错误提示使用实际调用路径 `$0`；本次修改涉及的失效脚本路径修正为现有路径。
- **Rationale**: 仓库根目录示例已使用带目录的相对路径，可被 shell 直接解析；`$0` 与实际调用方式一致，注释与错误提示中的命令均可从仓库根目录复制执行。
- **Alternatives considered**:
  - 全部改为绝对路径：违反原则 V 且不可移植。
  - 保留裸文件名：当前目录不在 `PATH` 时无法直接执行。

### Decision 2: 脚本可执行位

- **Decision**: 把被直接调用但索引 mode 为 `100644` 的 6 个脚本改为 `100755`。
- **Rationale**: POSIX 上直接执行依赖可执行位，否则报 Permission denied；Git 通过索引 mode 跨平台记录。
- **Alternatives considered**:
  - 保留 `bash` 前缀：与本次需求冲突。

### Decision 3: 脚本内部调用

- **Decision**: `gui-up.sh` 内部调用 `gui-down.sh` 一并改为直接执行。
- **Rationale**: `gui-down.sh` 已有 shebang 且本次会补齐可执行位，统一后仓库内不再出现 `bash <script>.sh` 调用形式。
- **Alternatives considered**:
  - 仅改文档示例：脚本内部仍残留 `bash` 调用，与统一约定不一致。
