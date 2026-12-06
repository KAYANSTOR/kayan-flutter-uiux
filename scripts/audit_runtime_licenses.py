#!/usr/bin/env python3
"""Inventory resolved package licenses; do not infer legal compatibility."""
import hashlib
import json
from pathlib import Path
from urllib.parse import unquote, urlparse
import sys

app = Path(sys.argv[1]).resolve()
config = app / ".dart_tool/package_config.json"
deps = json.loads((app / ".dart_tool/runtime-deps.json").read_text())
packages = {p["name"]: p for p in deps["packages"]}
config_packages = json.loads(config.read_text())["packages"]
records = []
for item in config_packages:
    name = item["name"]
    dep = packages.get(name, {})
    source = dep.get("source", "unknown")
    uri = urlparse(item["rootUri"])
    if uri.scheme == "file":
        root = Path(unquote(uri.path))
    elif not uri.scheme:
        root = (config.parent / unquote(uri.path)).resolve()
    else:
        raise ValueError("Unsupported package root URI: " + uri.scheme)
    if source in ("sdk", "root", "path"):
        continue
    files = sorted(p for p in root.iterdir()
                   if p.is_file() and p.name.lower().startswith(
                       ("license", "licence", "copying", "notice")))
    records.append({"name": name, "version": dep.get("version"),
                    "source": source, "kind": dep.get("kind"),
                    "notices": [{"file": p.name,
                                 "sha256": hashlib.sha256(p.read_bytes()).hexdigest()}
                                for p in files]})
records.sort(key=lambda row: row["name"])
missing = [row["name"] for row in records if not row["notices"]]
print(json.dumps({"packages": records, "missing_notices": missing,
                  "scope": "All resolved external packages, including development dependencies. "
                           "Presence and hashes are not a legal compatibility review."},
                 indent=2))
if missing:
    print("Missing license/notice files: " + ", ".join(missing), file=sys.stderr)
    sys.exit(1)
