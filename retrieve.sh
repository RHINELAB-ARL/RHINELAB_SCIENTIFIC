#!/usr/bin/env bash
set -euo pipefail

WORKDIR="${1:-./d2l-reference}"
mkdir -p "$WORKDIR"/{repos,runtime_wheels}
cd "$WORKDIR"

# 1. Base Sphinx theme (Jinja2 templates, raw SCSS/JS, CardDirective)
git clone --depth=1 https://github.com/mli/mx-theme.git repos/mx-theme

# 2. Book build engine (tab sync directives, Sphinx conf.py generator, LaTeX classes)
git clone --depth=1 https://github.com/d2l-ai/d2l-book.git repos/d2l-book

# 3. Sparse checkout of d2l-en (only config, static overrides, frontpage, post_latex)
git clone --depth=1 --filter=blob:none --sparse https://github.com/d2l-ai/d2l-en.git repos/d2l-en
git -C repos/d2l-en sparse-checkout set config.ini static setup.py chapter_preliminaries

# 4. Extract compiled CSS/JS/templates from PyPI wheels without running npm build
python3 -m venv .venv
.venv/bin/pip install --quiet --upgrade pip
.venv/bin/pip install --quiet mxtheme d2lbook

.venv/bin/python - <<'PY'
import pathlib, shutil, mxtheme, d2lbook

out = pathlib.Path("runtime_wheels")
for pkg in (mxtheme, d2lbook):
    src = pathlib.Path(pkg.__file__).parent
    dst = out / pkg.__name__
    if dst.exists():
        shutil.rmtree(dst)
    shutil.copytree(src, dst)
    print(f"Extracted {pkg.__name__} -> {dst}")
PY

echo "Complete. All d2l.ai source and compiled theme files saved under: $(pwd)"