#!/usr/bin/env bash
# proof.sh — install, import, fetch, exit clean.
set -uo pipefail
cd "$(dirname "$0")"
PREFIX="${TOOLKIT_HOME:-$HOME/.local/share/toolkit}"
fail=0

TOOLKIT_HOME="$PREFIX" ./install.sh >/dev/null || fail=1
echo "version $("$PREFIX/bin/toolkit" --version) (VERSION file: $(head -1 VERSION))"

echo "== python =="
PYTHONPATH="$PREFIX/python" python3 - <<'PY' || fail=1
import toolkit
r = toolkit.fetch("https://example.com/")
print("fetch", r.status, "Example Domain" in r.text)
assert r.status == 200 and "Example Domain" in r.text
st = toolkit.status()
print("status ok", bool(st), "mode", st.get("mode"), "version", st.get("version"))
PY

echo "== js =="
if command -v node >/dev/null; then
  NODE_PATH="$PREFIX/node_modules" node -e '
const toolkit = require("toolkit");
(async () => {
  const r = await toolkit.fetch("https://example.com/");
  console.log("fetch", r.status, r.text.includes("Example Domain"));
  if (r.status !== 200) process.exit(1);
  const st = await toolkit.status();
  console.log("status ok", !!st, "mode", st.mode, "version", st.version);
})().catch((e) => { console.error(e); process.exit(1); });
' || fail=1
else
  echo "node not found, skipped"
fi

sleep 1
if pgrep -x toolkit >/dev/null; then
  echo "FAIL: still running after exit"; fail=1
else
  echo "nothing left running"
fi
[ "$fail" = 0 ] && echo "PROOF_OK" || echo "PROOF_FAILED"
exit "$fail"
