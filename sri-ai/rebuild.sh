#!/bin/sh
# rebuild.sh: SRI-AI rebuilds its own monitor from source, on itself.
# Needs an installed SRI-AI (run.sh install), halted.  Unattended:
#   1. mksrc.sh: SRI's sources + src/ -> work/src, tape work/media/src.tap
#   2. run.sh rebuild (rebuild.do): boot from the packs, <MON> made, sources
#      loaded with DUMPER, RUNFIL REBUILD.CMD (MACRO 53A, LOADER 57, SSAVE,
#      POSTLD, SSAVE), <MON> dumped to work/media/out.tap, TENEX halted
#   3. the tape read on the host (cat36, mini-dumper) -> work/out/
#   4. work/monitor/: tenex.sav, tenex.swp, bugtable, rlrmon, monsyms,
#      bugstrings as in ../seed/sri-ai (and cmon.sav, the whole SSAVE file)
#   5. the build log checked, the files compared with ../seed/sri-ai
# The console of the run is in work/rebuild.log.  TIMEOUT=seconds (default
# 1800) stops a run that hangs.  PORTOFFSET as for run.sh.
cd "$(dirname "$0")" || exit 1
T=$PWD/../ext/tools L=../lib W=work
t0=$(date +%s)
step() { echo "== $(( $(date +%s) - t0 ))s: $*"; }
[ -s media/pack7.rp02 ] || { echo "SRI-AI is not installed: ./run.sh install"; exit 1; }
for p in $(pgrep -x pdp10-ka); do
    [ "$(readlink /proc/$p/cwd)" = "$PWD" ] && { echo "a simulator (pid $p) has the packs open"; exit 1; }
done

step "sources"
./mksrc.sh || exit 1

step "build on TENEX (console: $W/rebuild.log)"
rm -f $W/media/out.tap $W/rebuild.log $W/sim.out
SRCTAPE=$W/media/src.tap OUTTAPE=$W/media/out.tap LOG=$W/rebuild.log
export SRCTAPE OUTTAPE LOG
./run.sh rebuild < /dev/null > $W/sim.out 2>&1 &
RUN=$!
n=0
while kill -0 $RUN 2>/dev/null; do
    sleep 2; n=$((n + 2))
    if [ $n -ge ${TIMEOUT:-1800} ]; then
        echo "no end after $n s; the last lines of $W/rebuild.log:"
        tr -d '\r' < $W/rebuild.log | tail -15
        # (SIGTERM only stops the simulation, and the do-file goes on)
        for p in $(pgrep -P $RUN -x pdp10-ka); do kill -9 $p; done
        wait $RUN; exit 1
    fi
done
wait $RUN
grep -aq 'HALT TENEX\.' $W/rebuild.log ||
    { echo "the run did not end with HALT TENEX:"; tr -d '\r' < $W/rebuild.log | tail -15; exit 1; }

step "reading the tape"
rm -rf $W/out; mkdir -p $W/out
$T/cat36 -Wtape7 -Xtape $W/media/out.tap > $W/out.dmp || exit 1
( cd $W/out && $T/mini-dumper -xf ../out.dmp > ../out.list 2>&1 ) || { cat $W/out.list; exit 1; }
rm -f $W/out.dmp
newest() {      # newest NAME.EXT: the highest version mini-dumper wrote
    ls $W/out/mon/"$1".* 2>/dev/null | sort -t. -k3n | tail -1
}
pad5() { python3 -I -c 'import sys; b=open(sys.argv[1],"rb").read(); open(sys.argv[2],"wb").write(b+b"\0"*(-len(b)%5))' "$1" "$2"; }

step "monitor files"
# (made in monitor.new: work/monitor may be what the packs were installed from)
M=$W/monitor.new; rm -rf $M; mkdir -p $M
for f in cmon.sav bugtable.sri-ai bugstrings.sri-ai monsyms.sri-ai rlrmon.sri-ai; do
    [ -n "$(newest $f)" ] || { echo "not on the tape: $f"; exit 1; }
done
# mini-dumper -x leaves these two 4 bytes short of a whole last word (a zero
# word); padded with zeros, as was done for the seed
pad5 "$(newest cmon.sav)" $M/cmon.sav
pad5 "$(newest bugtable.sri-ai)" $M/bugtable.sri-ai
cp "$(newest bugstrings.sri-ai)" $M/bugstrings.txt
cp "$(newest monsyms.sri-ai)" $M/monsyms.sri-ai
cp "$(newest rlrmon.sri-ai)" $M/rlrmon.sri-ai
# The SSAVE file (with the hole at file page 1) -> a plain save file, then
# resident part 20-377777 = tenex.sav (simh loads it; the monitor ends at
# 174777), swappable part 400000-447777 = tenex.swp (TENEX.SWP on the boot
# DECtape; POSTLD: 447 IS LAST PAGE OF SWAPPABLE CODE).
$L/ssave2sav.py $M/cmon.sav $W/cmon-p.sav > /dev/null || exit 1
$T/dump -s20 -e400000 -Wascii -Fcsave -Xascii -Ocsave $W/cmon-p.sav > $M/tenex.sav 2>/dev/null || exit 1
$T/dump -s400000 -e450000 -Wascii -Fcsave -Xascii -Ocsave $W/cmon-p.sav > $M/tenex.swp 2>/dev/null || exit 1
rm -f $W/cmon-p.sav

step "build log"
LOGT=$(tr -d '\r\177' < $W/rebuild.log)      # (SRI's CTY fill: rubouts)
ok=1
n=$(echo "$LOGT" | grep -ac '^NO ERRORS DETECTED')
e=$(echo "$LOGT" | grep -a 'ERRORS* DETECTED' | grep -avc '^NO ERRORS')
echo "MACRO: $n assemblies without errors, $e with errors (43 expected)"
[ "$n" = 43 ] && [ "$e" = 0 ] || ok=
u=$(echo "$LOGT" | sed -n '/^\*\/U$/,/^\*\/G$/p' | grep -av '^\*')
if ! echo "$LOGT" | grep -aq '^\*/U$'; then echo "LOADER: no /U in the log"; ok=
elif [ -z "$u" ]; then echo "LOADER: no undefined globals"
else echo "LOADER /U:"; echo "$u"; ok=; fi
echo "$LOGT" | grep -a 'IS LAST PAGE OF SWAPPABLE CODE\|^SWPCOR=\|^RES VARS'
echo "$LOGT" | grep -aq '^ *447 IS LAST PAGE OF SWAPPABLE CODE' ||
    { echo "POSTLD: the swappable code does not end with page 447 (tenex.swp ends at 447777)"; ok=; }
[ -n "$ok" ] || echo "the build log has problems: $W/rebuild.log"

step "comparison with ../seed/sri-ai"
same=1
for f in tenex.sav tenex.swp bugtable.sri-ai rlrmon.sri-ai monsyms.sri-ai bugstrings.txt; do
    printf '%-24s ' $f
    if cmp -s $M/$f ../seed/sri-ai/$f; then echo identical
    elif [ $f = bugstrings.txt ]; then same=; echo differs; diff ../seed/sri-ai/$f $M/$f | head -20
    else same=; $L/cmp36.py ../seed/sri-ai/$f $M/$f; fi
done
rm -rf $W/monitor; mv $M $W/monitor; M=$W/monitor
step "done: $M"
[ -n "$ok" ] && [ -n "$same" ] && echo "the rebuilt monitor is identical to the seed"
[ -n "$ok" ]
