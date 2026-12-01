#!/bin/bash
# Make the pyOCD pack used here: Puya.PY32F0xx_DFP 1.1.7 (Misc/ of py32f0-template) with two
# changes to its PY32F002Ax5:
#  - the option-byte flash algorithm (Flash/PY32F0xx_OPT.FLM) switched on, so pyOCD can write
#    the option bytes (RDP removal, BOR);
#  - 32 KB of flash instead of 20 KB, with the pack's own 32 KB algorithm (Flash/PY32F0xx_32.FLM:
#    the same code as the 20 KB one, only the size differs), so pyOCD can write the hidden flash
#    at 0x08005000 (docs/BOOTLOADER.md section 18). The RAM stays at the guaranteed 3 KB.
# Run it again over a pack made before the second change: install.sh asks for it.
# Usage: make_opt_pack.sh [py32f0-template dir] [output dir]
#        (defaults ~/projects/py32f0-template and ~/projects/zdms16-py32/pack)
set -euo pipefail
SRC=${1:-$HOME/projects/py32f0-template}
OUT=${2:-$HOME/projects/zdms16-py32/pack}
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
unzip -q "$SRC/Misc/Puya.PY32F0xx_DFP.1.1.7.pack" -d "$TMP"
[ -f "$TMP/Flash/PY32F0xx_32.FLM" ] || { echo "no Flash/PY32F0xx_32.FLM in the pack" >&2; exit 1; }
python3 - "$TMP/Puya.PY32F0xx_DFP.pdsc" <<'PY'
import sys
p = sys.argv[1]
t = open(p).read()
dev = t.index('<device Dname="PY32F002Ax5">')
end = t.index("</device>", dev)
block = t[dev:end]
for old, new in (
        ('<algorithm name="Flash/PY32F0xx_OPT.FLM" start="0x1FFF3080" size="0x00000010" default="0"/>',
         '<algorithm name="Flash/PY32F0xx_OPT.FLM" start="0x1FFF3080" size="0x00000010" default="1"/>'),
        ('<memory name="IROM1" access="rx" start="0x08000000" size="0x00005000" startup="1" default="1"/>',
         '<memory name="IROM1" access="rx" start="0x08000000" size="0x00008000" startup="1" default="1"/>'),
        ('<algorithm name="Flash/PY32F0xx_20.FLM" start="0x08000000" size="0x00005000" default="1"/>',
         '<algorithm name="Flash/PY32F0xx_32.FLM" start="0x08000000" size="0x00008000" default="1"/>')):
    assert block.count(old) == 1, f"line not found in the PY32F002Ax5 entry: {old}"
    block = block.replace(old, new)
open(p, "w").write(t[:dev] + block + t[end:])
PY
mkdir -p "$OUT"
rm -f "$OUT/Puya.PY32F0xx_DFP.1.1.7-opt.pack"
(cd "$TMP" && zip -q -r "$OUT/Puya.PY32F0xx_DFP.1.1.7-opt.pack" .)
echo "$OUT/Puya.PY32F0xx_DFP.1.1.7-opt.pack"
