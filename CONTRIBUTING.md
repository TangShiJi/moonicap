# Contributing

Run the commands in docs/ACCEPTANCE.md with a current MoonBit toolchain. Add a minimal wire fixture and expected error/consumed offset when fixing framing; test split inputs and both native and portable backends. Update moon info and formatting before submitting.

Do not weaken protocol checks to accommodate an undocumented vendor extension. Record any extension and compatibility mode separately. Performance changes require the existing semantic regressions and a repeatable benchmark. Public API changes require README and interface updates.
