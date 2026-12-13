#!/usr/bin/env python3
"""Offline QA contact sheet for VQ10 native captures; no resampling or edits."""
import argparse
import hashlib
import html
from pathlib import Path
import struct

VARIANTS = ("A-baseline", "B-restrained", "C-atmospheric", "A-return")

def review(root: Path) -> Path:
    manifest = root / "manifest.sha256"
    hashes = {}
    for line in manifest.read_text(encoding="utf-8").splitlines():
        digest, name = line.split("  ", 1)
        hashes[name] = digest
    sections = []
    for width, height in ((1280,720),(960,540)):
        for state in ("prep","combat"):
            paths = [f"{width}/{state}-{v}.png" for v in VARIANTS]
            for name in paths:
                data = (root / name).read_bytes()
                if hashlib.sha256(data).hexdigest() != hashes.get(name):
                    raise ValueError(f"Manifest mismatch: {name}")
                if data[:8] != b"\x89PNG\r\n\x1a\n" or data[12:16] != b"IHDR" or struct.unpack(">II",data[16:24]) != (width,height):
                    raise ValueError(f"Invalid native PNG: {name}")
            label = f"{width}×{height} / {state}"
            buttons = "".join(f'<button type="button" data-src="{html.escape(p)}">{v}</button>' for p,v in zip(paths,VARIANTS))
            sections.append(f'<section><h2>{label}</h2><div>{buttons}</div><p class="label">A-baseline</p><div class="view"><img src="{paths[0]}" width="{width}" height="{height}" alt="{label}"></div><p>PNG bytes A / A-return identical: {hashes[paths[0]] == hashes[paths[3]]} (not a decoded pixel comparison).</p></section>')
    out = root / "review.html"
    out.write_text("""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Misdeal VQ10 native review</title><style>body{background:#191817;color:#eee;font:16px system-ui;margin:24px}section{margin:32px 0}button{margin:4px;padding:9px;background:#333;color:#eee;border:1px solid #777;cursor:pointer}.view{overflow:auto}img{display:block;max-width:none}button:focus{outline:2px solid #d2aa74}</style><h1>Misdeal VQ10 — original native frames</h1><p>Switch between A/B/C/A-return at identical geometry. Images displayed at intrinsic resolution, no applied filter. Scroll horizontally on narrow screens. All 16 PNG file hashes and dimensions checked.</p>""" + "".join(sections) + """<script>document.querySelectorAll("section").forEach(s=>{const im=s.querySelector("img"),label=s.querySelector(".label");s.querySelectorAll("button").forEach(b=>{const preload=new Image();preload.src=b.dataset.src;b.addEventListener("click",()=>{im.src=b.dataset.src;label.textContent=b.textContent;});});});</script></html>""", encoding="utf-8")
    return out

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("root", type=Path, help="Extracted vq10-lighting-native artifact root")
    print(review(parser.parse_args().root))
