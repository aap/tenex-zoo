#!/bin/sh
# test.sh: network test of the installed, halted System C and SRI-AI
# (test.do): starts both IMPs and both systems at once; on each system GUEST
# FTPs to the other (log in, SEND a file, GET it back, DIR), sends mail to
# GUEST and to NOBODY there, types the file that came back, waits, logs in
# again and reads the other system's mail; then each halts its TENEX, and the
# IMPs are stopped.  Prints PASS/FAIL lines (11 for each system).  Consoles:
# work/test-system-c.log, work/test-sri-ai.log; operator lines:
# ../system-c/line0.log, ../sri-ai/line0.log.  PORTOFFSET as for run.sh;
# TIMEOUT=seconds (900); WAITMAIL=instructions before the mail is read (1500M).
cd "$(dirname "$0")" || exit 1
W=$PWD/work Z=$PWD/..
for s in system-c:pack4.3330 sri-ai:pack7.rp02; do
    [ -s ../${s%:*}/media/${s#*:} ] || { echo "${s%:*} is not installed: ../${s%:*}/run.sh install"; exit 1; }
done
for p in $(pgrep -x pdp10-ka) $(pgrep -x h316); do
    case "$(readlink /proc/$p/cwd)" in
        "$(cd ../system-c && pwd)"|"$(cd ../sri-ai && pwd)"|"$W") echo "a simulator (pid $p) of this tree is running"; exit 1;;
    esac
done
H316=${H316:-$Z/ext/open-simh/BIN/h316}; export H316
[ -x "$H316" ] || { echo "IMP simulator not built: run ../setup.sh"; exit 1; }
mkdir -p $W; rm -f $W/test-system-c.log $W/test-sri-ai.log
WAITMAIL=${WAITMAIL:-1500M}; export WAITMAIL
t0=$(date +%s)
# the IMPs (they repeat their state to the hosts, so the order does not
# matter, but systems started long after their IMP need minutes to connect)
./imp.sh 49 < /dev/null > $W/imp49.out 2>&1 & I49=$!
./imp.sh 2  < /dev/null > $W/imp2.out 2>&1 & I2=$!
LOG=$W/test-system-c.log PEER=SRI-AI ME=BBN-TENEX RMANSWER='\r' \
    ../system-c/run.sh nettest net < /dev/null > $W/test-system-c.out 2>&1 & RC=$!
LOG=$W/test-sri-ai.log PEER=BBN-TENEX ME=SRI-AI RMANSWER=D \
    ../sri-ai/run.sh nettest net < /dev/null > $W/test-sri-ai.out 2>&1 & RS=$!
n=0
while kill -0 $RC 2>/dev/null || kill -0 $RS 2>/dev/null; do
    sleep 2; n=$((n + 2))
    if [ $n -ge ${TIMEOUT:-900} ]; then
        for s in system-c:$RC sri-ai:$RS; do
            kill -0 ${s#*:} 2>/dev/null || continue
            echo "no end after $n s on ${s%:*}; the last lines of work/test-${s%:*}.log:"
            tr -d '\r\177' < $W/test-${s%:*}.log | tail -12
            for p in $(pgrep -P ${s#*:} -x pdp10-ka); do kill -9 $p; done
        done
        break
    fi
done
wait $RC $RS
echo "systems done after $(( $(date +%s) - t0 )) s"
# the IMPs: SIGTERM stops the simulation, simh reads EOF and ends
for p in $I49 $I2; do kill $p 2>/dev/null; done
sleep 2
for p in $I49 $I2; do kill -0 $p 2>/dev/null && kill -9 $p; done
wait $I49 $I2 2>/dev/null
ok=1
check() {   # check NAME TEXT PATTERN
    if echo "$2" | grep -aq -- "$3"; then echo "PASS $1"; else echo "FAIL $1 (no \"$3\")"; ok=; fi
}
for s in system-c:BBN-TENEX:SRI-AI sri-ai:SRI-AI:BBN-TENEX; do
    S=${s%%:*} ME=$(echo $s | cut -d: -f2) P=${s##*:}
    # (SRI's CTY puts rubouts between CR and LF)
    T=$(tr -d '\r\177' < $W/test-$S.log)
    echo "== $S (FTP and mail to $P)"
    check FTP-CONNECT  "$T" "< $P FTP Server 1\\.43\\.0\\.0 - at "
    check FTP-LOGIN    "$T" '^\*< Login completed\.$\|^< Login completed\.$'
    check FTP-SEND     "$T" "^< Store of <GUEST>$ME\\.TXT;"
    check FTP-GET      "$T" "^< Retrieve of <GUEST>$ME\\.TXT;"
    check FTP-DIR      "$(echo "$T" | sed -n '/^\*DIR$/,/^\*BYE$/p')" "^$ME\\.TXT;"
    check FTP-BACK     "$(echo "$T" | sed -n '/^@TYPE BACK\.TXT$/,/^@LOGOUT$/p')" "^NETTEST FILE FROM $ME\\.\$"
    check MAIL-SENT    "$T" "^GUEST at $P -- ok\$"
    check MAIL-REFUSED "$T" "^NOBODY at $P -- can't -- No such mailbox at this site\\.\$"
    R=$(echo "$T" | sed -n '/^@READMAIL$/,/^-------$/p')
    check MAIL-NOTICE  "$(echo "$T" | sed -n '/^@TYPE BACK\.TXT$/,/^@READMAIL$/p')" '\[YOU HAVE NEW MAIL\]'
    check READMAIL     "$(echo "$R" | sed -n "/^From: GUEST at $P\$/,\$p")" "^NETWORK MAIL FROM $P\\.\$"
    check HALT         "$T" 'HALT TENEX\.'
done
[ -n "$ok" ]
