> 单源真理：本文件是 LiveHub 错误码与异常传递规范的唯一权威来源，其他文档只引用不复述。

# 错误处理

一句话定位：错误码**单一来源**是 `livehub-core/include/livehub/error_codes.h`；C++ → NAPI → ArkTS **逐层透传并保留 code**；**禁止静默 catch**；用户可见消息本地化；日志必带 code。

## 1. 单一来源

- 唯一权威：`livehub-core/include/livehub/error_codes.h` 的 `enum ErrorCode`。
- 其他任何模块（NAPI、ArkTS、UI）**不得自造错误码**，只能引用/透传。
- 新增错误码只改这一个文件，并同步到 [logging.md](./logging.md) 的事件实践。

## 2. 错误分类

| 分类 | 码段 | 典型码 | 含义 |
|------|------|--------|------|
| `input` | 5000 | 5001 `ERR_INVALID_PARAMETER`、5002 `ERR_NULL_POINTER` | 调用方传参非法 |
| `io` | 1000 | 1001–1008（不存在/打开/读写/权限/过大/磁盘满/占用） | 文件系统 I/O |
| `detection` | 2000 | 2001 `ERR_INVALID_FORMAT`、2003 `ERR_NOT_MOTION_PHOTO`、2004 `ERR_TAIL_METADATA_INVALID` | 格式识别/解析 |
| `conversion` | 3000 | 3001 `ERR_XMP_WRITE_FAILED`、3002 `ERR_CONVERT_FAILED`、3004 `ERR_APP1_INSERT_FAILED` | 转换/元数据写入 |
| `oom` | 4000 | 4001 `ERR_MEMORY_ALLOC_FAILED`、4002 `ERR_BUFFER_OVERFLOW` | 内存不足/溢出 |
| `permission` | 6000 | 6001 `ERR_PHOTO_PERMISSION_REVOKED`、6002 `ERR_BACKGROUND_TASK_TIMEOUT`、6003 `ERR_SHARE_TARGET_REJECTED` | 权限/系统限制 |
| `unknown` | 9999 | 9999 `ERR_UNKNOWN` | 兜底，未分类 |

辅助码段（透传语义）：`7000` 任务状态（`TASK_CANCELLED=7001`、`TASK_PAUSED=7002`）、`8000` NAPI 边界（`ERR_NAPI_CALL_FAILED=8001`、`ERR_NAPI_ASYNC_CALLBACK_FAILED=8002`）。`SUCCESS=0`。

## 3. 逐层透传（保留 code）

```
C++ core (ErrorCode)
   → NAPI 边界：失败时返回/回调携带原始 code（不吞、不改）
   → ArkTS (LiveHubNative)：解析出 code + message
   → UI：根据 code 展示本地化文案，日志记录 code
```

规则：

- **每一层都保留原始 `code`**，不得改写成新码（除非确属该层新增的错误，如 `ERR_NAPI_CALL_FAILED`）。
- NAPI 层捕获 core 异常时，必须把 `ErrorCode` 映射进返回结构，而非返回通用失败。
- ArkTS 侧把 code 原样带进错误对象，UI/日志都从该 code 取值。

## 4. 禁止静默 catch

- ❌ 禁止 `catch (...) {}` / `catch (e) {}` 后不处理、不记录、不返回。
- ✅ 捕获后必须：**记录日志（带 code）+ 向上传递或降级并说明**。
- 允许降级的场景（如可选元数据缺失）须 `WARN` 记录并给出默认值，且在注释/日志说明原因。

## 5. 用户消息本地化

- 面向用户的消息**与错误码解耦**：code 稳定，文案可本地化。
- 用户可见文案走资源（多语言），**不在 core/NAPI 里硬编码中文**。
- 映射示例：`3002` → 资源串 `error_conversion_failed` → 中文「转换失败，请检查源文件后重试」。

## 6. 日志衔接

- 每个错误日志必须带 `code=`，事件名见 [logging.md](./logging.md)（如 `conversion.failed code=3002`）。
- 禁止日志与返回的 code 不一致。

## 7. 示例

### C++ 返回

```cpp
// core：返回原始错误码，不吞
if (!openFile(path)) {
  return ErrorCode::ERR_FILE_OPEN_FAILED;  // 1002
}
```

### NAPI 透传

```cpp
// NAPI 边界：保留 core 的 code
ErrorCode code = converter.convert(in, out);
if (code != ErrorCode::SUCCESS) {
  napi_value result;
  napi_create_int32(env, static_cast<int32_t>(code), &result);
  // 原样带出，不替换为通用失败
  return result;
}
```

### ArkTS 使用

```ts
// ✅ 正确：保留 code，日志带 code，UI 用 code 取本地化文案
const code = result.code;
Logger.error(`event=conversion.failed code=${code}`);
showError($r(`app.string.error_${code}`));

// ❌ 错误：吞掉错误、丢 code
try { await convert(); } catch (e) { /* 什么都不做 */ }
```

## 8. 常见坑

- **各层自造码**：同一失败在不同层出现不同 code，无法排障；只认 `error_codes.h`。
- **catch 后返回 `ERR_UNKNOWN`**：丢失真实分类；透传原始 code。
- **UI 硬编码中文**：破坏本地化；走资源 + code 映射。
- **日志 code 与返回 code 不符**：排查误导；保证一致。
- **新增码只改一处遗漏**：记得同步 enum 与 `errorCodeToString`。
