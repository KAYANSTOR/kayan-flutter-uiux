#!/usr/bin/env python3
"""Rank local skills by simple exact-token matching; no network."""
import argparse
import json
import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

def select(query, limit=5):
    records = json.loads((ROOT / "catalogs/toolkit-skills.json").read_text(encoding="utf-8"))
    words = set(re.findall(r"[\w]+", query.lower()))
    aliases = {"عربي": "arabic", "العربية": "arabic", "ازرار": "buttons", "أزرار": "buttons", "حركة": "motion", "مساعد": "assistant", "زجاج": "glass"}
    words |= {aliases[w] for w in words if w in aliases}
    ranked = []
    for record in records:
        tokens = set(re.findall(r"[\w]+", " ".join([record["name"], record["description"], *record["keywords"]]).lower()))
        score = len(tokens & words)
        if score:
            ranked.append((score, record["name"], record["path"]))
    return [path for _, _, path in sorted(ranked, key=lambda x: (-x[0], x[1]))[:limit]]

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("query")
    parser.add_argument("--limit", type=int, default=5)
    args = parser.parse_args()
    for path in select(args.query, max(1, args.limit)):
        print(path)

