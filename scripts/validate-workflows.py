#!/usr/bin/env python3
"""Validate every n8n workflow in this repo (stdlib only — no dependencies).

Checks per workflow:
  1. Valid JSON, top-level `name` present, `nodes` is a non-empty list.
  2. Every node has id / name / type / typeVersion / parameters; ids and names unique.
  3. Every connection references an existing node; connection index is 0 or 1.
  4. No `example.com` URL anywhere (placeholder endpoints are forbidden).
  5. Every `$env.VARNAME` used (except the literal prose placeholder `VAR`)
     is declared in `.env.example`.
  6. Every Webhook node uses a valid HTTP method; (path, method) pairs are
     unique across all workflows (Meta verification GET + lead POST share a
     path on purpose — different methods, so this is allowed).
  7. No secret-shaped values: sk-..., EAA..., ghp_..., AKIA..., private keys.
  8. Nodes that need credentials (googleSheets / gmail / gmailTrigger /
     OpenAI) carry a `credentials` object (id may be null — it is filled in
     the n8n UI at setup time).
  9. Disabled nodes are allowed to be unconnected (by design — e.g. the
     optional Meta insights node in workflow 03); any other unconnected
     node is a failure. A node with no incoming AND no outgoing connection
     that is not disabled is a failure.

Also (if PyYAML is installed) checks docker-compose.yml parses.

Usage:  python3 scripts/validate-workflows.py
Exit code 0 = no failures (warnings do not fail the run).
Run it after every workflow edit, and in CI (see .github/workflows/ci.yml).
"""
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WF_DIR = ROOT / "workflows"
ENV_FILE = ROOT / ".env.example"

ALLOWED_METHODS = {"GET", "POST", "PUT", "PATCH", "DELETE", "HEAD"}
CRED_TYPES = ("googleSheets", "gmail", "gmailTrigger", "openAi")
SECRET_PATTERNS = [
    (r"sk-[A-Za-z0-9]{20,}", "OpenAI-style key (sk-...)"),
    (r"EAA[A-Za-z0-9]{10,}", "Meta token (EAA...)"),
    (r"ghp_[A-Za-z0-9]{20,}", "GitHub token (ghp_...)"),
    (r"github_pat_[A-Za-z0-9_]{20,}", "GitHub fine-grained token"),
    (r"AKIA[0-9A-Z]{16}", "AWS key (AKIA...)"),
    (r"-----BEGIN [A-Z ]*PRIVATE KEY-----", "private key block"),
]
ENV_RE = re.compile(r"\$env\.([A-Z0-9_]+)")

failures = []
warnings = []


def fail(wf, msg):
    failures.append(f"{wf}: FAIL — {msg}")


def warn(wf, msg):
    warnings.append(f"{wf}: WARN — {msg}")


def declared_env_vars():
    names = set()
    for line in ENV_FILE.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^([A-Z0-9_]+)=", line.strip())
        if m:
            names.add(m.group(1))
    return names


def walk_strings(obj):
    """Yield every string value in a parsed JSON document."""
    if isinstance(obj, str):
        yield obj
    elif isinstance(obj, list):
        for item in obj:
            yield from walk_strings(item)
    elif isinstance(obj, dict):
        for value in obj.values():
            yield from walk_strings(value)


def check_workflow(path, env_vars, webhook_keys):
    wf = path.name
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        fail(wf, f"invalid JSON: {exc}")
        return
    if not isinstance(data, dict):
        fail(wf, "top level is not a JSON object")
        return
    if not data.get("name"):
        fail(wf, "missing top-level 'name'")
    nodes = data.get("nodes")
    if not isinstance(nodes, list) or not nodes:
        fail(wf, "'nodes' is missing or empty")
        return

    names, ids = {}, {}
    for node in nodes:
        if not isinstance(node, dict):
            fail(wf, f"node is not an object: {node!r}")
            continue
        for key in ("id", "name", "type", "typeVersion", "parameters"):
            if key not in node:
                fail(wf, f"node {node.get('name', '?')!r} missing {key!r}")
        nid, nname = node.get("id"), node.get("name")
        if nid in ids:
            fail(wf, f"duplicate node id {nid!r}")
        if nname in names:
            fail(wf, f"duplicate node name {nname!r}")
        ids[nid] = names[nname] = node
        if node.get("typeVersion") == 1:
            warn(
                wf,
                f"node {nname!r} declares typeVersion 1 — importable but "
                "deprecated; confirm in n8n at import time (see TESTING.md).",
            )
        ntype = str(node.get("type", ""))
        if any(t in ntype for t in CRED_TYPES) and "credentials" not in node:
            fail(wf, f"node {nname!r} ({ntype}) has no 'credentials' object")
        if node.get("type") == "n8n-nodes-base.webhook":
            method = node.get("parameters", {}).get("httpMethod", "")
            if method not in ALLOWED_METHODS:
                fail(wf, f"webhook {nname!r} has invalid httpMethod {method!r}")
            key = (node.get("parameters", {}).get("path", ""), method)
            if key in webhook_keys:
                fail(wf, f"duplicate webhook (path, method) {key}")
            webhook_keys.add(key)

    # connections
    connections = data.get("connections", {})
    connected = set()
    for src, branches in connections.items():
        if src not in names:
            fail(wf, f"connection source {src!r} is not a node")
            continue
        for branch in (branches.get("main") or []):
            for link in branch:
                tgt = link.get("node")
                if tgt not in names:
                    fail(wf, f"connection {src!r} -> unknown node {tgt!r}")
                elif link.get("index") not in (0, 1):
                    fail(wf, f"connection {src!r} -> {tgt!r} bad index {link.get('index')!r}")
                else:
                    connected.add(src)
                    connected.add(tgt)
    for node in nodes:
        nname = node.get("name")
        if nname not in connected and not node.get("disabled"):
            fail(wf, f"node {nname!r} is unconnected (and not disabled)")

    # strings: placeholders, env vars, secrets
    text = path.read_text(encoding="utf-8")
    if "example.com" in text:
        fail(wf, "contains example.com URL (placeholder endpoint)")
    for var in sorted(set(ENV_RE.findall(text))):
        if var == "VAR":  # prose placeholder in descriptions, not a real variable
            continue
        if var not in env_vars:
            fail(wf, f"uses $env.{var} but it is not declared in .env.example")
    for pattern, label in SECRET_PATTERNS:
        if re.search(pattern, text):
            fail(wf, f"possible secret value found: {label}")
    if not data.get("description"):
        warn(wf, "no top-level description (credentials/env should be documented there)")


def main():
    env_vars = declared_env_vars()
    if not env_vars:
        print("ERROR: could not read .env.example")
        return 2
    webhook_keys = set()
    files = sorted(WF_DIR.glob("*.json"))
    if not files:
        print("ERROR: no workflow JSON files found")
        return 2
    for path in files:
        check_workflow(path, env_vars, webhook_keys)

    # docker-compose.yml parses (best effort — PyYAML may be absent)
    try:
        import yaml

        yaml.safe_load((ROOT / "docker-compose.yml").read_text(encoding="utf-8"))
        print("docker-compose.yml: YAML parse OK")
    except ImportError:
        warnings.append("compose: WARN — PyYAML not installed, YAML check skipped")
    except Exception as exc:  # noqa: BLE001
        failures.append(f"docker-compose.yml: FAIL — YAML parse error: {exc}")

    print(f"\nWorkflows checked: {len(files)}")
    for line in failures:
        print(f"  {line}")
    for line in warnings:
        print(f"  {line}")
    print(f"\nResult: {len(failures)} failure(s), {len(warnings)} warning(s)")
    if failures:
        print("VALIDATION FAILED")
        return 1
    print("VALIDATION PASSED")
    return 0


if __name__ == "__main__":
    sys.exit(main())
