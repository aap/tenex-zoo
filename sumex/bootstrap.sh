#!/bin/sh
# bootstrap.sh: how the first ../seed/sumex was made, from Lars Brinkhoff's
# binaries (ext/build-tenex/install/boot/tenex.sav, tenex.swp, built on
# TOPS-20 from the same sources), unattended; not needed once the seed exists.
#   1. work/lars/: his two files and a patch.do with SUMEX's DDMP fix as two
#      deposits (JFCL at DDMP9+12, +13 = 105617, 105620 in his image); run.sh
#      does it after loading the monitor.  Without it files written before a
#      HALT are lost (src/sumex.diff).  He has no RLRMON: the boots take the
#      swappable monitor from the DECtape.
#   2. test.sh with MON=work/lars: install and smoke test on fresh packs
#   3. rebuild.sh: the monitor built on that system, with the fix in the
#      source -> work/monitor, which became ../seed/sumex
# Then, with the seed: test.sh, rebuild.sh (identical to the seed).
# PORTOFFSET as for run.sh.
cd "$(dirname "$0")" || exit 1
B=../ext/build-tenex/install/boot
rm -rf work/lars; mkdir -p work/lars
cp $B/tenex.sav $B/tenex.swp work/lars/ || exit 1
cat > work/lars/patch.do <<'EOF'
; DDMP: also write back the index blocks of closed files (SUMEX's fix of
; 1 Nov 1978, here as two JFCLs at DDMP9+12, +13)
deposit 105617 255000000000
deposit 105620 255000000000
EOF
MON=work/lars ./test.sh || exit 1
./rebuild.sh
echo "the monitor built from source: work/monitor (cp it to ../seed/sumex without amon.sav)"
