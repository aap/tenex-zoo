#!/bin/sh
# test.sh: smoke test of SUMEX, on fresh packs (it installs again: what was
# on the packs is gone), unattended:
#   1. run.sh test (test.do): install as run.sh install (refresh, EXEC,
#      DLUSER, DUMPER, the userland tape), then TECO writes TEST.TXT, TECO
#      writes HELLO.MAC, MACRO, LOADER, START, SAVE HELLO.SAV, INTERLISP;
#      HALT, simulator ends
#   2. run.sh check (check.do): a new simulator boots from the packs (RLRMON
#      reads the resident monitor from the disk), LOGIN, TYPE TEST.TXT, RUN
#      HELLO.SAV, TECO, SYSTAT, GUEST logs in; HALT
# Prints PASS/FAIL lines.  Consoles: work/test.log, work/check.log; line 0:
# line0.log.  MON=dir as for run.sh install; PORTOFFSET as for run.sh;
# TIMEOUT=seconds per part (600).
if [ -n "$MON" ]; then MON=$(cd "$MON" 2>/dev/null && pwd) || { echo "no such directory: MON"; exit 1; }; export MON; fi
cd "$(dirname "$0")" || exit 1
W=work
for p in $(pgrep -x pdp10-ki); do
    [ "$(readlink /proc/$p/cwd)" = "$PWD" ] && { echo "a simulator (pid $p) has the packs open"; exit 1; }
done
mkdir -p $W
part() {    # part MODE LOG
    rm -f $W/$2.log
    LOG=$PWD/$W/$2.log ./run.sh $1 < /dev/null > $W/$2.out 2>&1 &
    RUN=$!; n=0
    while kill -0 $RUN 2>/dev/null; do
        sleep 2; n=$((n + 2))
        if [ $n -ge ${TIMEOUT:-600} ]; then
            echo "no end after $n s; the last lines of $W/$2.log:"; tr -d '\r' < $W/$2.log | tail -15
            for p in $(pgrep -P $RUN -x pdp10-ki); do kill -9 $p; done
            wait $RUN; return 1
        fi
    done
    wait $RUN
}
t0=$(date +%s)
part test test; t1=$(date +%s)
part check check; t2=$(date +%s)
echo "part 1 (install and test) $((t1 - t0)) s, part 2 (boot and check) $((t2 - t1)) s"
A=$(tr -d '\r' < $W/test.log 2>/dev/null); B=$(tr -d '\r' < $W/check.log 2>/dev/null)
ok=1
check() {   # check NAME TEXT PATTERN
    if echo "$2" | grep -aq -- "$3"; then echo "PASS $1"; else echo "FAIL $1 (no \"$3\")"; ok=; fi
}
check REFRESH       "$A" '^OK, YOU ASKED FOR IT\.$'
check EXEC          "$A" '^ SUMEX-AIM Tenex 1\.31\.82, SUMEX-AIM EXEC 1\.51$'
check DLUSER        "$(echo "$A" | sed -n '/^!RUN DTA0:DLUSER.SAV$/,/^!/p')" '^DONE\.$'
check RESTORE       "$(echo "$A" | sed -n '/^!DUMPER$/,/^!LOGOUT$/p')" '^DONE\.$'
check LOGIN         "$A" '^ JOB [0-9]* ON TTY100 '
check TECO-WRITE    "$A" '^HELLO FROM SUMEX ON THE KI10$'
check MACRO         "$A" '^NO ERRORS DETECTED$'
check LOADER        "$A" '^EXIT\.$'
check RUN           "$A" '^HELLO FROM MACRO ON THE KI10$'
check SAVE          "$A" 'HELLO\.SAV \[New file\]$'
LI=$(echo "$A" | sed -n '/^!LISP$/,/^!RESET$/p')
check LISP          "$LI" '^INTERLISP-10  21-JAN-76 '
check LISP-CALL     "$LI" '^144$'
check HALT          "$A" 'HALT TENEX\.'
# (RLRMON, entry 3170, when the monitor has one; else simh loads tenex.sav)
[ -e "$(cat media/installed-mon)/rlrmon.sumex-aim" ] &&
check DISKBOOT      "$B" '^Start addr=003170$'
check REBOOT        "$B" '^ SUMEX-AIM Tenex 1\.31\.82, SUMEX-AIM EXEC 1\.51$'
check FILE-KEPT     "$(echo "$B" | sed -n '/^!TYPE TEST.TXT$/,/^!RUN/p')" '^HELLO FROM SUMEX ON THE KI10$'
check PROGRAM-KEPT  "$(echo "$B" | sed -n '/^!RUN HELLO.SAV$/,/^!TECO/p')" '^HELLO FROM MACRO ON THE KI10$'
check TECO          "$B" '^TECO 1\.29 '
check GUEST         "$(echo "$B" | sed -n '/^@LOGIN GUEST/{n;p;}')" '^ JOB [0-9]* ON TTY100 '
check HALT-2        "$B" 'HALT TENEX\.'
[ -n "$ok" ]
