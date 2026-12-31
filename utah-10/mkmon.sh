#!/bin/sh
# mkmon.sh DIR LOG OUT: the monitor files of a build (mkseed.sh on System C,
# rebuild.sh on UTAH-10) as the seed has them.  DIR has the files of the
# build directory as mini-dumper -x wrote them (NAME.EXT.VERSION), LOG the
# console of the run.  OUT gets:
#   tenex.sav     resident monitor, 20-177777 (simh loads it; start 100 = EDDT)
#   tenex.swp     swappable monitor, 240000 to the end of POSTLD's "LAST PAGE"
#                 (TENEX.SWP on the boot DECtape, which TENDMP reads)
#                 both from the build's plain save files URES.SAV, USWP.SAV
#   bugtable.img, monsyms.tbl (with the version 128 on the system),
#   bugstrings.txt, rlrmon.sav   as POSTLD wrote them
# and checks the log: every assembly without errors, no undefined globals,
# no storage overlap in the DDT check, POSTLD's numbers.
D=$1 LOG=$2 OUT=$3
[ -n "$OUT" ] || { sed -n 2,14p "$0"; exit 1; }
cd "$(dirname "$0")" || exit 1
T=$PWD/../ext/tools L=$PWD/../lib
case "$D" in /*) ;; *) D=$OLDPWD/$D;; esac
case "$LOG" in /*) ;; *) LOG=$OLDPWD/$LOG;; esac
case "$OUT" in /*) ;; *) OUT=$OLDPWD/$OUT;; esac
newest() { ls "$D/$1".* 2>/dev/null | sort -t. -k3n | tail -1; }
pad5() { python3 -I -c 'import sys; b=open(sys.argv[1],"rb").read(); open(sys.argv[2],"wb").write(b+b"\0"*(-len(b)%5))' "$1" "$2"; }
mkdir -p "$OUT" || exit 1
for f in ures.sav uswp.sav bugtable.img monsyms.tbl bugstrings.txt rlrmon.sav; do
    [ -n "$(newest $f)" ] || { echo "not in the build: $f"; exit 1; }
done
pad5 "$(newest bugtable.img)" $OUT/bugtable.img
pad5 "$(newest monsyms.tbl)" $OUT/monsyms.tbl
pad5 "$(newest rlrmon.sav)" $OUT/rlrmon.sav
tr -d '\r' < "$(newest bugstrings.txt)" | tr -d '\0' > $OUT/bugstrings.txt

LOGT=$(tr -d '\r\0\177' < "$LOG")
ok=1
LAST=$(echo "$LOGT" | sed -n 's/^\([0-7]*\) IS LAST PAGE OF SWAPPABLE CODE.*/\1/p' | tail -1)
[ -n "$LAST" ] || { echo "POSTLD did not run (no LAST PAGE in the log)"; exit 1; }
END=$(printf '%o' $(( (0$LAST + 1) * 512 )))
pad5 "$(newest ures.sav)" $OUT/plain1.sav && pad5 "$(newest uswp.sav)" $OUT/plain2.sav || exit 1
python3 -I mksav.py $OUT/plain1.sav $OUT/tenex.sav 20 200000 || exit 1
python3 -I mksav.py $OUT/plain2.sav $OUT/tenex.swp 240000 $END || exit 1
rm -f $OUT/plain1.sav $OUT/plain2.sav

# the monitor's part of the log: from the first assembly to POSTLD's SWPCOR
M=$(echo "$LOGT" | awk '/MAC53\.SAV/ {f = 1} f; /^SWPCOR=/ {exit}')
n=$(echo "$M" | grep -ac '^NO ERRORS DETECTED')
e=$(echo "$M" | grep -a 'ERRORS* DETECTED' | grep -avc '^NO ERRORS')
echo "MACRO: $n assemblies without errors, $e with errors (10 expected)"
[ "$n" = 10 ] && [ "$e" = 0 ] || ok=
# FAIL prints the modules' titles, then PROGRAM BREAK; its messages name
# a symbol and say UNDEF, MULT(IPLY) DEFINED, or an error
# (the early FAIL says nothing else when all is well)
f=$(echo "$M" | sed -n '/^\*FILE_FSSYSU/,/^\*^C/p' | grep -a '#####\|UNDEF\|MULT\|ERR\|?\|PDL\|UNREC')
if ! echo "$M" | grep -aq '^PTR[[:space:]]*R.S.TOMLINSON'; then echo "FAIL: did not get to PTR, the last module"; ok=
elif [ -n "$f" ]; then echo "FAIL said:"; echo "$f"; ok=
else echo "FAIL: the file system without messages"; fi
u=$(echo "$M" | sed -n '/^\*\/U$/,/^\*\/M$/p' | grep -av '^\*' | grep -av '^$')
if ! echo "$M" | grep -aq '^\*/U$'; then echo "LOADER: no /U in the log"; ok=
elif [ -n "$u" ]; then echo "LOADER /U:"; echo "$u"; ok=
else echo "LOADER: no undefined globals"; fi
# the DDT check (the manual: a negative difference is an overlap; DDT
# prints it as a large number)
chk=$(echo "$M" | sed -n 's/^\([A-Z0-9*+-]*-[A-Z0-9*]*\)=\([0-7]*\).*/\1 \2/p')
echo "$chk" | while read x v; do
    [ -n "$v" ] || continue
    if [ $(( 0$v )) -ge $(( 0400000 )) ]; then echo "storage overlap: $x = $v"; fi
done | grep . && ok=
echo "DDT check: $(echo "$chk" | tr '\n' ' ')"
echo "$M" | grep -a 'IS LAST PAGE OF SWAPPABLE CODE\|^SWPCOR=\|WRITTEN ON FILE'
[ -n "$ok" ] || { echo "the build log has problems: $LOG"; exit 1; }
echo "monitor: $OUT (resident 20-177777, swappable 240000-$(printf '%o' $(( 0$END - 1 ))))"
