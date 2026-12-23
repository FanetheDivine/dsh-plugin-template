# Quickstart: 发布流程轮询 npm 版本

## Prerequisites

- Node.js >= 24.9 与 npm CLI
- 在仓库根目录运行

## Validate the script with a stub npm

用临时目录中的桩 `npm` 脚本模拟 registry 返回值，通过 `NPM_BIN` 覆盖默认 `npm`。

```sh
tmp="$(mktemp -d)"
cat >"$tmp/npm" <<'EOF'
#!/usr/bin/env bash
echo "0.0.3"
EOF
chmod +x "$tmp/npm"

NPM_BIN="$tmp/npm" .specify/scripts/wait-npm-version.sh --version 0.0.3 --interval 1
```

预期：输出启动行与一致结论行，退出码 0。

覆盖场景：

1. 桩脚本依次返回旧版本与目标版本：观测到旧版本时输出一行摘要，匹配后退出 0。
2. 桩脚本始终返回旧版本：超过 `--timeout` 后输出含最后观测版本的超时行，退出非 0。
3. 桩脚本始终退出非 0 或输出空：连续错误达到 `--max-errors` 后输出错误原因，退出非 0。

## Release skill check

核对 `.dsh/skills/release/SKILL.md` 第 5 步调用 `.specify/scripts/wait-npm-version.sh`，失败处理表不再包含单次 `npm view` 重查说明。

## Quality gate

```sh
pnpm format && pnpm run full-check
```

预期：退出码 0。
