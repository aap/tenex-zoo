#!/bin/sh
# BBN TENEX 1.34, System C (BBN-SYSTEM-C, ARPANET host 241): KA10 with BBN
# pager, SA-10 channel adapter with five 3330-1 packs, DC10 scanner, TM10
# magtape, DECtape, BBN real-time clock, IMP interface.
#   run.sh install   fresh packs, refresh, users, EXEC and the userland; ends at !
#   run.sh           boot on the installed packs from the packs themselves
#   run.sh dectape   the same with the swappable monitor from the boot DECtape
#   run.sh eddt      fresh packs, load the monitor, stop in EDDT (SYSLOD$G is next)
#   run.sh rebuild   boot from the packs and rebuild the monitor (rebuild.sh)
#   run.sh userland  boot from the packs and rebuild the userland (../userland/rebuild.sh)
#   run.sh test      boot from the packs and smoke-test the userland (../userland/test.sh)
#   run.sh nettest   with net: boot from the packs, FTP and mail with SRI-AI (../net/test.sh)
# "net" as a further argument connects the IMP interface (IMP 49, host 3).
# MON=dir takes the monitor from there instead of ../seed/system-c (install,
# eddt); the other modes take the one the packs were installed from
# (media/installed-mon) unless MON is given.
# USERLAND=dir (install) takes the userland's built files from there instead
# of ../seed/userland, for example ../userland/work/bin (userland/rebuild.sh).
# STUFFED=1 (install) adds the stuffed userland (../userland/stuffed: the
# programs of its MANIFEST, from ../seed/userland-stuffed) and the directories
# <SYSSUP>, <EMACS>, <DOC>; it needs a simulator with lib/simh-patches (setup.sh).
# PORTOFFSET=n moves the TCP and UDP ports.  Terminal lines: telnet localhost 12347+n.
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
MON=$(cd "${MON:-../seed/system-c}" 2>/dev/null && pwd)
[ -e "$MON/tenex.sav" ] || { echo "no monitor in ${MON:-../seed/system-c}"; exit 1; }
BOOTDIR=$MON SYSTAPE=media/boot.dta USERTAPE=media/userland.tap STUFFTAPE=media/stuffed.tap
DCPORT=$((12347+O)) DBUGSW=${DBUGSW:-1}
# the CTY's line end, for the do-files shared with SRI-AI (../lib/dumphalt.do,
# ../userland/test.do)
CTYNL='\r\n'
export MON BOOTDIR SYSTAPE USERTAPE STUFFTAPE DCPORT DBUGSW CTYNL
[ "$MODE" = install ] || STUFFED=
export STUFFED
# the boot DECtape carries the swappable monitor: remake it for this one;
# an install also checks that the userland tape has the USERLAND wanted
[ "$MODE" != install ] && [ -e $SYSTAPE ] && [ -e $USERTAPE ] &&
    [ "$(cat media/boot-mon 2>/dev/null)" = "$MON" ] || ./mkmedia.sh || exit 1
if [ -n "$NET" ]; then
    printf 'set imp ncp\nset imp nodhcp\nattach -u imp %s\n' $((23052+O)):localhost:$((23051+O)) > media/net.do
else
    : > media/net.do
fi
: > media/debug.do
[ -n "$SADEBUG" ] && printf 'set sa debug=CMD;STATUS;BMX;EXP;CONO\nset sad debug=CMD;DETAIL;EXP\nset debug -n sa10-debug.log\n' > media/debug.do
case "$MODE" in
    install|eddt) for i in 0 1 2 3 4; do : > media/pack$i.3330; done; : > printer.txt
                  echo "$MON" > media/installed-mon
                  # install.do loads the stuffed userland's tape after the userland's
                  if [ -n "$STUFFED" ]; then
                      echo 'do ../userland/stuffed/install.do' > media/stuffed.do
                      cksum < ../userland/stuffed/MANIFEST > media/installed-stuffed
                  else
                      : > media/stuffed.do; rm -f media/installed-stuffed
                  fi ;;
    *) [ -s media/pack4.3330 ] || { echo "not installed: run.sh install"; exit 1; } ;;
esac
# Something must hold terminal line 0 of the DC10; what the system prints
# there (the operator's log) goes to line0.log.
setsid sh -c "sleep 3; tail -f /dev/null | nc 127.0.0.1 $DCPORT > line0.log 2>&1" &
HELPER=$!
cleanup() { pkill -s $HELPER 2>/dev/null; kill $HELPER 2>/dev/null; }
trap cleanup EXIT INT TERM HUP
case "$MODE" in
    install) $SIM install.do ;;
    eddt)    $SIM boot.do ;;
    dectape) $SIM restart.do ;;
    rebuild) $SIM rebuild.do ;;
    userland) $SIM ../userland/rebuild.do ;;
    test)    $SIM ../userland/test.do ;;
    nettest) $SIM ../net/test.do ;;
    "")      $SIM diskboot.do ;;
    *)       echo "run.sh [install|dectape|eddt|rebuild|userland|test|nettest] [net]"; exit 1 ;;
esac
