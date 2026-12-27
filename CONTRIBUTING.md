# Contributing

Use a MoonBit toolchain with moonc >= 1.0.0-rc3 and run the commands in [Testing](docs/TESTING.md).

For framing changes, add a minimal wire fixture with its expected result and consumed offset. Cover fragmented inputs and native and portable targets. Run `moon info` and `moon fmt` to update interfaces and formatting.

Document extension-specific behavior separately from RFC 3507 behavior. For performance changes, run the protocol tests and the [codec benchmark](docs/BENCHMARKS.md) with a repeatable workload. Update the README and API documentation when changing public interfaces.
