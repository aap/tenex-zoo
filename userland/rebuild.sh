#!/bin/sh
# rebuild.sh: System C rebuilds its userland seed binaries from source, on
# itself.  Needs an installed System C (../system-c/run.sh install), halted.
# Unattended:
#   1. mksrc.sh: the original sources + src/ -> work/src, tape work/media/src.tap
#   2. ../system-c/run.sh userland (rebuild.do): boot from the packs, <USERLAND>
#      made, sources loaded with DUMPER, RUNFIL BUILD.CMD (MACRO 53A, FAIL 12,
#      LOADER 57, SSAVE/SAVE), <USERLAND> dumped to work/media/out.tap, halt
#   3. the tape read on the host (cat36, mini-dumper) -> work/out/
#   4. work/bin/: the fourteen files of ../seed/userland, under the same names
#   5. the build log checked, the files compared with ../seed/userland
# The console of the run is in work/build.log.  TIMEOUT=seconds (default
# 1800) stops a run that hangs.  PORTOFFSET as for run.sh.
# Install with the result: USERLAND=userland/work/bin system-c/run.sh install
cd "$(dirname "$0")" || exit 1
T=$PWD/../ext/tools L=$PWD/../lib W=work C=../system-c
t0=$(date +%s)
step() { echo "== $(( $(date +%s) - t0 ))s: $*"; }
[ -s $C/media/pack4.3330 ] || { echo "System C is not installed: ../system-c/run.sh install"; exit 1; }
for p in $(pgrep -x pdp10-ka); do
    [ "$(readlink /proc/$p/cwd)" = "$(cd $C && pwd)" ] && { echo "a simulator (pid $p) has the packs open"; exit 1; }
done

step "sources"
./mksrc.sh || exit 1

step "build on TENEX (console: $W/build.log)"
rm -f $W/media/out.tap $W/build.log $W/sim.out
SRCTAPE=$PWD/$W/media/src.tap OUTTAPE=$PWD/$W/media/out.tap LOG=$PWD/$W/build.log
export SRCTAPE OUTTAPE LOG
$C/run.sh userland < /dev/null > $W/sim.out 2>&1 &
RUN=$!
n=0
while kill -0 $RUN 2>/dev/null; do
    sleep 2; n=$((n + 2))
    if [ $n -ge ${TIMEOUT:-1800} ]; then
        echo "no end after $n s; the last lines of $W/build.log:"
        tr -d '\r' < $W/build.log | tail -15
        # (SIGTERM only stops the simulation, and the do-file goes on)
        for p in $(pgrep -P $RUN -x pdp10-ka); do kill -9 $p; done
        wait $RUN; exit 1
    fi
done
wait $RUN
grep -aq 'HALT TENEX\.' $W/build.log ||
    { echo "the run did not end with HALT TENEX:"; tr -d '\r' < $W/build.log | tail -15; exit 1; }

step "reading the tape"
rm -rf $W/out; mkdir -p $W/out
$T/cat36 -Wtape7 -Xtape $W/media/out.tap > $W/out.dmp || exit 1
( cd $W/out && $T/mini-dumper -xf ../out.dmp > ../out.list 2>&1 ) || { cat $W/out.list; exit 1; }
rm -f $W/out.dmp
newest() {      # newest NAME.EXT: the highest version mini-dumper wrote
    ls $W/out/userland/"$1".* 2>/dev/null | sort -t. -k3n | tail -1
}
# mini-dumper -x leaves files 1-4 bytes short of a whole last word (a zero
# word); padded with zeros, as was done for the seed
pad5() { python3 -I -c 'import sys; b=open(sys.argv[1],"rb").read(); open(sys.argv[2],"wb").write(b+b"\0"*(-len(b)%5))' "$1" "$2"; }

step "userland files"
# (made in bin.new: work/bin may be what the packs were installed from)
# seed name : name on TENEX
FILES="exec154.sav:EXEC.SAV sysjob.sav:SYSJOB.SAV netser.sav:NETSER.SAV
 telnet.sav:TELNET.SAV ftp.sav:FTP.SAV sndmsg.sav:SNDMSG.SAV readmail.sav:READMAIL.SAV
 mailer.sav:MAILER.SAV ftpsrv.sav:FTPSRV.SAV pa1050.sav:PA1050.SAV stenex.unv:STENEX.UNV stenex.rel:STENEX.REL
 fail12.sav:FAIL12.SAV lispboot.sav:BOOT.SAV"
B=$W/bin.new; rm -rf $B; mkdir -p $B
for p in $FILES; do
    s=$(newest "$(echo ${p#*:} | tr A-Z a-z)")
    [ -n "$s" ] || { echo "not on the tape: ${p#*:}"; exit 1; }
    pad5 "$s" $B/${p%:*}
done
echo "$(newest exec.sav)" | grep -q '\.15400$' ||
    echo "EXEC saved itself as $(basename "$(newest exec.sav)"), not EXEC.SAV;15400"

step "build log"
LOGT=$(tr -d '\r' < $W/build.log | sed -n '/^COMMANDS FROM FILE:/,/^FINISHED\./p')
ok=1
n=$(echo "$LOGT" | grep -ac '^NO ERRORS DETECTED')
e=$(echo "$LOGT" | grep -a 'ERRORS* DETECTED' | grep -avc '^NO ERRORS')
echo "MACRO: $n assemblies without errors, $e with errors (19 expected)"
[ "$n" = 19 ] && [ "$e" = 0 ] || ok=
# FAIL prints its error lines between the file names and PROGRAM BREAK
f=$(echo "$LOGT" | grep -ac "^PROGRAM BREAK .*'")
fe=$(echo "$LOGT" | sed -n '/^\*[A-Z0-9]*_[A-Z0-9.,]*FAI$/,/^PROGRAM BREAK/p' |
     grep -av '^\*\|^<USERLAND>\|^PROGRAM BREAK\|^TENEX VERSION$\|^$' | wc -l)
echo "FAIL: $f assemblies (3 expected), $fe lines of messages"
[ "$f" = 3 ] && [ "$fe" = 0 ] || ok=
u=$(echo "$LOGT" | sed -n '/^\*\/U$/,/^\*/p' | grep -av '^\*' | grep -av '^$')
if ! echo "$LOGT" | grep -aq '^\*/U$'; then echo "LOADER: no /U in the log"; ok=
elif [ -n "$u" ]; then echo "LOADER /U (EXEC):"; echo "$u"; ok=; fi
if echo "$LOGT" | grep -aq 'UNDEFINED'; then echo "LOADER: undefined globals:"; echo "$LOGT" | grep -a -A3 'UNDEFINED'; ok=; fi
echo "$LOGT" | grep -a 'EXEC 1\.54\|SAVED VERSION\|^Done\.'
[ -n "$ok" ] || echo "the build log has problems: $W/build.log"

step "FAIL assembling itself (FAIL13.REL against FAIL12.REL)"
fix=1
if [ -n "$(newest fail13.rel)" ] && $L/cmp36.py "$(newest fail12.rel)" "$(newest fail13.rel)"; then :; else fix=; fi

step "comparison with ../seed/userland"
same=1
for p in $FILES; do
    f=${p%:*}; printf '%-14s ' $f
    if cmp -s $B/$f ../seed/userland/$f; then echo identical
    elif [ $f = fail12.sav ] && ./cmpsav.py ../seed/userland/$f $B/$f > $W/fail12.cmp; then
        # made on 1.29 and carried out by DECtape, the seed is whole pages
        z=$(sed -n 's|^\.\./seed/userland/fail12.sav: \([0-9]*\) words after the entry word (all zero)$|\1|p' $W/fail12.cmp)
        echo "same core image and entry word; the seed has ${z:-?} zero words after it (whole pages)"
    else same=; $L/cmp36.py ../seed/userland/$f $B/$f
        [ $f = fail12.sav ] && sed 's/^/    /' $W/fail12.cmp; fi
done
rm -rf $W/bin; mv $B $W/bin; B=$W/bin
step "done: $B (install with: USERLAND=userland/$B system-c/run.sh install)"
[ -n "$ok" ] && [ -n "$same" ] && echo "the rebuilt userland is the seed (fail12.sav: the same save without the seed's padding)"
[ -n "$fix" ] || echo "FAIL13.REL differs from FAIL12.REL"
[ -n "$ok" ] && [ -n "$same" ] && [ -n "$fix" ]
