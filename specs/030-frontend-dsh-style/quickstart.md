# Quickstart: 前端 UI 遵循 DSH 原生风格约束

## 验证

1. 运行 `pnpm format && pnpm check`，全部通过。
2. 阅读 `.specify/memory/constitution.md`：
   - 存在 `### VI. 前端 UI 风格`，明确 MUST 符合 DSH 原生视觉与交互风格、SHOULD 优先在原有组件上微调并优先引用 DSH 自带组件与 CSS、例外按 Governance 在 Complexity Tracking 记录。
   - 版本号为 `2.2.0`，`Last Amended` 为 `2026-12-16`，顶部 Sync Impact Report 记录 `2.1.0 → 2.2.0` 与新增原则 VI。
3. 阅读 `docs/development.md` 的 `## 前端构建`：
   - 仅通过链接引用宪章原则 VI，无条文复述。
4. 运行 `git diff --stat main`：
   - 确认 `src/` 与 `tests/` 无改动。
   - 确认 `CHANGELOG.md` 记录本次修订。
