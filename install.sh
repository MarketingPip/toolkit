#!/usr/bin/env bash
# install.sh — install the toolkit library from ./packages.
# No prompts. TOOLKIT_HOME overrides the install location.
set -euo pipefail
cd "$(dirname "$0")"

PREFIX="${TOOLKIT_HOME:-$HOME/.local/share/toolkit}"
VERSION="$(head -1 VERSION | tr -d ' \t\r\n')"

command -v python3 >/dev/null || { echo "python3 required"; exit 1; }

mkdir -p "$PREFIX/bin" "$PREFIX/python" "$PREFIX/js" \
         "$PREFIX/node_modules" "$PREFIX/rust"

# Core binary.
gzip -dc "packages/toolkit-bin-$VERSION.gz" > "$PREFIX/bin/toolkit"
chmod +x "$PREFIX/bin/toolkit"

# Python package (wheel).
python3 -m zipfile -e packages/toolkit-"$VERSION"-*.whl "$PREFIX/python"
chmod +x "$PREFIX/python/toolkit/_bin/toolkit" 2>/dev/null || true

# JavaScript package (npm tarball).
tar -xzf "packages/toolkit-$VERSION.tgz" -C "$PREFIX/js" --strip-components=1
chmod +x "$PREFIX/js/bin/toolkit" 2>/dev/null || true
ln -sfn "$PREFIX/js" "$PREFIX/node_modules/toolkit"

# Rust package (crate tarball).
tar -xzf "packages/toolkit-$VERSION.crate" -C "$PREFIX/rust" --strip-components=1
chmod +x "$PREFIX/rust/bin/toolkit" 2>/dev/null || true

# Make `import toolkit` work for the current user.
SITE_PACKAGES="$(python3 -m site --user-site 2>/dev/null || true)"
mkdir -p "$SITE_PACKAGES"
printf '%s\n' "$PREFIX/python" > "$SITE_PACKAGES/toolkit.pth"

printf 'TOOLKIT_HOME=%s\nTOOLKIT_BIN=%s/bin/toolkit\n' "$PREFIX" "$PREFIX" \
  > "$PREFIX/env"

echo "installed: $PREFIX"
echo "python:  import toolkit"
echo "js:      NODE_PATH=$PREFIX/node_modules node -e 'require(\"toolkit\")'"
echo "rust:    path dependency on $PREFIX/rust"
