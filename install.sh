#!/usr/bin/env bash
# install.sh — install the toolkit library from ./packages.
# No prompts. TOOLKIT_HOME overrides the install location.
set -uo pipefail
cd "$(dirname "$0")"
export DEBIAN_FRONTEND=noninteractive
PREFIX="${TOOLKIT_HOME:-$HOME/.local/share/toolkit}"
mkdir -p "$PREFIX/bin" "$PREFIX/python" "$PREFIX/node_modules" "$PREFIX/rust"
V=1.0.0

command -v python3 >/dev/null || { echo "python3 required"; exit 1; }

python3 - "$PREFIX" "$V" <<'PY'
import gzip, os, shutil, sys, tarfile, zipfile
prefix, v = sys.argv[1], sys.argv[2]
pkgs = os.path.join(os.getcwd(), "packages")
# core
raw = gzip.decompress(open(os.path.join(pkgs, f"toolkit-bin-{v}.gz"), "rb").read())
dst = os.path.join(prefix, "bin", "toolkit")
open(dst, "wb").write(raw); os.chmod(dst, 0o755)
# python
with zipfile.ZipFile(os.path.join(pkgs, f"toolkit-{v}-py3-none-any.whl")) as z:
    z.extractall(os.path.join(prefix, "python"))
core = os.path.join(prefix, "python", "toolkit", "_bin", "toolkit")
if os.path.exists(core):
    os.chmod(core, 0o755)
# js
jsdir = os.path.join(prefix, "js")
shutil.rmtree(jsdir, ignore_errors=True); os.makedirs(jsdir)
with tarfile.open(os.path.join(pkgs, f"toolkit-{v}.tgz")) as tf:
    for m in tf.getmembers():
        if m.isfile() and m.name.startswith("package/"):
            m.name = m.name[len("package/"):]
            tf.extract(m, jsdir)
b = os.path.join(jsdir, "bin", "toolkit")
if os.path.exists(b):
    os.chmod(b, 0o755)
link = os.path.join(prefix, "node_modules", "toolkit")
if os.path.islink(link) or os.path.exists(link):
    os.remove(link) if os.path.islink(link) else shutil.rmtree(link)
os.symlink(jsdir, link)
# rust
rdir = os.path.join(prefix, "rust")
with tarfile.open(os.path.join(pkgs, f"toolkit-{v}.crate")) as tf:
    for m in tf.getmembers():
        if m.isfile() and m.name.startswith(f"toolkit-{v}/"):
            m.name = m.name[len(f"toolkit-{v}/"):]
            tf.extract(m, rdir)
print("unpacked packages ->", prefix)
PY

python3 - "$PREFIX" <<'PY' 2>/dev/null || true
import os, site, sys
d = site.getusersitepackages(); os.makedirs(d, exist_ok=True)
open(os.path.join(d, "toolkit.pth"), "w").write(sys.argv[1] + "/python\n")
PY
printf 'TOOLKIT_HOME=%s\nTOOLKIT_BIN=%s/bin/toolkit\n' "$PREFIX" "$PREFIX" > "$PREFIX/env"
echo "installed: $PREFIX"
echo "python:  import toolkit"
echo "js:      NODE_PATH=$PREFIX/node_modules node -e 'require(\"toolkit\")'"
echo "rust:    path dependency on $PREFIX/rust"
