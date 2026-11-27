#!/bin/sh
# test.sh: smoke test of the installed System C userland (test.do), on the
# installed, halted system: boots it, as GUEST sends mail with SNDMSG, lists
# the host table in TELNET, starts FTP; as OPERATOR reads the mail with
# READMAIL and asks SYSJOB for STATUS (NETSER and MAILER should be running);
# halts TENEX.  Prints PASS/FAIL lines.  Console: work/test.log; line 0:
# ../system-c/line0.log.  PORTOFFSET as for run.sh; TIMEOUT=seconds (600).
cd "$(dirname "$0")" || exit 1
C=../system-c W=work
[ -s $C/media/pack4.3330 ] || { echo "System C is not installed: ../system-c/run.sh install"; exit 1; }
for p in $(pgrep -x pdp10-ka); do
    [ "$(readlink /proc/$p/cwd)" = "$(cd $C && pwd)" ] && { echo "a simulator (pid $p) has the packs open"; exit 1; }
done
mkdir -p $W; rm -f $W/test.log
echo "installed from: $(sed 's/ [0-9]* [0-9]*$//' $C/media/userland-dir 2>/dev/null || echo '?')"
# WAIT: instructions between the STATUS request and the shutdown (SYSJOB
# looks for its command file every 15 seconds)
LOG=$PWD/$W/test.log WAIT=${WAIT:-400M}; export LOG WAIT
$C/run.sh test < /dev/null > $W/test.out 2>&1 &
RUN=$!; n=0
while kill -0 $RUN 2>/dev/null; do
    sleep 2; n=$((n + 2))
    if [ $n -ge ${TIMEOUT:-600} ]; then
        echo "no end after $n s; the last lines of $W/test.log:"; tr -d '\r' < $W/test.log | tail -15
        for p in $(pgrep -P $RUN -x pdp10-ka); do kill -9 $p; done
        wait $RUN; exit 1
    fi
done
wait $RUN
T=$(tr -d '\r' < $W/test.log); L0=$(tr -d '\r' < $C/line0.log)
ok=1
check() {   # check NAME TEXT PATTERN
    if echo "$2" | grep -aq -- "$3"; then echo "PASS $1"; else echo "FAIL $1 (no \"$3\")"; ok=; fi
}
check EXEC-1.54     "$T" '^ BBN-TENEX 1\.34\.0, BBN-SYSTEM-C (KA10 EMULATOR, SA-10) EXEC 1\.54$'
check SNDMSG        "$T" '^OPERATOR -- ok$'
check TELNET        "$T" '^User Telnet 3\.5 14-Jun-74\.'
check TELNET-HOSTS  "$T" '^BBN-TENEXB$'
check FTP           "$T" '^BBN-TENEX FTP User process 1\.22\.0$'
check READMAIL      "$(echo "$T" | sed -n '/^@READMAIL/,$p')" '^MAIL FROM THE REBUILT USERLAND\.$'
check SYSJOB-NETSER "$L0" '^ *[0-9]* NETSER .* AT '
check SYSJOB-MAILER "$L0" '^ *[0-9]* MAILER .* AT '
check HALT          "$T" 'HALT TENEX\.'
[ -n "$ok" ]
