#!/usr/bin/env python3
"""Builds index.json from the header block of every script in scripts/.

  tools/index.py          write index.json
  tools/index.py --check  fail if index.json is out of date or a header is bad

Irkki reads index.json to list the official scripts and to verify a download
against its sha256 before loading it.
"""
import hashlib, json, pathlib, re, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
HEADER = re.compile(r"\A--\[\[irkki\n(.*?)\n\]\]", re.S)
REQUIRED = ("name", "version", "description")


def value(text):
    text = text.strip()
    if text.startswith("["):
        return re.findall(r'"([^"]*)"', text)
    return text.strip('"')


def entry(path):
    data = path.read_bytes()
    m = HEADER.match(data.decode("utf-8"))
    if not m:
        raise SystemExit(f"{path.name}: no --[[irkki ... ]] header")
    fields = {}
    for line in m.group(1).splitlines():
        if "=" in line:
            k, v = line.split("=", 1)
            fields[k.strip()] = value(v)
    for key in REQUIRED:
        if not fields.get(key):
            raise SystemExit(f"{path.name}: header is missing {key}")
    if fields["name"] != path.stem:
        raise SystemExit(f"{path.name}: header name {fields['name']!r} must match the file name")
    return {
        "name": fields["name"],
        "version": fields["version"],
        "description": fields["description"],
        "permissions": fields.get("permissions", []),
        "hosts": fields.get("hosts", []),
        "path": f"scripts/{path.name}",
        "sha256": hashlib.sha256(data).hexdigest(),
    }


def build():
    scripts = [entry(p) for p in sorted((ROOT / "scripts").glob("*.lua"))]
    return json.dumps({"version": 1, "scripts": scripts}, indent=2) + "\n"


if __name__ == "__main__":
    text = build()
    target = ROOT / "index.json"
    if "--check" in sys.argv:
        if not target.exists() or target.read_text() != text:
            raise SystemExit("index.json is out of date: run tools/index.py")
        print("index.json is up to date")
    else:
        target.write_text(text)
        print(f"wrote index.json with {len(json.loads(text)['scripts'])} scripts")
