#!/bin/sh
# rebuild.sh: UTAH-10 rebuilds its own monitor from source, on itself, with
# the tools of 1972-73 that came with it (MACRO 53A, the early FAIL,
# LOADER 55(64), under the IMSSS PA1050).  Needs an installed UTAH-10
# (run.sh install), halted.  Unattended:
#   1. mksrc.sh: the 1971 sources + src/ -> work/src, tape work/media/src.tap
#      (for <MON>: sources, the tools, MONITOR.CMD)
#   2. run.sh rebuild (rebuild.do): boot from the packs, the tape loaded
#      with DUMPER, RUNFIL MONITOR.CMD (assemblies, load, DDT check, POSTLD,
#      SSAVE), <MON> dumped to work/media/out.tap, TENEX halted
#   3. the tape read on the host (cat36, mini-dumper) -> work/out/
#   4. mkmon.sh: work/monitor/ as in ../seed/utah-10, and the log checked
#   5. the monitor's files compared with ../seed/utah-10 (cmpseed.sh)
# The console of the run is in work/rebuild.log.  TIMEOUT=seconds (default
# 1800) stops a run that hangs.  PORTOFFSET as for run.sh.  LDS1=1: the
# monitor with the E&S LDS-1 (README.md, "The display"), compared with
# ../seed/utah-10-lds1.
cd "$(dirname "$0")" || exit 1
T=$PWD/../ext/tools W=work
t0=$(date +%s)
step() { echo "== $(( $(date +%s) - t0 ))s: $*"; }
[ -s media/pack0.rp02 ] || { echo "UTAH-10 is not installed: ./run.sh install"; exit 1; }
for p in $(pgrep -x pdp10-ka); do
    [ "$(readlink /proc/$p/cwd)" = "$PWD" ] && { echo "a simulator (pid $p) has the packs open"; exit 1; }
done

step "sources"
./mksrc.sh || exit 1
mkdir -p $W/media $W/tape.mon/mon && rm -f $W/tape.mon/mon/* && cp $W/tape/utah10/* $W/tape.mon/mon/ &&
rm -f $W/tape.mon/mon/USER.CMD $W/tape.mon/mon/SEED.CMD || exit 1
( cd $W/tape.mon && $T/mini-dumper -c0f ../media/mon.dmp mon/* >/dev/null ) || exit 1
$T/cat36 -Wtape -Xtape7 $W/media/mon.dmp > $W/media/src.tap < /dev/null || exit 1
rm -rf $W/media/mon.dmp $W/tape.mon

step "build on TENEX 1.28 (console: $W/rebuild.log)"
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
rm -rf $W/out.rb; mkdir -p $W/out.rb
$T/cat36 -Wtape7 -Xtape $W/media/out.tap > $W/out.dmp || exit 1
( cd $W/out.rb && $T/mini-dumper -xf ../out.dmp > ../out.list 2>&1 ) || { cat $W/out.list; exit 1; }
rm -f $W/out.dmp

step "monitor files"
rm -rf $W/monitor.new
./mkmon.sh $W/out.rb/mon $W/rebuild.log $W/monitor.new || exit 1
rm -rf $W/monitor; mv $W/monitor.new $W/monitor

step "comparison with ${SEED:-../seed/utah-10${LDS1:+-lds1}}"
./cmpseed.sh monitor $W/monitor
