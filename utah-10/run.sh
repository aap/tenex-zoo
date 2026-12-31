#!/bin/sh
# TENEX 1.28 (BBN, Nov-Dec 1971), configured as UTAH-10 (ARPANET host 4: IMP
# 4, host 0; the configuration is chosen, see README.md): KA10 with BBN
# pager, RP10 with two RP02 packs, no drum, DC10 scanner, TM10 magtape,
# DECtape, IMP interface; no clock with the date.
#   run.sh install   fresh packs, refresh, users, EXEC, the date and the
#                    programs; ends logged in as OPERATOR at !
#   run.sh           boot the installed packs (resident monitor loaded by
#                    simh, the swappable one from the boot DECtape: SYSGO1)
#   run.sh eddt      fresh packs, monitor loaded, stops in EDDT (SYSLOD$G next)
#   run.sh rebuild   boot and rebuild the monitor on UTAH-10 (rebuild.sh)
#   run.sh test      boot and run the scripted session of test.do (test.sh)
# "net" as a further argument connects the IMP interface (IMP 4, host 0).
# MON=dir takes the monitor and the programs from there instead of
# ../seed/utah-10 (install, eddt); the other modes take the ones the packs
# were installed from (media/installed-mon) unless MON is given.
# PORTOFFSET=n moves the TCP and UDP ports.  Terminal lines: telnet
# localhost 12350+n.  For a network described elsewhere (arpanet-zoo):
# DCPORT=port (the terminal lines), IMPLINK=local:host:remote (the UDP link
# to the IMP, as for simh's attach -u), PDP10KA=file (another build of the
# simulator).
# There is no clock with the date: every start asks for it, and the do-files
# answer with UDATE (mm/dd/yy hh:mm), by default today and now in 1972.
if [ -n "$MON" ]; then MON=$(cd "$MON" 2>/dev/null && pwd) || { echo "no such directory: MON"; exit 1; }; fi
cd "$(dirname "$0")" || exit 1
NET=; MODE=
for a in "$@"; do case "$a" in net) NET=1;; *) MODE=$a;; esac; done
SIM=${PDP10KA:-../ext/ka10-simh/BIN/pdp10-ka}
[ -x $SIM ] || { echo "run ../setup.sh first"; exit 1; }
O=${PORTOFFSET:-0}
case "$MODE" in
    install|eddt) ;;
    *) [ -z "$MON" ] && [ -s media/installed-mon ] && MON=$(cat media/installed-mon) ;;
esac
MON=$(cd "${MON:-../seed/utah-10}" 2>/dev/null && pwd)
[ -e "$MON/tenex.sav" ] || { echo "no monitor in ${MON:-../seed/utah-10}"; exit 1; }
BOOTDIR=$MON SYSTAPE=media/boot.dta USERTAPE=media/userland.tap
DCPORT=${DCPORT:-$((12350+O))}
# today in 1972, at the next minute, and never before the time TENEX had at
# the end of the last run on these packs (media/tenex-end, written below; or
# the packs' last change plus a minute)
t=$(date +%s) e=
[ -s media/tenex-end ] && e=$(cat media/tenex-end)
[ -z "$e" ] && [ -s media/pack0.rp02 ] && e=$(( $(stat -c %Y media/pack0.rp02) + 60 ))
[ -n "$e" ] && [ "$e" -gt "$t" ] && t=$e
t=$(( (t / 60 + 1) * 60 ))
[ -n "$UDATE" ] && OWNDATE= || OWNDATE=1
[ -n "$UDATE" ] || UDATE=$(date -d @$t +%m/%d/72\ %H:%M)
export MON BOOTDIR SYSTAPE USERTAPE DCPORT UDATE
# the boot DECtape carries the swappable monitor: remade for this monitor
[ "$MODE" != install ] && [ -e $SYSTAPE ] && [ -e $USERTAPE ] &&
    [ "$(cat media/boot-mon 2>/dev/null)" = "$MON" ] || ./mkmedia.sh || exit 1
# UTAH-10 is host 4 = host 0 on IMP 4 (FSSYSU.MAC LHOSTN 4).  127.0.0.1, not
# localhost: that may be ::1, and the IMP sends to 127.0.0.1.
if [ -n "$IMPLINK" ]; then
    printf 'set imp ncp\nset imp nodhcp\nattach -u imp %s\n' "$IMPLINK" > media/net.do
elif [ -n "$NET" ]; then
    printf 'set imp ncp\nset imp nodhcp\nattach -u imp %s\n' $((25052+O)):127.0.0.1:$((25051+O)) > media/net.do
else
    : > media/net.do
fi
case "$MODE" in
    install|eddt) : > media/pack0.rp02; : > media/pack1.rp02
                  echo "$MON" > media/installed-mon ;;
    *) [ -s media/pack0.rp02 ] || { echo "not installed: run.sh install"; exit 1; } ;;
esac
# the boot DECtape is attached with write access (1.28's MOUNT wants it):
# a copy, so that the one made by mkmedia.sh stays as it is
cp $SYSTAPE media/dta0.dta && SYSTAPE=media/dta0.dta && export SYSTAPE
# Something must hold terminal line 0 of the DC10, or the CTY does not get
# the operator's job; what the system prints there goes to line0.log.
setsid sh -c "sleep 3; tail -f /dev/null | nc 127.0.0.1 $DCPORT > line0.log 2>&1" &
HELPER=$!
# On the net: NETSER on DC10 line 1, logged in as OPERATOR, once the EXEC has
# the date (restart.do touches media/up).  1.28's own way, job 1 starting
# <SYSTEM>NETSER.SAV detached at boot (swpmon.mac RUNNET), does not serve
# here: this NETSER opens its sockets only in a job with a terminal
# (README, "The network").  What NETSER's line shows goes to netser.log.
rm -f media/up; NHELPER=
if [ -z "$MODE" ] && [ -s media/net.do ]; then
    setsid sh -c "while [ ! -e media/up ]; do sleep 1; done; sleep 3
        { sleep 2; printf '\\003'; sleep 5; printf 'LOGIN OPERATOR OPERATOR 1\\r'; sleep 5
          printf 'ENABLE\\r'; sleep 2; printf 'RUN <SUBSYS>NETSER.SAV\\r'; exec tail -f /dev/null; } |
        nc 127.0.0.1 $DCPORT > netser.log 2>&1" &
    NHELPER=$!
fi
cleanup() { pkill -s $HELPER 2>/dev/null; kill $HELPER 2>/dev/null
            [ -n "$NHELPER" ] && { pkill -s $NHELPER 2>/dev/null; kill $NHELPER 2>/dev/null; }; }
trap cleanup EXIT INT TERM HUP
T0=$(date +%s)
case "$MODE" in
    install) $SIM install.do ;;
    eddt)    $SIM boot.do ;;
    rebuild) $SIM rebuild.do ;;
    test)    $SIM test.do ;;
    "")      $SIM restart.do ;;
    *)       echo "run.sh [install|eddt|rebuild|test] [net]"; exit 1 ;;
esac
# TENEX's time now (for the next UDATE)
if [ -n "$OWNDATE" ]; then echo $(( t + $(date +%s) - T0 )) > media/tenex-end; else rm -f media/tenex-end; fi
