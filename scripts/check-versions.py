#!/usr/bin/env python3
import json
import subprocess
import sys
from pathlib import Path

root = Path(__file__).resolve().parent.parent


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def git_tree(port):
    result = subprocess.run(
        ["git", "-C", str(root), "rev-parse", f"HEAD:ports/{port}"],
        capture_output=True,
        text=True,
    )
    return result.stdout.strip() if result.returncode == 0 else None


def main():
    baseline = load(root / "versions" / "baseline.json")["default"]
    errors = []
    for port_dir in sorted(p for p in (root / "ports").iterdir() if p.is_dir()):
        port = port_dir.name
        manifest = load(port_dir / "vcpkg.json")
        version = next(manifest[k] for k in ("version", "version-semver", "version-date", "version-string") if k in manifest)
        port_version = manifest.get("port-version", 0)
        history = load(root / "versions" / f"{port[0]}-" / f"{port}.json")["versions"]
        latest = history[0]

        if version not in latest.values() or latest.get("port-version", 0) != port_version:
            errors.append(f"{port}: versions file does not start with {version}#{port_version}")
        if latest["git-tree"] != git_tree(port):
            errors.append(f"{port}: git-tree mismatch (commit the port, then update versions)")
        if baseline.get(port) != {"baseline": version, "port-version": port_version}:
            errors.append(f"{port}: baseline.json is not {version}#{port_version}")

    print("\n".join(errors) if errors else "OK")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
