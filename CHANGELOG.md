# Changelog

## 0.1.5 - 2026-12-27

- Add decode_required_headers for explicitly checking RFC 3507 mandatory headers while preserving interoperable decoding.
- Add transaction CLI replay to drive ClientSession on actual c-icap TCP traffic; retain the independent codec checks.
- Add 17 CLI black-box checks, malformed IPv6 literal rejection, and three new core regression groups.
- Return declared CLI errors for malformed URIs and argument counts rather than panicking.
- Preserve the Sans-I/O library scope and publish the new API for external consumers.

## 0.1.4 - 2026-12-27

- Preserve advertised extension methods and match Transfer-* extensions consistently.
- Reject opt-body in adaptation transactions and non-error HTTP satisfaction of REQMOD.
- Respect max_chunk for initial Preview as well as continuation.
- Accept empty URI ports and case-insensitive ICAP schemes.
- Validate HTTP preparation and reject forbidden framing trailers in the public chunk writer.
- Add eight paired standards regression groups and nine independent raw wire cases.
- Repeat the eight regression groups against the publicly installed package.

## 0.1.3 - 2026-12-27

- Enforce the whole-body budget before starting a Preview transaction.
- Respect the configured maximum chunk size when sending the continuation.
- Add three resource-boundary and host-failure tests; reproduce two failures before fixing them.
- Verify with moonc 1.0.0-rc3 and add a compiler minimum gate to CI and publication.
- Run debug and release tests for all four targets in CI.

## 0.1.2 - 2026-12-07

- Fix legal repeated list headers losing later method capabilities and accept empty quoted ISTag values.
- Reject malformed encapsulated HTTP start lines and malformed/oversized ISTags.
- Reject incomplete bytes after a final transaction response before returning its result.
- Use explicit SP/HT trimming and validate raw header controls before normalization; preserve existing valid behavior.
- Add 36 independently specified wire fixtures, paired valid/invalid cases and a recorded 0.1.1 source baseline with eight mismatches, rather than relying on encoder/decoder roundtrips alone.
- Keep MIT notice checks and independent c-icap integration; verify public package installation again for this release.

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
