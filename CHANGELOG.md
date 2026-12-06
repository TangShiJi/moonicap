# Changelog

## 0.1.1 - 2026-12-06

- Restore the GitHub Docs copyright and complete MIT notice for the adapted Copilot setup workflow, both inline and in LICENSES/GitHubDocs-MIT.txt.
- Clarify file-level license scope in NOTICE, README and the application; original protocol code remains Apache-2.0.
- Guard the known third-party notices in CI and before publication; audit actual package contents.
- Protocol APIs and behavior are unchanged. Preserve the historical 0.1.0 verification evidence.

## 0.1.0 - 2026-12-02

- Add bounded ICAP/1.0 codec, binary encapsulation and fragmented/multi-message input.
- Add Preview, 100 Continue, ieof, 204 negotiation and client transaction lifecycle.
- Add OPTIONS capabilities, policy selection, expiry and HTTP hop-by-hop preparation.
- Add transport callback driver with explicit IO errors and read budgets.
- Preserve header octets, quoted chunk extensions and body trailers.
- Add 24 four-target tests, three runnable examples, mutation checks, benchmark and independent c-icap interoperability.
