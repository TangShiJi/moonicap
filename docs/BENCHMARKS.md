# 性能测量

`benchmarks/codec` 生成一条含 HTTP 请求头和二进制正文的 REQMOD 消息，解码 100000 次并累加 consumed。输出 `decoded bytes=13700000`。

## 构建与运行

```sh
moon build --target native --release benchmarks/codec
moon run --target native --release benchmarks/codec
```

测量时先构建，再直接执行构建产物，记录五次进程墙钟耗时并取中位数。Windows PowerShell 示例：

```powershell
1..5 | ForEach-Object {
  $timer = [System.Diagnostics.Stopwatch]::StartNew()
  & .\_build\native\release\build\benchmarks\codec\codec.exe
  if ($LASTEXITCODE -ne 0) { throw 'benchmark failed' }
  $timer.Stop()
  $timer.Elapsed.TotalMilliseconds
}
```

记录操作系统、处理器、`moon version --all`、构建模式及输入规模。每次测量包含进程启动和解码循环，构建在计时前完成。该基准衡量内存中的完整小报文解码；网络传输、大文件和增量分片可单独设置负载测量。

修改编解码器后，先运行 [核心路径测试](TESTING.md)，再用相同环境与负载测量。
