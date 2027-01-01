#!/bin/sh
# mkseed.sh: build UTAH-10's seed from source on System C.  Needs an
# installed System C (../system-c/run.sh install), halted.  Unattended:
#   1. mksrc.sh (the monitor's sources) and mkuser.sh (the EXEC, DLUSER,
#      DUMPER, NETSER, TELNET for 1.28) -> work/tape/utah10, SEED.CMD
#   2. System C boots from its packs (seed.do, from ../system-c), makes
#      <UTAH10>, loads the tape with DUMPER, RUNFIL SEED.CMD: MACRO 53A,
#      FAIL, LOADER 55(64), the DDT check, POSTLD; the programs; dumps
#      <UTAH10> to tape, halts
#   3. the tape read on the host -> work/out/
#   4. work/seed/: the monitor split for booting (tenex.sav, tenex.swp),
#      BUGTABLE, MONSYMS, BUGSTRINGS, RLRMON, and the programs
#   5. the log checked, the files compared with ../seed/utah-10
# Console: work/seed.log.  TIMEOUT=seconds (default 1800).  PORTOFFSET as
# for ../system-c/run.sh.  Afterwards: MON=work/seed ./run.sh install.
# LDS1=1: the variant with the E&S LDS-1 (README.md, "The display"), its
# monitor and DPTEST.SAV, compared with ../seed/utah-10-lds1.
cd "$(dirname "$0")" || exit 1
T=$PWD/../ext/tools L=$PWD/../lib W=work C=../system-c
SIM=$PWD/../ext/ka10-simh/BIN/pdp10-ka
t0=$(date +%s)
step() { echo "== $(( $(date +%s) - t0 ))s: $*"; }
[ -x $SIM ] || { echo "run ../setup.sh first"; exit 1; }
[ -s $C/media/pack4.3330 ] || { echo "System C is not installed: ../system-c/run.sh install"; exit 1; }
for p in $(pgrep -x pdp10-ka); do
    [ "$(readlink /proc/$p/cwd)" = "$(cd $C && pwd)" ] && { echo "a simulator (pid $p) has System C's packs open"; exit 1; }
done

step "sources"
./mksrc.sh || exit 1
./mkuser.sh || exit 1
{ cat $W/tape/utah10/MONITOR.CMD; cat $W/tape/utah10/USER.CMD; } > $W/tape/utah10/SEED.CMD
mkdir -p $W/media
( cd $W/tape && $T/mini-dumper -c0f ../media/src.dmp utah10/* >/dev/null ) || exit 1
$T/cat36 -Wtape -Xtape7 $W/media/src.dmp > $W/media/src.tap < /dev/null || exit 1
rm -f $W/media/src.dmp

step "build on System C (console: $W/seed.log)"
rm -f $W/media/out.tap $W/seed.log $W/sim.out
SRCTAPE=$PWD/$W/media/src.tap OUTTAPE=$PWD/$W/media/out.tap LOG=$PWD/$W/seed.log CMDFILE=SEED.CMD
# what ../system-c/run.sh sets for a boot from the packs
O=${PORTOFFSET:-0}
MON=$(cat $C/media/installed-mon) BOOTDIR=$MON SYSTAPE=media/boot.dta DCPORT=$((12347+O)) DBUGSW=1 CTYNL='\r\n'
export SRCTAPE OUTTAPE LOG CMDFILE MON BOOTDIR SYSTAPE DCPORT DBUGSW CTYNL
[ "$(cat $C/media/boot-mon 2>/dev/null)" = "$MON" ] || ( cd $C && ./mkmedia.sh ) || exit 1
: > $C/media/net.do; : > $C/media/debug.do
# something must hold DC10 line 0 (as run.sh does)
setsid sh -c "sleep 3; tail -f /dev/null | nc 127.0.0.1 $DCPORT > /dev/null 2>&1" &
H=$!
( cd $C && exec $SIM ../utah-10/seed.do ) < /dev/null > $W/sim.out 2>&1 &
RUN=$!
n=0
while kill -0 $RUN 2>/dev/null; do
    sleep 2; n=$((n + 2))
    if [ $n -ge ${TIMEOUT:-1800} ]; then
        echo "no end after $n s; the last lines of $W/seed.log:"
        tr -d '\r' < $W/seed.log | tail -15
        kill -9 $RUN; break
    fi
done
wait $RUN 2>/dev/null
pkill -s $H 2>/dev/null; kill $H 2>/dev/null
grep -aq 'HALT TENEX\.' $W/seed.log ||
    { echo "the run did not end with HALT TENEX:"; tr -d '\r' < $W/seed.log | tail -15; exit 1; }

step "reading the tape"
rm -rf $W/out; mkdir -p $W/out
$T/cat36 -Wtape7 -Xtape $W/media/out.tap > $W/out.dmp || exit 1
( cd $W/out && $T/mini-dumper -xf ../out.dmp > ../out.list 2>&1 ) || { cat $W/out.list; exit 1; }
rm -f $W/out.dmp
./mkmon.sh $W/out/utah10 $W/seed.log $W/seed || exit 1
./getuser.sh $W/out/utah10 $W/seed.log $W/seed || exit 1

S=${SEED:-../seed/utah-10${LDS1:+-lds1}}
step "comparison with $S"
if [ -d $S ]; then ./cmpseed.sh all $W/seed; else echo "no $S yet: the seed is $W/seed"; fi
