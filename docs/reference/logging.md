> 单源真理：本文件是 LiveHub 日志规范（级别、事件名、脱敏、core/ArkTS 约定）的唯一权威来源，其他文档只引用不复述。

# 日志规范

一句话定位：日志用**英文结构化消息**、稳定事件名 `domain.event`、四级（ERROR/WARN/INFO/DEBUG）；**禁止输出密钥、Token、用户隐私**；core 走 hilog（tag `LiveHub`），ArkTS 统一走 `Logger.ets`。

## 1. 日志级别

| 级别 | 用途 | 示例场景 |
|------|------|---------|
| `ERROR` | 操作失败、需关注 | 转换失败、文件写入错误 |
| `WARN` | 可恢复异常、降级 | 元数据缺失但有默认值、权限临时失败后重试 |
| `INFO` | 关键业务里程碑 | 开始转换、转换完成、检测到格式 |
| `DEBUG` | 诊断细节（默认关闭） | 中间路径、参数快照 |

规则：生产构建默认 `INFO`；`DEBUG` 需显式开启，禁止把 `DEBUG` 当 `INFO` 用。

## 2. 消息与事件名

- 消息体：**英文**，结构化（键值对或固定模板），不拼接大段自由文本。
- 事件名：稳定、可检索的 `domain.event` 形式，**不随文案变动**。

| 部分 | 含义 | 示例 |
|------|------|------|
| `domain` | 模块域 | `detection`、`conversion`、`metadata`、`ffmpeg`、`napi`、`ui` |
| `event` | 动作/结果 | `started`、`succeeded`、`failed`、`skipped` |

示例事件名：`conversion.started`、`conversion.failed`、`detection.matched`、`metadata.parse_failed`。

✅ 正确：
```
event=conversion.failed code=3002 format=apple->google duration_ms=412
```
❌ 错误：
```
转换失败了，因为文件打不开 😢
```
（中文、无事件名、无 code、带情绪化内容）

## 3. 禁止内容（硬红线）

日志**绝不允许**出现：

| 禁止项 | 说明 |
|--------|------|
| 密钥 / Token / 证书 | API key、OAuth token、签名 |
| 用户隐私 | GPS 坐标、通讯录、账号、设备唯一标识 |
| 文件内容 | 图片/视频字节、EXIF 原始值中的个人信息 |
| 完整绝对路径 | 可脱敏为仅保留文件名或 `<path>` 占位 |

### 脱敏规则

- 路径：只保留文件名或末尾一段，如 `/data/.../IMG_0001.heic` → `IMG_0001.heic`。
- 标识：UUID/ID 若非必要不打印；确需打印则截断（如取前 8 位）。
- 参数：只打印枚举/长度/时长等非敏感标量。

## 4. 平台实现约定

### core（C++，`livehub-core`）

- HarmonyOS 下经 hilog 输出，**tag 固定 `LiveHub`**。
- 事件名与 code 必须与错误码一致（见 [error-handling.md](./error-handling.md)），日志必带 `code=`。
- 预留结构化输出（键值对），便于后续切换到 JSON 行格式。

### ArkTS（`livehub-harmonyos`）

- **统一走 `entry/src/main/ets/utils/Logger.ets`**，禁止页面/服务直接调用 `hilog`。
- `Logger` 提供 `info/warn/error/debug`，内部封装 hilog（`TAG='LiveHub'`）。
- 业务代码只调用 `Logger.xxx(...)`，消息同样遵循英文 + 事件名 + 脱敏。

```ts
// ✅ 正确
Logger.error('event=conversion.failed code=3002 format=apple->google');

// ❌ 错误：直接调 hilog、中文、无事件名
hilog.error(0x0001, 'LiveHub', '转换失败');
```

## 5. 与错误处理的衔接

- 任何 `ERROR` 日志必须携带错误码 `code=`，且 code 来自单一来源 [error-handling.md](./error-handling.md) 的 `error_codes.h`。
- 禁止在日志里"吞掉"异常后继续（静默 catch）——见 [error-handling.md](./error-handling.md)。

## 6. 常见坑

- **事件名随手改**：事件名是检索契约，改名会打断告警/看板；不改文案语义就别改事件名。
- **把路径整段打出来**：泄露隐私且冗长；务必脱敏。
- **ArkTS 里绕过 Logger**：破坏 tag/级别统一，禁止。
- **ERROR 无 code**：排障时无法定位，必须带 code。
- **DEBUG 当 INFO 刷屏**：生产只到 INFO。
