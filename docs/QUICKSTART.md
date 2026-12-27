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

应看到 `Preview abc -> 100 Continue -> suffix def -> 204 Unchanged`。断言同时验证预览是前三字节、续传只包含剩余字节、最终结果为未修改，避免只看打印一行就判断协议成功。

本示例不访问服务器，读回调明确提供两条模拟响应；写回调收集实际编码字节。真实接入时由宿主建立 TCP/TLS、设置超时，将 write 回调写入连接，将 read 回调读取的原始 Bytes 返回，连接失败应返回 Err。`Unchanged` 仅表示服务未修改内容，不能解释成文件安全。

实际外部服务验证由仓库 CI 安装 c-icap 并运行九个 TCP 场景；详见 [发布与安装记录](RELEASE_EVIDENCE.md)。更改后的 HTTP 响应、服务能力到期与错误处理示例见仓库 examples/proxy_response、examples/service_options 和标准复核测试。
