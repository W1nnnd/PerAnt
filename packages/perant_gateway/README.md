# perant_gateway

支持 OpenAI 格式的 Chat Completions 与 Responses 的 Dart HTTP/SSE 传输包，采用 [MIT 许可证](LICENSE)。

网关独立使用 `gateway-v<包版本>` 标记源码，版本号取自本目录的 `pubspec.yaml`。`0.1.2` 更新许可和随包文件，与 `0.1.1` 使用相同的传输接口及行为。[gateway-v0.1.2 源码](https://github.com/W1nnnd/PerAnt/tree/gateway-v0.1.2/packages/perant_gateway)

## 已实现

- 流式 UTF-8、CRLF、注释和多行 SSE 解析，以及事件/工具参数大小限制。
- 文本增量、完整工具提案、正常完成、用户取消和中断错误。
- Chat 多轮所需的 assistant/工具/推理扩展字段；Responses 原生 output 上下文。原始元数据只作为内存数据返回，不自动持久化或记录。
- 可注入 `http.Client` 的请求取消、连接/空闲超时、HTTP 错误脱敏和固定文本连接测试。
- HTTPS 默认；本机 loopback HTTP 可用于开发。禁止自动跟随重定向，避免凭据转发给其他入口。

## 使用边界

`GatewayToolCall` 只是模型提出的调用，**本包从不执行工具**。调用方仍须校验参数、授权、文件范围和任务状态。只有收到终止标记才返回 `GatewayCompleted`；断流不会被误认为任务已完成。

输入通过 `GatewayRequest.input` 保留各协议的原生消息或 Item。`GatewayCompleted.continuation` 在 Chat 模式包含 `assistantMessage`，在 Responses 模式包含完整 `response`，供调用方按该协议继续上下文。不要将两种协议的历史直接混用。

API Key 通过 `stream`/`testConnection` 参数注入，不写入 `GatewayConfiguration`。请求头中的其他敏感认证方式不属于此版接口；配置头只接受非敏感扩展字段。异常不会包含服务原始响应、地址或 Key。

连接测试向选定服务发送固定的 “Reply with the single word OK.”。`dart test` 使用模拟 HTTP 客户端和本机回环服务，测试凭据由用例提供。

## 真实服务检查

`tool/live_check.dart` 对两个协议都检查 5 项能力，包括连接、首轮回答、依据上文回答追问、提出 `read_note` 调用、读回测试便签中的口令。Chat Completions 回放原始 assistant 消息，Responses 回放原始 `output` 条目，并用原 `call_id` 交回 `function_call_output`。便签内容固定在内存中。命令显示实际通过项数，只有 `5/5` 才成功退出。

真实服务检查从环境变量读取 Key。使用计费端点时，服务商会按实际请求计费。

```sh
cd packages/perant_gateway
PERANT_LIVE_API_KEY=… PERANT_LIVE_MODEL=deepseek-chat ../../tool/dartw run tool/live_check.dart
```

`PERANT_LIVE_BASE_URL` 默认使用 DeepSeek。指定 `PERANT_LIVE_PROTOCOL=responses` 可切换协议，`PERANT_LIVE_VERBOSE=1` 可查看首轮回答和回放字段。请求被拒绝时，命令会显示 HTTP 状态码和服务返回的错误说明。

| 实测环境 | 协议 | 通过项数 |
| --- | --- | --- |
| 2026-11-28，0.1.1，本机 llama.cpp b12816，Qwen3-VL-8B-Instruct Q4_K_M | Chat Completions | 5/5 |
| 同一服务和模型 | Responses | 5/5 |
| 2026-11-16，DeepSeek `deepseek-chat` | Chat Completions | 5/5 |

这个包不包含任务编排、云端授权 UI、凭据持久化、供应商自动回退、工具执行循环或文件处理。

## 协议依据

- [OpenAI 工具调用](https://developers.openai.com/api/docs/guides/function-calling)
- [Chat Completions 流事件](https://developers.openai.com/api/reference/resources/chat/subresources/completions/streaming-events)
- [Responses 流事件](https://developers.openai.com/api/reference/resources/responses/streaming-events)

部分 OpenAI 模型的工具调用要求 Responses。兼容服务的具体参数与能力应由上层供应商预设指定，不能仅凭地址或模型列表认定完整兼容。
