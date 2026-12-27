"""Reject compilers older than the December contest's 1.0.0-rc3 floor."""
import argparse
import json
import re
import subprocess
from pathlib import Path


def supported(version):
    match = re.search(r"\bv?(\d+)\.(\d+)\.(\d+)(?:-([\w.-]+))?(?:\+|\s|$)", version)
    if not match:
        return False
    core = tuple(int(match[i]) for i in (1, 2, 3))
    if core != (1, 0, 0):
        return core > (1, 0, 0)
    prerelease = match[4]
    if prerelease is None:
        return True
    rc = re.fullmatch(r"rc(\d+)", prerelease)
    return rc is not None and int(rc[1]) >= 3


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--report")
    args = parser.parse_args()
    version = subprocess.check_output(["moonc", "-v"], text=True).strip()
    report = {"compiler": version, "minimum": "1.0.0-rc3", "passed": supported(version)}
    if args.report:
        path = Path(args.report)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(report))
    raise SystemExit(0 if report["passed"] else 1)


if __name__ == "__main__":
    main()
