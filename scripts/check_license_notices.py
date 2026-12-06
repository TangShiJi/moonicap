"""Guard the exact retained GitHub Docs license and per-file distribution notice.

This checks a known third-party copy, not a general copyright clearance tool.
"""
import hashlib
from pathlib import Path

root = Path(__file__).resolve().parents[1]
license_path = root / 'LICENSES/GitHubDocs-MIT.txt'
payload = license_path.read_bytes().replace(b'\r\n', b'\n')
# GitHub Docs LICENSE-CODE blob verified on 2026-12-06. Pin the actual notice
# rather than silently substituting a generic MIT text without attribution.
blob = b'blob ' + str(len(payload)).encode() + b'\0' + payload
assert hashlib.sha1(blob).hexdigest() == '6bc46813523b6b375bd5c31e2b8c2d5a6a4f55e9', 'upstream license copy changed; re-audit its provenance'
license_text = payload.decode('utf-8').splitlines()
workflow = (root / '.github/workflows/copilot-setup-steps.yml').read_text(encoding='utf-8')
comments = [line[2:] if line.startswith('# ') else '' for line in workflow.splitlines() if line.startswith('#')]
assert '\n'.join(license_text) in '\n'.join(comments), 'workflow must carry the complete license for standalone copies'
assert '# SPDX-License-Identifier: MIT' in workflow
notice = (root / 'NOTICE').read_text(encoding='utf-8')
assert '.github/workflows/copilot-setup-steps.yml' in notice
assert 'LICENSES/GitHubDocs-MIT.txt' in notice
assert 'Copyright 2026 GitHub' in notice
print('GitHub Docs MIT attribution, full license and standalone workflow notice verified')
