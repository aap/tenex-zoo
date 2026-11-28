#!/bin/sh
# rebuild.sh: SUMEX rebuilds its own monitor from source, on itself.
# Needs an installed SUMEX (run.sh install), halted.  Unattended:
#   1. mksrc.sh: SUMEX's sources + src/ -> work/src, tape work/media/src.tap
#   2. run.sh rebuild (rebuild.do): boot from the packs, <MON> emptied,
#      sources loaded with DUMPER, RUNFIL REBUILD.CMD (MACRO 50, CCL COM
#      @ASSA.SMX, LOADER, SSAVE, POSTLD, SSAVE), <MON> dumped to
#      work/media/out.tap, TENEX halted
#   3. the tape read on the host (mini-dumper) -> work/out/
#   4. work/monitor/: tenex.sav, tenex.swp, bugtable, rlrmon, monsyms,
#      bugstrings as in ../seed/sumex (and amon.sav, the whole SSAVE file)
#   5. the build log checked, the files compared with ../seed/sumex
# The console of the run is in work/rebuild.log.  TIMEOUT=seconds (default
# 1800) stops a run that hangs.  PORTOFFSET as for run.sh.
cd "$(dirname "$0")" || exit 1
T=$PWD/../ext/tools L=../lib W=work
t0=$(date +%s)
step() { echo "== $(( $(date +%s) - t0 ))s: $*"; }
[ -s media/pack6.rp03 ] || { echo "SUMEX is not installed: ./run.sh install"; exit 1; }
for p in $(pgrep -x pdp10-ki); do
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
        for p in $(pgrep -P $RUN -x pdp10-ki); do kill -9 $p; done
        wait $RUN; exit 1
    fi
done
wait $RUN
grep -aq 'HALT TENEX\.' $W/rebuild.log ||
    { echo "the run did not end with HALT TENEX:"; tr -d '\r' < $W/rebuild.log | tail -15; exit 1; }

step "reading the tape"
rm -rf $W/out; mkdir -p $W/out
( cd $W/out && $T/mini-dumper -xf ../media/out.tap > ../out.list 2>&1 ) || { cat $W/out.list; exit 1; }
newest() {      # newest NAME.EXT: the highest version mini-dumper wrote
    ls $W/out/mon/"$1".* 2>/dev/null | sort -t. -k3n | tail -1
}
pad5() { python3 -I -c 'import sys; b=open(sys.argv[1],"rb").read(); open(sys.argv[2],"wb").write(b+b"\0"*(-len(b)%5))' "$1" "$2"; }

step "monitor files"
# (made in monitor.new: work/monitor may be what the packs were installed from)
M=$W/monitor.new; rm -rf $M; mkdir -p $M
for f in amon.smx bugtable.sumex-aim bugstrings.sumex-aim monsyms.sumex-aim rlrmon.sumex-aim; do
    [ -n "$(newest $f)" ] || { echo "not on the tape: $f"; exit 1; }
done
# mini-dumper -x leaves these two 4 bytes short of a whole last word (a zero
# word); padded with zeros, as for the other systems
pad5 "$(newest amon.smx)" $M/amon.sav
pad5 "$(newest bugtable.sumex-aim)" $M/bugtable.sumex-aim
cp "$(newest bugstrings.sumex-aim)" $M/bugstrings.txt
cp "$(newest monsyms.sumex-aim)" $M/monsyms.sumex-aim
cp "$(newest rlrmon.sumex-aim)" $M/rlrmon.sumex-aim
# The SSAVE file (with the hole at file page 1) -> a plain save file, then
# resident part 20-377777 = tenex.sav (simh loads it; the monitor ends at
# 170777), swappable part 400000-450777 = tenex.swp (TENEX.SWP on the boot
# DECtape; POSTLD: 450 IS LAST PAGE OF SWAPPABLE CODE).
$L/ssave2sav.py $M/amon.sav $W/amon-p.sav > /dev/null || exit 1
$T/dump -s20 -e400000 -Wascii -Fcsave -Xascii -Ocsave $W/amon-p.sav > $M/tenex.sav 2>/dev/null || exit 1
$T/dump -s400000 -e451000 -Wascii -Fcsave -Xascii -Ocsave $W/amon-p.sav > $M/tenex.swp 2>/dev/null || exit 1
rm -f $W/amon-p.sav

step "build log"
LOGT=$(tr -d '\r' < $W/rebuild.log | sed -n '/^COMMANDS FROM FILE:/,/^FINISHED\./p')
ok=1
# STENEX: MACRO's own line; the 45 of ASSA.SMX: CCL names each ("MACRO:  X")
# and prints only the errors.  Expected: the one error SUMEX's own sources
# have, LKPBIT at RELKI1 in PAGEM (an ILLIAC 4 symbol that is defined
# nowhere; SUMEX removed the reference on 4 Aug 1977; it assembles as TLZE
# 2,0, as in Lars Brinkhoff's binary).
n=$(echo "$LOGT" | grep -ac '^MACRO:  ')
s=$(echo "$LOGT" | grep -ac '^NO ERRORS DETECTED')
e=$(echo "$LOGT" | grep -a 'ERRORS* DETECTED' | grep -av '^NO ERRORS')
echo "MACRO: STENEX $([ "$s" = 1 ] && echo without errors || echo '?'), CCL: $n assemblies (45 expected), errors: $(echo "$e" | grep -c .) (1 expected)"
[ "$s" = 1 ] && [ "$n" = 45 ] && [ "$e" = '?1 ERROR DETECTED' ] || ok=
echo "$LOGT" | grep -aq '^LKPBIT  UNASSIGNED' || { echo "the error is not LKPBIT's"; ok=; }
u=$(echo "$LOGT" | sed -n '/UNDEFINED GLOBAL/,/^?$/p' | grep -av '^$')
echo "$u" | sed 's/^/LOADER: /'
[ "$(echo "$u" | sed -n 1p)" = '1 UNDEFINED GLOBAL(S)' ] && echo "$u" | grep -aq '^LKPBIT ' || ok=
echo "$LOGT" | grep -a 'SEGMENT BREAK\|IS LAST PAGE OF SWAPPABLE CODE\|^SWPCOR='
echo "$LOGT" | grep -aq '^450 IS LAST PAGE OF SWAPPABLE CODE' ||
    { echo "POSTLD: the swappable code does not end with page 450 (tenex.swp ends at 450777)"; ok=; }
[ -n "$ok" ] || echo "the build log has problems: $W/rebuild.log"

step "comparison with ../seed/sumex"
same=1
for f in tenex.sav tenex.swp bugtable.sumex-aim rlrmon.sumex-aim monsyms.sumex-aim bugstrings.txt; do
    printf '%-24s ' $f
    if cmp -s $M/$f ../seed/sumex/$f; then echo identical
    elif [ ! -e ../seed/sumex/$f ]; then same=; echo "not in ../seed/sumex"
    elif [ $f = bugstrings.txt ]; then same=; echo differs; diff ../seed/sumex/$f $M/$f | head -20
    else same=; $L/cmp36.py ../seed/sumex/$f $M/$f; fi
done
rm -rf $W/monitor; mv $M $W/monitor; M=$W/monitor
step "done: $M"
[ -n "$ok" ] && [ -n "$same" ] && echo "the rebuilt monitor is identical to the seed"
[ -n "$ok" ]
