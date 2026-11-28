#!/bin/sh
# SRI-AIC TENEX 1.33.23, SRI-AI (ARPANET host 66): KA10 with BBN pager, RP10
# with eight RP02 packs, DC10 scanner, TM10 magtape, DECtape, BBN 1 ms clock
# (no clock with the date), IMP interface.
#   run.sh install   fresh packs, refresh, users, EXEC, the date and the userland; ends at !
#   run.sh           boot on the installed packs from the packs themselves
#   run.sh dectape   the same with the swappable monitor from the boot DECtape
#   run.sh eddt      fresh packs, load the monitor, stop in EDDT (SYSLOD$G is next)
#   run.sh rebuild   boot from the packs and rebuild the monitor (rebuild.sh)
#   run.sh test      boot from the packs and smoke-test the userland
#                    (SYSTEM=sri-ai ../userland/test.sh)
#   run.sh nettest   with net: boot from the packs, FTP and mail with System C
#                    (../net/test.sh)
# "net" as a further argument connects the IMP interface (IMP 2, host 1).
# MON=dir takes the monitor from there instead of ../seed/sri-ai (install,
# eddt); the other modes take the one the packs were installed from
# (media/installed-mon) unless MON is given.
# USERLAND=dir (install) takes the userland's built files from there instead
# of ../seed/userland, for example ../userland/work/bin (userland/rebuild.sh).
# PORTOFFSET=n moves the TCP and UDP ports.  Terminal lines: telnet localhost 12348+n.
# SRI-AI has no clock with the date: every start asks for it, and the do-files
# answer with SRIDATE (mm/dd/yy hh:mm), by default today and now in 1975.
if [ -n "$MON" ]; then MON=$(cd "$MON" 2>/dev/null && pwd) || { echo "no such directory: MON"; exit 1; }; fi
if [ -n "$USERLAND" ]; then USERLAND=$(cd "$USERLAND" 2>/dev/null && pwd) || { echo "no such directory: USERLAND"; exit 1; }; fi
cd "$(dirname "$0")" || exit 1
NET=; MODE=
for a in "$@"; do case "$a" in net) NET=1;; *) MODE=$a;; esac; done
SIM=../ext/ka10-simh/BIN/pdp10-ka
[ -x $SIM ] || { echo "run ../setup.sh first"; exit 1; }
O=${PORTOFFSET:-0}
case "$MODE" in
    install|eddt) ;;
    *) [ -z "$MON" ] && [ -s media/installed-mon ] && MON=$(cat media/installed-mon) ;;
esac
MON=$(cd "${MON:-../seed/sri-ai}" 2>/dev/null && pwd)
[ -e "$MON/tenex.sav" ] || { echo "no monitor in ${MON:-../seed/sri-ai}"; exit 1; }
BOOTDIR=$MON SYSTAPE=media/boot.dta USERTAPE=media/userland.tap
DCPORT=$((12348+O)) DBUGSW=${DBUGSW:-1}
# today in 1975 (which has no 29 February), at the next minute, and never
# before the time TENEX had at the end of the last run on these packs
# (media/tenex-end, written below; or the packs' last change plus a minute):
# a clock that goes back makes newer files look older ("[YOU HAVE NEW MAIL]"
# missing, "PLEASE RECONFIRM" for the date)
t=$(date +%s) e=
[ -s media/tenex-end ] && e=$(cat media/tenex-end)
[ -z "$e" ] && [ -s media/pack7.rp02 ] && e=$(( $(stat -c %Y media/pack7.rp02) + 60 ))
[ -n "$e" ] && [ "$e" -gt "$t" ] && t=$e
t=$(( (t / 60 + 1) * 60 ))
[ -n "$SRIDATE" ] && OWNDATE= || OWNDATE=1
[ -n "$SRIDATE" ] || SRIDATE=$(date -d @$t +%m/%d/75\ %H:%M | sed 's|^02/29/|02/28/|')
# SRI's monitor ends every line on the CTY with CR, five rubouts (fill), LF:
# the line end the do-files match (rebuild.do, ../lib/dumphalt.do,
# ../userland/test.do)
CTYNL='\r\177\177\177\177\177\n'
export MON BOOTDIR SYSTAPE USERTAPE DCPORT DBUGSW SRIDATE CTYNL
# the boot DECtape carries the swappable monitor: remake it for this one;
# an install also checks that the userland tape has the USERLAND wanted
[ "$MODE" != install ] && [ -e $SYSTAPE ] && [ -e $USERTAPE ] &&
    [ "$(cat media/boot-mon 2>/dev/null)" = "$MON" ] || ./mkmedia.sh || exit 1
# SRI-AI is host 102 octal = 66 = host 1 on IMP 2 (PARAMS.AI LHOSTN 102).
if [ -n "$NET" ]; then
    printf 'set imp ncp\nset imp nodhcp\nattach -u imp %s\n' $((24052+O)):localhost:$((24051+O)) > media/net.do
else
    : > media/net.do
fi
case "$MODE" in
    install|eddt) for i in 0 1 2 3 4 5 6 7; do : > media/pack$i.rp02; done; : > printer.txt
                  echo "$MON" > media/installed-mon ;;
    *) [ -s media/pack7.rp02 ] || { echo "not installed: run.sh install"; exit 1; } ;;
esac
# Something must hold terminal line 0 of the DC10; what the system prints
# there (job 0's log) goes to line0.log.
setsid sh -c "sleep 3; tail -f /dev/null | nc 127.0.0.1 $DCPORT > line0.log 2>&1" &
HELPER=$!
cleanup() { pkill -s $HELPER 2>/dev/null; kill $HELPER 2>/dev/null; }
trap cleanup EXIT INT TERM HUP
T0=$(date +%s)
case "$MODE" in
    install) $SIM install.do ;;
    eddt)    $SIM boot.do ;;
    dectape) $SIM restart.do ;;
    rebuild) $SIM rebuild.do ;;
    test)    $SIM ../userland/test.do ;;
    nettest) $SIM ../net/test.do ;;
    "")      $SIM diskboot.do ;;
    *)       echo "run.sh [install|dectape|eddt|rebuild|test|nettest] [net]"; exit 1 ;;
esac
# TENEX's time now (for the next SRIDATE)
if [ -n "$OWNDATE" ]; then echo $(( t + $(date +%s) - T0 )) > media/tenex-end; else rm -f media/tenex-end; fi
