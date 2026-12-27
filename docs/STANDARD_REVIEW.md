# 标准兼容性与公开安装复核：0.1.4

0.1.5 补充 `decode_required_headers`，额外检查 RFC 4.4.1/4.7 必需头；原 decode 的兼容行为不变。IPv6 括号内地址增加数值结构校验，非法字面量拒绝。新会话网络验证与 CLI 黑盒路径见 REVIEW_GUIDE.md。下文保留 0.1.4 的历史复核。

依据 [RFC 3507](https://www.rfc-editor.org/rfc/rfc3507.html) 重新核对客户端声明的交付范围，检查合法接受、违规拒绝和完整交互，不以本库编码后再解码作为唯一依据。

## 修复前后的实测

在 0.1.3 实现上加入八组测试，结果为 40 项中 8 项失败。原始输出保留于 evidence/standards-unit-baseline-0.1.3.txt。修复后四目标 debug/release 各 40 项通过。独立原始报文增至 45 条，旧 0.1.3 CLI 有 3 个不符，修复版为 0，报告分别见 evidence/wire-review-baseline-0.1.3.json 和 evidence/wire-review-0.1.4.json。

| 依据 / 检查点 | 原问题及修复后的行为 |
|---|---|
| 4.3.2 扩展方法、4.10.2 Methods | 合法扩展方法不会导致整份 OPTIONS 能力被拒绝；implemented methods 和 extension_methods 分开保留，后者不代表支持执行 |
| 文件类型传输策略 | 服务端给 JPG，调用端传 jpg 或 JPG 均命中 ignore；其他扩展名仍走默认完整传输 |
| 4.4.1 方法对应布局 | REQMOD/RESPMOD 会话拒绝 opt-body，OPTIONS 会话仍可接受带类型说明的 opt-body |
| 4.8.2 满足请求 | REQMOD 可返回 HTTP 403 等错误响应；携带 HTTP 200 成功响应头时拒绝，RESPMOD 的 HTTP 200 不受此规则影响 |
| 资源预算一致性 | max_chunk=2、Preview=3 时正常生成多个预览块，后续续传也遵守同一限制 |
| 4.2 URI 端口、RFC 2396 scheme | 空端口使用默认 1344（包括 IPv6）；ICAP scheme 不区分大小写；端口越界与错误转义仍拒绝 |
| 4.4.2 HTTP 封装 | prepare_http 拒绝坏 HTTP 起始行和非法 Connection 字段名；合法 Connection 列表的空成员被忽略，指定字段被移除 |
| 分块编码与 trailer | 公开 encode_chunks 同样拒绝会冲突的 framing trailer，合法 X-Checksum trailer 保留 |

新增的 standard_review_wbtest.mbt 同时检查正例与反例。CI 的外部消费者把这八组行为放入独立新模块，依赖只通过 `moon add TangShiJi/moonicap@0.1.4` 安装，不使用本地路径或本仓库的协议实现。与内部自测分开报告。

## 表示与兼容边界

协议库是客户端内核，不是整个 RFC 的服务端实现或严格报文认证器。decode 不知道当前请求方法，返回 consumed 允许调用者处理后续报文；事务语义必须通过 ClientSession/exchange 校验，不能把 decode 成功当作允许上传。

有明确的互操作宽容：允许 OPTIONS 请求、100、204、错误响应省略 Encapsulated；成功的客户端结果必须有合法 ISTag，100/错误响应可缺失 ISTag。RFC 4.4.1/4.7 的通用措辞更严格，本库不把这些宽容称为严格合规。URI userinfo 当前明确拒绝，不能描述为 RFC 禁止 userinfo；认证策略由宿主负责。只实现 OPTIONS、REQMOD、RESPMOD 的调用，不执行元数据中未实现的扩展方法；206、TLS、连接池、无限正文流式处理仍不在交付范围内。

Capabilities 新增 extension_methods 字段；直接构造该公开结构的 0.x 调用者需要补此字段。其他函数签名不变。

## 发布与复现

最低编译器仍为 moonc 1.0.0-rc3。运行 README 的检查、debug/release 测试和三个示例；独立报文运行 `python scripts/check_wire_corpus.py --cli <CLI路径>`。真实 c-icap TCP 互操作由 CI 执行。发布状态、原始注册中心响应及外部消费者工作流结果追加到 RELEASE_EVIDENCE.md，不将发布请求成功等同于公开安装成功。
