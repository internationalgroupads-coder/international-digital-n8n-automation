#!/usr/bin/env python3
"""Tenant isolation tests for international-digital-n8n-automation.

Verifies that agency workflows (01-08) contain no Dr Mona references,
that the Dr Mona workflow (09) uses only Dr Mona credentials, that no
workflow leaks secrets or placeholder domains, and that webhook paths
are distinct per tenant.

Stdlib only. Run from repo root:
    python3 scripts/test-tenant-isolation.py
Exit 0 on pass, non-zero on fail. Prints PASS/FAIL per check.
"""

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
WORKFLOWS_DIR = ROOT / "workflows"
TENANTS_FILE = ROOT / "config" / "tenants.json"

EXPECTED_TENANTS = {"international_agency", "dr_mona_mubarak"}
AGENCY_WORKFLOWS = [f"0{i}-" for i in range(1, 9)]  # 01- ... 08-
DR_MONA_WORKFLOW = "09-dr-mona-page-auto-reply.json"
AGENCY_PATHS = {"new-lead", "meta-leads", "incoming-message"}
DR_MONA_PATH = "dr-mona-messenger"
SECRET_PATTERNS = ["example.com", "sk-", "ghp_", "EAA", "BEGIN PRIVATE KEY"]

results = []


def check(name, ok, detail=""):
    results.append((name, ok))
    print(f"{'PASS' if ok else 'FAIL'}: {name}" + (f" — {detail}" if detail else ""))


def load_workflow(path):
    """Return (parsed_json, raw_text) for a workflow file."""
    text = path.read_text(encoding="utf-8")
    return json.loads(text), text


def collect_paths(node, found):
    """Recursively collect every string value under a 'path' key."""
    if isinstance(node, dict):
        for key, value in node.items():
            if key == "path" and isinstance(value, str):
                found.add(value)
            else:
                collect_paths(value, found)
    elif isinstance(node, list):
        for item in node:
            collect_paths(item, found)


def main():
    # ---- (a) tenants.json loads, exactly the 2 expected tenants ----------
    try:
        tenants_data = json.loads(TENANTS_FILE.read_text(encoding="utf-8"))
    except Exception as exc:  # noqa: BLE001 - report as failed check
        check("(a) tenants.json is valid JSON", False, str(exc))
        print(f"\n{sum(1 for _, ok in results if not ok)} check(s) FAILED")
        return 1

    check("(a) tenants.json is valid JSON", True)
    tenants = tenants_data.get("tenants", {})
    check(
        "(a) exactly the 2 expected tenants",
        set(tenants) == EXPECTED_TENANTS,
        f"found: {sorted(tenants)}",
    )

    emails = [t.get("contact", {}).get("email") for t in tenants.values()]
    phones = [t.get("contact", {}).get("phone") for t in tenants.values()]
    websites = [t.get("website") for t in tenants.values()]
    check("(a) tenant emails are distinct", len(set(emails)) == len(emails), str(emails))
    check("(a) tenant phones are distinct", len(set(phones)) == len(phones), str(phones))
    check(
        "(a) tenant websites are distinct",
        len(set(map(str, websites))) == len(websites),
        str(websites),
    )

    # ---- load all workflow files (json + raw text) -----------------------
    workflow_files = sorted(WORKFLOWS_DIR.glob("*.json"))
    parsed = {}
    raw = {}
    for path in workflow_files:
        try:
            parsed[path.name], raw[path.name] = load_workflow(path)
        except Exception as exc:  # noqa: BLE001
            check(f"workflow {path.name} parses as JSON", False, str(exc))
    check(
        "all workflow files parse as JSON",
        len(parsed) == len(workflow_files) and len(workflow_files) > 0,
        f"{len(parsed)}/{len(workflow_files)} parsed",
    )

    agency_files = [n for n in parsed if any(n.startswith(p) for p in AGENCY_WORKFLOWS)]
    check(
        "(b) agency workflows 01-08 present",
        len(agency_files) == 8,
        f"found {len(agency_files)}: {sorted(agency_files)}",
    )

    # ---- (b) agency workflows contain no Dr Mona references -------------
    forbidden = ["DRMONA_", "mona", "drmubarak", "353851796263"]
    for fname in sorted(agency_files):
        text = raw[fname]
        hits = [pat for pat in forbidden if pat.lower() in text.lower()]
        check(f"(b) {fname} has no Dr Mona references", not hits, f"found: {hits}" if hits else "")

    # ---- (c) workflow 09 uses only Dr Mona credentials -------------------
    if DR_MONA_WORKFLOW not in raw:
        check(f"(c) {DR_MONA_WORKFLOW} exists", False)
    else:
        text09 = raw[DR_MONA_WORKFLOW]
        check(
            "(c) 09 has no $env.GOOGLE_SHEET_LEADS_ID",
            "$env.GOOGLE_SHEET_LEADS_ID" not in text09,
        )
        check(
            "(c) 09 has no bare $env.META_PAGE_ACCESS_TOKEN",
            re.search(r"\$env\.META_PAGE_ACCESS_TOKEN(?!_)", text09) is None,
        )
        check(
            '(c) 09 has no "International Digital"',
            "International Digital" not in text09,
        )
        check(
            "(c) 09 contains $env.DRMONA_GOOGLE_SHEET_ID",
            "$env.DRMONA_GOOGLE_SHEET_ID" in text09,
        )
        check(
            "(c) 09 contains $env.DRMONA_META_PAGE_ACCESS_TOKEN",
            "$env.DRMONA_META_PAGE_ACCESS_TOKEN" in text09,
        )

    # ---- (d) no secrets / placeholder domains in any workflow -----------
    for fname in sorted(raw):
        text = raw[fname]
        hits = [pat for pat in SECRET_PATTERNS if pat in text]
        check(f"(d) {fname} has no secret-like patterns", not hits, f"found: {hits}" if hits else "")

    # ---- (e) webhook paths distinct per tenant ---------------------------
    # A workflow may reference its own webhook path in more than one node,
    # so dedupe per file; paths must not be shared between files/tenants.
    paths_by_file = {}
    for fname, data in parsed.items():
        found = set()
        collect_paths(data, found)
        paths_by_file[fname] = found

    all_paths = [p for paths in paths_by_file.values() for p in paths]
    seen_in_files = {}
    shared = set()
    for fname, paths in paths_by_file.items():
        for p in paths:
            if p in seen_in_files and seen_in_files[p] != fname:
                shared.add(p)
            seen_in_files.setdefault(p, fname)
    check(
        "(e) no webhook path is shared between workflow files",
        not shared,
        f"shared: {sorted(shared)}" if shared else f"paths: {sorted(set(all_paths))}",
    )

    dr_mona_paths = paths_by_file.get(DR_MONA_WORKFLOW, set())
    check(
        f"(e) Dr Mona path '{DR_MONA_PATH}' exists in workflow 09",
        DR_MONA_PATH in dr_mona_paths,
        f"09 paths: {sorted(dr_mona_paths)}",
    )
    agency_paths_found = set().union(
        *(paths for fname, paths in paths_by_file.items() if fname != DR_MONA_WORKFLOW)
    )
    check(
        "(e) Dr Mona path differs from agency paths",
        DR_MONA_PATH not in agency_paths_found
        and AGENCY_PATHS.issubset(agency_paths_found),
        f"agency paths: {sorted(agency_paths_found)}",
    )

    failed = sum(1 for _, ok in results if not ok)
    print(f"\n{len(results) - failed}/{len(results)} checks passed")
    if failed:
        print(f"{failed} check(s) FAILED")
        return 1
    print("All tenant isolation checks passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
