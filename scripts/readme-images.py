#!/usr/bin/env python3
"""Compile every README example marked `<!-- bild: name -->` against this
checkout (installed as @preview/computo in a temporary package path) and write
docs/images/<name>.png. Fails if an example does not compile.

Usage: scripts/readme-images.py [--typst typst] [--check]   (--check: no images)
"""
import argparse, pathlib, re, subprocess, sys, tempfile, tomllib

root = pathlib.Path(__file__).resolve().parent.parent
ap = argparse.ArgumentParser()
ap.add_argument("--typst", default="typst")
ap.add_argument("--check", action="store_true")
args = ap.parse_args()

version = tomllib.load(open(root / "typst.toml", "rb"))["package"]["version"]
readme = (root / "README.md").read_text()
# a fence of three or four backticks; four when the example contains a raw block
examples = [(n, w, b) for n, w, _, b in re.findall(
    r"<!-- bild: ([\w-]+)(?: width=(\S+))? -->\n(`{3,4})typst\n(.*?)\n\3(?!`)", readme, re.S)]
blocks = [b for _, b in re.findall(r"(?m)^(`{3,4})typst\n(.*?)\n\1(?!`)", readme, re.S)]
failed = 0
with tempfile.TemporaryDirectory() as tmp:
    pkg = pathlib.Path(tmp) / "packages" / "preview" / "computo"
    pkg.mkdir(parents=True)
    (pkg / version).symlink_to(root)
    work = pathlib.Path(tmp) / "work"
    work.mkdir()
    out_dir = root / "docs" / "images"
    out_dir.mkdir(parents=True, exist_ok=True)
    for i, block in enumerate(blocks):
        name, width = next(((n, w or "auto") for n, w, b in examples if b == block), (f"block-{i}", "auto"))
        src = work / f"{name}.typ"
        src.write_text(f"#set page(width: {width}, height: auto, margin: 8pt)\n" + block)
        target = (out_dir / f"{name}.png") if (not args.check and not name.startswith("block-")) else (work / f"{name}.png")
        r = subprocess.run([args.typst, "compile", "--package-path", str(pathlib.Path(tmp) / "packages"),
                            "--root", str(work), "--ppi", "144", str(src), str(target)],
                           capture_output=True, text=True)
        if r.returncode != 0:
            failed += 1
            print(f"FAIL {name}:\n{r.stderr}")
        else:
            print(f"ok   {name}")
sys.exit(1 if failed else 0)
