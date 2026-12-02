# 可复现的性能基线

2026-12-02，Windows x64、MoonBit native Release。benchmarks/codec 先生成一个含 HTTP 请求头和二进制正文的 REQMOD 消息，再完整解码 100000 次，累加 consumed 防止空循环；此基线包括进程启动，不包括构建，不代表大文件或网络吞吐。

`moon build --target native --release benchmarks/codec` 后运行生成的 codec.exe，由操作系统 Stopwatch 计时。五次墙钟耗时 2183.84、1617.60、1576.79、1580.95、1594.84 ms，中位数 1594.84 ms，约 62702 次解码/秒。保留首次慢样本；没有做跨语言或同机同数据的参考实现性能比较，因此不宣称更快。

内存和时间的后续优化目标是消除增量缓冲的重复解析、减少字段复制；优化必须维持拆分输入、二进制与反例回归，不靠放宽协议检查取得速度。
