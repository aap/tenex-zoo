#!/bin/sh
# test.sh: a scripted session on the installed, halted UTAH-10 (test.do):
# boots it; as GUEST: DAYTIME, VERSION, SYSTAT, COPY from the terminal, TYPE,
# COPY, RENAME, DIRECTORY, DELETE, UNDELETE, EXPUNGE, DSKSTAT, USESTAT,
# TRMSTAT, TERMINAL WIDTH and TYPE, ADVISE (not in 1.28), MEMSTAT, GET,
# SAVE, RESET, RUN (DDT), control-C, CONTINUE, MOUNT, DIRECTORY and COPY of
# a DECtape, UNMOUNT, LOGOUT; as OPERATOR: ENABLE, CONNECT, ^E PRINT, ^E
# CREATE of a new user, HALT (not in 1.28), DISABLE, LOGOUT; halts TENEX.
# And that job 1 found <SYSTEM>NETSER.SAV at boot.
# Prints a PASS or FAIL line for each.  Console: work/test.log.  PORTOFFSET
# as for run.sh; TIMEOUT=seconds (600).
# LDS1=1 (README.md, "The display"; packs installed with LDS1=1): the same
# with the LDS-1 and the 1 ms clock on, then run.sh demo (demo.do: DPTEST
# assembled, loaded, run on the display; console work/demo.log), and that
# the scope drew DPTEST's square and diagonal (work/demo.scope, demo.png).
cd "$(dirname "$0")" || exit 1
T=$PWD/../ext/tools W=work
[ -s media/pack0.rp02 ] || { echo "UTAH-10 is not installed: ./run.sh install"; exit 1; }
for p in $(pgrep -x pdp10-ka); do
    [ "$(readlink /proc/$p/cwd)" = "$PWD" ] && { echo "a simulator (pid $p) has the packs open"; exit 1; }
done
# which variant the packs are (the monitor they were installed from): with
# LDS1=1 the display's, else the demo would wait for DPTEST for ever
M=$(cat media/installed-mon 2>/dev/null)
if grep -aq 'LDS-1' "$M/bugstrings.txt" 2>/dev/null; then
    [ -n "$LDS1" ] && echo "testing UTAH-10 with the E&S LDS-1 (installed from $M)" ||
        echo "testing UTAH-10 with the E&S LDS-1's monitor (installed from $M), the display off: LDS1=1 adds its checks"
else
    [ -z "$LDS1" ] || { echo "LDS1=1: this UTAH-10 is installed without the display (from $M): LDS1=1 ./run.sh install first"; exit 1; }
    echo "testing UTAH-10 without the display (installed from $M)"
fi
mkdir -p $W/tt; rm -f $W/test.log $W/tt/*
printf 'A FILE FROM DECTAPE\r\n' > $W/tt/TESTFL.TXT
( cd $W/tt && $T/tendmp -T -L TEST -c ../test.dta TESTFL.TXT ) > /dev/null || exit 1
LOG=$PWD/$W/test.log TESTTAPE=$PWD/$W/test.dta; export LOG TESTTAPE
run() {  # run MODE LOG: run.sh MODE, stopped after TIMEOUT
    ./run.sh $1 < /dev/null > $W/$1.out 2>&1 &
    RUN=$!; n=0
    while kill -0 $RUN 2>/dev/null; do
        sleep 2; n=$((n + 2))
        if [ $n -ge ${TIMEOUT:-600} ]; then
            echo "no end after $n s; the last lines of $2:"; tr -d '\r\177' < $2 | tail -15
            for p in $(pgrep -P $RUN -x pdp10-ka); do kill -9 $p; done
            wait $RUN; exit 1
        fi
    done
    wait $RUN
}
run test $W/test.log
L=$(tr -d '\r\0\177' < $W/test.log)
ok=0 bad=0
t() {   # t NAME REGEXP: PASS if the log has it
    if echo "$L" | grep -aq -e "$2"; then echo "PASS $1"; ok=$((ok + 1)); else echo "FAIL $1"; bad=$((bad + 1)); fi
}
tn() {  # tn NAME REGEXP: PASS if the log does not have it
    if echo "$L" | grep -aq -e "$2"; then echo "FAIL $1"; bad=$((bad + 1)); else echo "PASS $1"; ok=$((ok + 1)); fi
}
tn netser      '^NO NETSER'     # job 1 found <SYSTEM>NETSER.SAV at boot
t login        ' JOB [0-9]* ON TTY10'
t daytime      '^ [A-Z]*DAY, [A-Z]* [0-9]*, 1972'
t version      'BBN-TENEX 1\.28, UTAH-10 EXEC 1\.54 FOR TENEX 1\.28'
t systat       '^ [0-9]* *10 *GUEST *EXEC'
t copy-type    '<GUEST>FOO\.TXT;1'
t copy-rename  'BAZ\.TXT \[New file\]'
t directory    '^ BAZ\.TXT;1'
t undelete     '<GUEST>BAZ\.TXT;1'
t dskstat      'TOTAL PAGES IN USE'
t usestat      ' USED .* IN '
t trmstat      'MECHANICAL FORMFEED'
t terminal     '\[TERMINAL TYPES ARE NOT IN TENEX 1\.28\]'
t advise       'NOT IN TENEX 1\.28$'
t memstat      'ENTRY VECTOR'
t save         'DDT\.SAV \[New file\]'
t run-ddt      '1+1=2'
t continue     '2+2=4'
t mount-dta    '^ *TESTFL\.TXT'
t copy-dta     'A FILE FROM DECTAPE'
t logout       'KILLED JOB [0-9]*, USER GUEST'
t enable       '^!CONNECT GUEST'
t connect      'CONNECT GUEST'
t print        'DIRECTORY NUMBER 6'
t create       'NEWUSR \[NEW\]'
t print-new    'OTHER FILE RETENTION'
t halt         'QUIT TO THE MINI-EXEC, THEN H'
t shutdown     'HALT TENEX\.'
if [ -n "$LDS1" ]; then
    rm -f $W/demo.log $W/demo.scope $W/demo.png
    LOG=$PWD/$W/demo.log LDS1SCOPE=$PWD/$W/demo.scope run demo $W/demo.log
    L=$(tr -d '\r\0\177' < $W/demo.log)
    t dptest-macro  '^NO ERRORS DETECTED'
    t dptest-loader '^EXIT\.'
    t asndp         'ASNDP: PROCESS 0'
    t asndc         'ASNDC: CONSOLE 0'
    t strdp         'STRDP: STARTED'
    t rdsdp         ' EVENT [0-9]* CONI [0-7]* PC '
    t stpdp         'STPDP: STOPPED'
    t reldp         'RELDP, RELDC'
    t demo-shutdown 'HALT TENEX\.'
    L=$(python3 -I demo/scope2png.py --check $W/demo.scope)
    t display       '^square: yes, diagonal: yes'
    echo "  $L; picture: $W/demo.png"
fi
echo "$ok passed, $bad failed (console: $W/test.log${LDS1:+, $W/demo.log})"
[ $bad = 0 ]
