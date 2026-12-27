# 从公开安装到完整交互

使用 `moonc >= 1.0.0-rc3`，在一个全新的空目录执行：

```sh
moon new . --user example --name icap_demo
moon add TangShiJi/moonicap@0.1.5
```

新建 `verify` 目录，创建两个文件。`verify/moon.pkg` 内容：

```moonbit
import { "TangShiJi/moonicap" @icap }
pkgtype(kind: "executable")
```

`verify/main.mbt` 内容：

```moonbit
///|
fn main raise {
  let request = @icap.message(
    Request(Reqmod, "icap://scanner.example/scan"),
    headers=[("Host", "scanner.example")],
    body_kind=RequestBody,
    body=b"abcdef",
  )
  let responses = [
    b"ICAP/1.0 100 Continue\r\n\r\n",
    b"ICAP/1.0 204 No Content\r\nISTag: \"v1\"\r\n\r\n",
  ]
  let sent : Array[Bytes] = []
  let outcome = @icap.exchange(
    request,
    () => Ok(responses.remove(0)),
    wire => { sent.push(wire); Ok(()) },
    preview=Some(3),
  ).unwrap()
  assert_eq(outcome, Unchanged)
  assert_eq(sent.length(), 2)
  assert_eq(@icap.decode(sent[0]).unwrap().message.body, b"abc")
  assert_eq(sent[1], b"3\r\ndef\r\n0\r\n\r\n")
  println("Preview abc -> 100 Continue -> suffix def -> 204 Unchanged")
}
```

执行：

```sh
moon check --target all --deny-warn
moon run --target native verify
```

应看到 `Preview abc -> 100 Continue -> suffix def -> 204 Unchanged`。断言验证预览为前三字节、续传仅包含剩余字节，最终结果为未修改。

本示例使用预设响应，写回调收集编码字节。接入服务时，由宿主建立 TCP/TLS 并设置超时，将 write 回调写入连接，将 read 回调读取的原始 Bytes 返回，连接失败返回 Err。`Unchanged` 表示保留原始内容。

HTTP 响应适配和服务能力协商示例位于 [examples/proxy_response](../examples/proxy_response/main.mbt) 和 [examples/service_options](../examples/service_options/main.mbt)。c-icap TCP 集成命令见 [测试说明](TESTING.md)。
