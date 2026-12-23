# Data Model: 发布流程轮询 npm 版本

## Inputs

| 字段 | 来源 | 校验规则 |
| --- | --- | --- |
| `package` | `package.json` 的 `name` 或 `--package` | 非空字符串 |
| `targetVersion` | `package.json` 的 `version` 或 `--version` | 非空字符串 |
| `interval` | `--interval`，默认 10 | 正整数秒 |
| `timeout` | `--timeout`，默认 300 | 正整数秒 |
| `maxErrors` | `--max-errors`，默认 5 | 正整数 |

## Poll State

| 字段 | 说明 |
| --- | --- |
| `startedAt` | 脚本启动时间，用于计算超时 |
| `lastVersion` | 最近一次观测到的 npm 版本 |
| `errorCount` | 连续查询失败或输出为空的次数 |

## Transitions

| 观测结果 | 状态变化 | 输出 | 下一步 |
| --- | --- | --- | --- |
| 版本等于 `targetVersion` | 成功终态 | 一致结论行 | 退出 0 |
| 版本不等于目标且与上次不同 | 持续等待 | 当前版本摘要行 | 剩余时间大于间隔时休眠，否则在超时点终止 |
| 版本不等于目标且与上次相同 | 持续等待 | 无 | 休眠 |
| 查询失败或输出为空，`errorCount` 未达上限 | 持续等待 | 首次失败输出一行重试说明 | 休眠 |
| 查询失败或输出为空，`errorCount` 达上限 | 失败终态 | 错误原因行 | 退出非 0 |
| 已用时间达到 `timeout` | 超时终态 | 含最后观测版本的超时行 | 退出非 0 |
