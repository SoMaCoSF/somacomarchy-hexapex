#!/usr/bin/env python3
# Ghost Catalog: SOM-DOC-11163 | somacomarchy.hexapex | SoMaCoSF
"""Shared hexapex content-contract helpers (hexapex.content/1).

Imported by the hexapex verbs and the test suite. The contract is
the single source both seats consume: this repo is canonical, the
web scaffold deploys a sha-verified mirror.
"""

import hashlib
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
PLUGIN_DIR = os.path.dirname(HERE)
CONTENT_PATH = os.path.join(PLUGIN_DIR, "content", "hexapex-content.json")
STATE_DIR = os.path.join(
    os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state"),
    "omarchy", "somacomarchy-hexapex")


def load_content(path=None):
    with open(path or CONTENT_PATH, "rb") as fh:
        raw = fh.read()
    return json.loads(raw.decode("utf-8")), raw


def content_facts(path=None):
    """(sha256, element_count, root_id, sample_gloss) for a contract
    file. sample_gloss is the gloss of element `rex` — the canary the
    update-loop exercise reads back through the probe."""
    data, raw = load_content(path)
    elements = data.get("elements") or []
    by_id = {e.get("id"): e for e in elements}
    sample = (by_id.get("rex") or {}).get("gloss")
    return {
        "sha256": hashlib.sha256(raw).hexdigest(),
        "elements": len(elements),
        "root": data.get("root"),
        "contract": data.get("contract"),
        "sampleGloss": sample,
    }


def validate(data):
    """Every child resolves, every element is reachable from the
    root, ids are unique. Returns a list of problems ([] = sound).
    A direction that lands nowhere is a build failure, not a note."""
    problems = []
    elements = data.get("elements") or []
    by_id = {}
    for e in elements:
        eid = e.get("id")
        if not eid:
            problems.append("element without id")
            continue
        if eid in by_id:
            problems.append(f"duplicate id: {eid}")
        by_id[eid] = e
        if not e.get("name"):
            problems.append(f"{eid}: no name")
        if not e.get("gloss"):
            problems.append(f"{eid}: no gloss")
    root = data.get("root")
    if root not in by_id:
        problems.append(f"root {root!r} not an element")
        return problems
    for e in elements:
        for child in e.get("children") or []:
            if child not in by_id:
                problems.append(f"{e.get('id')}: child {child!r} does not resolve")
    seen, stack = set(), [root]
    while stack:
        cur = stack.pop()
        if cur in seen:
            continue
        seen.add(cur)
        stack.extend((by_id.get(cur) or {}).get("children") or [])
    for eid in by_id:
        if eid not in seen:
            problems.append(f"{eid}: unreachable from root")
    return problems


def version_key(text):
    parts = []
    for piece in str(text or "0").split("."):
        digits = ""
        for ch in piece:
            if ch.isdigit():
                digits += ch
            else:
                break
        parts.append(int(digits) if digits else 0)
    return parts


def compare_versions(a, b):
    ka, kb = version_key(a), version_key(b)
    width = max(len(ka), len(kb))
    ka += [0] * (width - len(ka))
    kb += [0] * (width - len(kb))
    if ka < kb:
        return "available"
    if ka > kb:
        return "ahead"
    return "current"
