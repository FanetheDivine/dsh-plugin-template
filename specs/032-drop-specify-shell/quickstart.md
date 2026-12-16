# Quickstart: 精简 `.specify/` 外壳验收

在 worktree 根目录运行。

1. 布局：`git ls-files .specify` 恰好列出 13 个文件：`constitution.md`、`worktree-config.yml`、`templates/` 下 5 个、`scripts/` 下 6 个。
2. 旧路径引用：以下命令无输出。

   ```sh
   git grep -n -E '\.specify/(memory|extensions|integrations|workflows|scripts/bash|init-options|integration\.json|feature\.json)|extensions\.yml' -- . ':!specs' ':!changelogs'
   ```

3. hook 文本：`git grep -n -E 'extensions\.yml|hooks\.|before_specify|after_implement' -- .dsh/skills` 无输出。
4. 源码未改：`git diff main -- src/` 无输出。
5. 质量门禁：`pnpm format && pnpm full-check` 退出码为 0。
6. 主流程：`AGENTS.md` 的 `## 主流程` 表第 1 步为 `speckit-worktree-create`，步骤 2–8 依次为 specify、clarify、plan、tasks、analyze、implement、worktree-finish。
7. 定位：在本 worktree 按 `speckit-plan` 的步骤定位，得到 `specs/032-drop-specify-shell/`。
