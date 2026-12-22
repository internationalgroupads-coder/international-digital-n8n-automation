#!/usr/bin/env python3
"""Monthly cybersecurity audit — static, read-only checks over tracked files.

Run:  python3 scripts/security-audit.py
Exit: 0 = no FAIL findings (warnings allowed), 1 = at least one FAIL.

Checks (no network, no live systems touched):
  1. Secret-shaped values in any tracked file (keys, tokens, private keys).
  2. `.env` (or variants) must never be tracked; `.env.example` values must
     stay placeholders.
  3. Docker images pinned (no `latest`/`stable`; n8n pinned to exact x.y.z).
  4. CI actions pinned to a full commit SHA (warning when only a tag).
  5. Workflow JSON ships inactive (`active` must not be true in the repo).
  6. n8n port bound to localhost only in docker-compose.yml.

This is the repeatable half of the monthly audit; the human half (repo
settings, collaborators, backup/restore test, token rotation) is the
checklist in docs/SECURITY-AUDIT-2026-12.md.
"""

import json
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

SECRET_PATTERNS = {
    "openai-style key": r"sk-(proj-)?[A-Za-z0-9_-]{20,}",
    "github token": r"gh[pousr]_[A-Za-z0-9]{30,}",
    "aws access key": r"AKIA[0-9A-Z]{16}",
    "google api key": r"AIza[0-9A-Za-z_-]{30,}",
    "slack token": r"xox[baprs]-[A-Za-z0-9-]{10,}",
    "private key block": r"BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY",
    "meta page token": r"EAA[A-Za-z0-9]{40,}",
    "telegram bot token": r"\b\d{8,10}:[A-Za-z0-9_-]{30,}\b",
    "jwt": r"eyJ[A-Za-z0-9_-]{20,}\.eyJ[A-Za-z0-9_-]{10,}",
}

# Lines that *define* a pattern (this file, tenant-isolation test) are not leaks.
PATTERN_DEFINITION_FILES = {"scripts/security-audit.py", "scripts/test-tenant-isolation.py"}

PLACEHOLDER_HINTS = re.compile(
    r"REPLACE|CHANGE|your|example|placeholder|localhost|Africa/|"
    r"^https?://(localhost|example)|^n8n$|^gpt|@example",
    re.IGNORECASE,
)

fails: list[str] = []
warns: list[str] = []


def tracked_files() -> list[str]:
    out = subprocess.check_output(["git", "ls-files"], cwd=ROOT, text=True)
    return [line for line in out.splitlines() if line]


def read(rel: str) -> str:
    try:
        return (ROOT / rel).read_text(errors="ignore")
    except OSError:
        return ""


def check_secrets(files: list[str]) -> None:
    for rel in files:
        if rel in PATTERN_DEFINITION_FILES:
            continue
        text = read(rel)
        for name, pattern in SECRET_PATTERNS.items():
            if re.search(pattern, text):
                fails.append(f"{rel}: secret-shaped value ({name})")


def check_env(files: list[str]) -> None:
    for rel in files:
        if re.fullmatch(r"\.env(\..+)?", rel) and rel != ".env.example":
            fails.append(f"{rel}: env file is tracked — secrets must never be committed")
    for line in read(".env.example").splitlines():
        match = re.match(r"^([A-Z_]+)=(.+)$", line.strip())
        if not match:
            continue
        name, value = match.groups()
        secretish = re.search(r"TOKEN|KEY|SECRET|PASSWORD", name)
        if secretish and value and not PLACEHOLDER_HINTS.search(value):
            fails.append(f".env.example: {name} does not look like a placeholder")


def check_images() -> None:
    compose = read("docker-compose.yml")
    for image in re.findall(r"^\s*image:\s*(\S+)", compose, re.MULTILINE):
        if ":" not in image or image.endswith((":latest", ":stable")):
            fails.append(f"docker-compose.yml: unpinned image {image}")
        elif image.startswith("n8nio/n8n:") and not re.fullmatch(
            r"n8nio/n8n:\d+\.\d+\.\d+", image
        ):
            fails.append(f"docker-compose.yml: n8n not pinned to exact x.y.z ({image})")
        elif not re.search(r":\d", image):
            warns.append(f"docker-compose.yml: image {image} pinned by name only")


def check_ci_actions(files: list[str]) -> None:
    for rel in files:
        if not rel.startswith(".github/workflows/"):
            continue
        for action in re.findall(r"uses:\s*(\S+)", read(rel)):
            ref = action.rsplit("@", 1)[-1] if "@" in action else ""
            if not re.fullmatch(r"[0-9a-f]{40}", ref):
                warns.append(f"{rel}: action {action} pinned by tag, not commit SHA")


def check_workflows_inactive(files: list[str]) -> None:
    for rel in files:
        if rel.startswith("workflows/") and rel.endswith(".json"):
            try:
                data = json.loads(read(rel))
            except json.JSONDecodeError:
                fails.append(f"{rel}: invalid JSON")
                continue
            if data.get("active") is True:
                fails.append(f"{rel}: ships active=true — import must start inactive")


def check_port_binding() -> None:
    compose = read("docker-compose.yml")
    for port in re.findall(r'-\s*"([^"]*5678[^"]*)"', compose):
        if not port.startswith("127.0.0.1:"):
            fails.append(f"docker-compose.yml: n8n port not localhost-only ({port})")


def main() -> int:
    files = tracked_files()
    check_secrets(files)
    check_env(files)
    check_images()
    check_ci_actions(files)
    check_workflows_inactive(files)
    check_port_binding()

    print(f"Security audit: {len(files)} tracked files scanned")
    for warning in warns:
        print(f"  WARN  {warning}")
    for failure in fails:
        print(f"  FAIL  {failure}")
    print(f"Result: {len(fails)} failure(s), {len(warns)} warning(s)")
    if fails:
        print("SECURITY AUDIT FAILED")
        return 1
    print("SECURITY AUDIT PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
