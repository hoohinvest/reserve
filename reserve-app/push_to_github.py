#!/usr/bin/env python3
"""
Push reserve-app to GitHub via REST API.
Usage: python push_to_github.py [GITHUB_TOKEN]
Or: set GITHUB_TOKEN=your_token && python push_to_github.py
"""

import base64
import os
import sys
from pathlib import Path

REPO_OWNER = "hoohinvest"
REPO_NAME = "reserve"
BRANCH = "main"

IGNORE = {"node_modules", "dist", ".git", "push_to_github.py", "push-to-github.js"}


def get_all_files(root: Path, base: str = "") -> list[str]:
    files = []
    for p in (root / base).iterdir() if base else root.iterdir():
        rel = f"{base}/{p.name}" if base else p.name
        if p.name in IGNORE:
            continue
        if p.is_dir():
            files.extend(get_all_files(root, rel))
        else:
            files.append(rel)
    return files


def get_file_sha(token: str, path: str) -> str | None:
    import urllib.request

    req = urllib.request.Request(
        f"https://api.github.com/repos/{REPO_OWNER}/{REPO_NAME}/contents/{path}?ref={BRANCH}",
        headers={
            "Accept": "application/vnd.github.v3+json",
            "Authorization": f"Bearer {token}",
        },
    )
    try:
        with urllib.request.urlopen(req) as r:
            data = __import__("json").loads(r.read().decode())
            return data.get("sha")
    except Exception:
        return None


def create_or_update_file(token: str, path: str, content: bytes, sha: str | None) -> None:
    import json
    import urllib.request

    body = {
        "message": f"Update {path}" if sha else f"Add reserve app: {path}",
        "content": base64.b64encode(content).decode("utf-8"),
        "branch": BRANCH,
    }
    if sha:
        body["sha"] = sha

    req = urllib.request.Request(
        f"https://api.github.com/repos/{REPO_OWNER}/{REPO_NAME}/contents/{path}",
        data=json.dumps(body).encode("utf-8"),
        headers={
            "Accept": "application/vnd.github.v3+json",
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
        },
        method="PUT",
    )
    with urllib.request.urlopen(req) as r:
        r.read()


def main() -> None:
    token = sys.argv[1] if len(sys.argv) > 1 else os.environ.get("GITHUB_TOKEN")
    if not token:
        print("Usage: python push_to_github.py <GITHUB_TOKEN>")
        print("   Or: set GITHUB_TOKEN=your_token")
        print("\nCreate a token at: https://github.com/settings/tokens")
        print("Required scope: repo (Full control of private repositories)")
        sys.exit(1)

    root = Path(__file__).resolve().parent
    files = get_all_files(root)
    print(f"Pushing {len(files)} files to {REPO_OWNER}/{REPO_NAME}...")

    for path in files:
        full_path = root / path
        content = full_path.read_bytes()
        sha = get_file_sha(token, path)
        create_or_update_file(token, path, content, sha)
        print(f"  ✓ {path}")

    print(f"\nDone! https://github.com/{REPO_OWNER}/{REPO_NAME}")


if __name__ == "__main__":
    main()
