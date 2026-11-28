#!/bin/sh
# test.sh: smoke test of the installed userland (test.do), on the installed,
# halted System C, or SRI-AI with SYSTEM=sri-ai: boots it, as GUEST sends mail
# with SNDMSG, lists the host table in TELNET, starts FTP, has INTERLISP add,
# define a function and call it; as OPERATOR reads the mail with READMAIL and
# asks SYSJOB for STATUS (NETSER, FTPSRV and MAILER should be running);
# halts TENEX.
# Prints PASS/FAIL lines.  Console: work/test.log (work/test-sri-ai.log); line
# 0: ../$SYSTEM/line0.log.  PORTOFFSET as for run.sh; TIMEOUT=seconds (600).
cd "$(dirname "$0")" || exit 1
SYSTEM=${SYSTEM:-system-c}
case "$SYSTEM" in
    system-c) PACK=pack4.3330 TL=test
              HERALD='BBN-TENEX 1\.34\.0, BBN-SYSTEM-C (KA10 EMULATOR, SA-10)' FTPHOST=BBN-TENEX
              RMANSWER='\r' ;;     # READMAIL: RETURN prints the new mail
    sri-ai)   PACK=pack7.rp02 TL=test-sri-ai
              HERALD='SRI-AIC Tenex 1\.33\.23, SRI-AI (KA10 EMULATOR)' FTPHOST=SRI-AI
              RMANSWER=D ;;         # "? Need a date" for a RETURN: D and a date
    *) echo "SYSTEM is system-c or sri-ai"; exit 1 ;;
esac
C=../$SYSTEM W=work
[ -s $C/media/$PACK ] || { echo "$SYSTEM is not installed: ../$SYSTEM/run.sh install"; exit 1; }
for p in $(pgrep -x pdp10-ka); do
    [ "$(readlink /proc/$p/cwd)" = "$(cd $C && pwd)" ] && { echo "a simulator (pid $p) has the packs open"; exit 1; }
done
mkdir -p $W; rm -f $W/$TL.log
echo "installed from: $(sed 's/ [0-9]* [0-9]*$//' $C/media/userland-dir 2>/dev/null || echo '?')"
# WAIT: instructions between SYSJOB's taking the STATUS request (it looks
# for its command file every 15 seconds; test.do waits for that) and the
# shutdown
LOG=$PWD/$W/$TL.log WAIT=${WAIT:-400M}; export LOG WAIT RMANSWER
$C/run.sh test < /dev/null > $W/$TL.out 2>&1 &
RUN=$!; n=0
while kill -0 $RUN 2>/dev/null; do
    sleep 2; n=$((n + 2))
    if [ $n -ge ${TIMEOUT:-600} ]; then
        echo "no end after $n s; the last lines of $W/$TL.log:"; tr -d '\r\177' < $W/$TL.log | tail -15
        for p in $(pgrep -P $RUN -x pdp10-ka); do kill -9 $p; done
        wait $RUN; exit 1
    fi
done
wait $RUN
# (SRI's CTY puts rubouts between CR and LF)
T=$(tr -d '\r\177' < $W/$TL.log); L0=$(tr -d '\r\177' < $C/line0.log)
ok=1
check() {   # check NAME TEXT PATTERN
    if echo "$2" | grep -aq -- "$3"; then echo "PASS $1"; else echo "FAIL $1 (no \"$3\")"; ok=; fi
}
check EXEC-1.54     "$T" "^ $HERALD EXEC 1\\.54\$"
check SNDMSG        "$T" '^OPERATOR -- ok$'
check TELNET        "$T" '^User Telnet 3\.5 14-Jun-74\.'
check TELNET-HOSTS  "$T" '^BBN-TENEXB$'
check FTP           "$T" "^$FTPHOST FTP User process 1\\.22\\.0\$"
# INTERLISP: from the EXEC's LISP to the EXEC prompt after (LOGOUT)
LI=$(echo "$T" | sed -n '/^@LISP$/,/^_*(LOGOUT)$/p')
check LISP          "$LI" '^INTERLISP-10  21-JAN-76 '
check LISP-PLUS     "$LI" '^5$'
check LISP-DEFINEQ  "$LI" '^(SQUARE)$'
check LISP-CALL     "$LI" '^144$'
check LISP-LOGOUT   "$(echo "$T" | sed -n '/^_*(LOGOUT)$/{n;p;}')" '^@'
check READMAIL      "$(echo "$T" | sed -n '/^@READMAIL/,$p')" '^MAIL FROM THE REBUILT USERLAND\.$'
check SYSJOB-NETSER "$L0" '^ *[0-9]* NETSER .* AT '
check SYSJOB-FTPSRV "$L0" '^ *[0-9]* FTPSRV .* AT '
check SYSJOB-MAILER "$L0" '^ *[0-9]* MAILER .* AT '
check HALT          "$T" 'HALT TENEX\.'
[ -n "$ok" ]
