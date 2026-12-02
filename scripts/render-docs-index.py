#!/usr/bin/env python3
"""Render the tables in docs/index.md from each doc's YAML front matter.

Every doc directly in docs/ (except index.md), and the README.md of every folder in docs/, starts with:

    ---
    group: <one of GROUPS>
    summary: "<what you'll find in it>"
    ---

A folder is listed once, linked as the folder, using its README.md's front matter.

Run from the repo root: python3 scripts/render-docs-index.py
Everything in docs/index.md above the MARKER line is kept; everything below is regenerated.
"""
import pathlib, re, sys

DOCS = pathlib.Path("docs")
INDEX = DOCS / "index.md"
GROUPS = ["Start here", "How we work", "Agents and access", "Decisions"]
MARKER = "<!-- Generated from each doc's front matter by scripts/render-docs-index.py. Edit the docs, not this section. -->"


def front_matter(path):
    text = path.read_text()
    m = re.match(r"---\n(.*?)\n---\n", text, re.S)
    if not m:
        return None
    fields = {}
    for line in m.group(1).splitlines():
        key, _, value = line.partition(":")
        fields[key.strip()] = value.strip().strip('"').replace('\\"', '"')
    return fields


def main():
    docs, errors = {g: [] for g in GROUPS}, []
    entries = [(p, p.name) for p in sorted(DOCS.glob("*.md")) if p != INDEX]
    entries += [(d / "README.md", d.name + "/") for d in sorted(DOCS.iterdir()) if d.is_dir()]
    for path, rel in entries:
        fm = front_matter(path) if path.exists() else None
        if not fm or fm.get("group") not in GROUPS or not fm.get("summary"):
            errors.append(f"{rel}: needs front matter with a summary and a group from {GROUPS}")
            continue
        docs[fm["group"]].append((rel, fm["summary"]))
    if errors:
        sys.exit("\n".join(errors))

    head = INDEX.read_text().split(MARKER)[0].rstrip("\n")
    out = [head, "", MARKER]
    for group in GROUPS:
        if not docs[group]:
            continue
        out += ["", f"## {group}", "", "| Document | Summary |", "|---|---|"]
        out += [f"| [{rel}]({rel}) | {summary} |" for rel, summary in docs[group]]
    INDEX.write_text("\n".join(out) + "\n")


if __name__ == "__main__":
    main()
