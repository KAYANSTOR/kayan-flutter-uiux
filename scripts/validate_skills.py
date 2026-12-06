#!/usr/bin/env python3
import json
from pathlib import Path
root = Path(__file__).resolve().parents[1]
records = json.loads((root / "catalogs/toolkit-skills.json").read_text(encoding="utf-8"))
names = set()
for entry in records:
    name = entry["name"]
    assert name not in names, f"duplicate {name}"
    names.add(name)
    text = (root / entry["path"]).read_text(encoding="utf-8")
    assert text.startswith("---\nname: " + name + "\n"), name
    assert "## Acceptance and verification" in text, name
    assert (root / "packages" / entry["package"] / "pubspec.yaml").is_file(), name
assert len(names) == 80, len(names)
assert len(list((root / "skills/flutter").glob("*/SKILL.md"))) == len(names)
print(f"Validated {len(names)} skills")

