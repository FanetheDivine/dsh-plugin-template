---
name: speckit-intake
description: 把用户提出的缺陷与新需求记为 issue，判定后分流到 speckit-converge 或 speckit-specify。流程途中收到报告、需要改判或撤回时使用。
compatibility: Requires spec-kit project structure with .specify/ directory
metadata:
  author: dsh-plugin-template
  source: local
---

# Issue Intake

## User Input

```text
$ARGUMENTS
```

You **MUST** consider the user input before proceeding (if not empty).

## Prerequisite

Run `.specify/scripts/bash/check-prerequisites.sh --json --paths-only` from the repository root and take `FEATURE_DIR`. The record file is `FEATURE_DIR/issues.md`.
