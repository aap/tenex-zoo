#!/bin/sh
# SUMEX-AIM TENEX 1.31.82, SUMEX-AIM (ARPANET host 56): KI10 with 512K, RP10
# with seven RP03 packs, two RES-10 drums on the DDC, DK10 clock, DC10
# scanner, TM10 magtape, DECtape, LP10; TYMNET base and IMP interface
# enabled, not connected.
#   run.sh install   fresh packs, refresh, users, EXEC, the date and the userland; ends at !
#   run.sh           boot on the installed packs from the packs themselves
#   run.sh dectape   the same with the swappable monitor from the boot DECtape
#   run.sh eddt      fresh packs, load the monitor, stop in EDDT (SYSLOD$G is next)
#   run.sh rebuild   boot from the packs and rebuild the monitor (rebuild.sh)
#   run.sh test      fresh packs, install and part 1 of the smoke test (test.sh)
#   run.sh check     boot from the packs and part 2 of the smoke test (test.sh)
# MON=dir takes the monitor from there instead of ../seed/sumex (install,
# eddt, test); the other modes take the one the packs were installed from
# (media/installed-mon) unless MON is given.  A patch.do in that directory is
# done after the monitor is loaded (only bootstrap.sh makes one).
# PORTOFFSET=n moves the TCP port.  Terminal lines: telnet localhost 12349+n.
# The EXEC asks for the date at every start; the do-files answer with
# SUMEXDATE (mm/dd/yy hh:mm), by default today and now in 1977.
if [ -n "$MON" ]; then MON=$(cd "$MON" 2>/dev/null && pwd) || { echo "no such directory: MON"; exit 1; }; fi
cd "$(dirname "$0")" || exit 1
MODE=$1
SIM=../ext/ka10-simh/BIN/pdp10-ki
[ -x $SIM ] || { echo "no KI10 simulator: run ../setup.sh first"; exit 1; }
O=${PORTOFFSET:-0}
case "$MODE" in
    install|eddt|test) ;;
    *) [ -z "$MON" ] && [ -s media/installed-mon ] && MON=$(cat media/installed-mon) ;;
esac
MON=$(cd "${MON:-../seed/sumex}" 2>/dev/null && pwd)
[ -e "$MON/tenex.sav" ] || { echo "no monitor in ${MON:-../seed/sumex}"; exit 1; }
BOOTDIR=$MON SYSTAPE=media/boot.dta USERTAPE=media/userland.tap
DCPORT=$((12349+O)) TYMPORT=$((12350+O)) DBUGSW=${DBUGSW:-1}
# today in 1977 (which has no 29 February), at the next minute, and never
# before the time TENEX had at the end of the last run on these packs
# (media/tenex-end, written below; or the packs' last change plus a minute):
# a clock that goes back makes newer files look older
t=$(date +%s) e=
[ -s media/tenex-end ] && e=$(cat media/tenex-end)
[ -z "$e" ] && [ -s media/pack6.rp03 ] && e=$(( $(stat -c %Y media/pack6.rp03) + 60 ))
[ -n "$e" ] && [ "$e" -gt "$t" ] && t=$e
t=$(( (t / 60 + 1) * 60 ))
[ -n "$SUMEXDATE" ] && OWNDATE= || OWNDATE=1
[ -n "$SUMEXDATE" ] || SUMEXDATE=$(date -d @$t +%m/%d/77\ %H:%M | sed 's|^02/29/|02/28/|')
# the boot on the packs: RLRMON from the monitor's directory reads the
# resident monitor from the disk; without RLRMON (only the first bootstrap,
# bootstrap.sh) simh loads it and the swappable part comes from the DECtape
BOOT=diskboot; [ -e "$MON/rlrmon.sumex-aim" ] || BOOT=dtaboot
export MON BOOTDIR SYSTAPE USERTAPE DCPORT TYMPORT DBUGSW SUMEXDATE BOOT
# the boot DECtape carries the swappable monitor: remade for this one
[ "$MODE" != install ] && [ "$MODE" != test ] && [ -e $SYSTAPE ] && [ -e $USERTAPE ] &&
    [ "$(cat media/boot-mon 2>/dev/null)" = "$MON" ] || ./mkmedia.sh || exit 1
if [ -e "$MON/patch.do" ]; then cp "$MON/patch.do" media/patch.do; else : > media/patch.do; fi
if [ -e "$MON/bugtable.sumex-aim" ]; then
    printf '%s\n' 'expect "\n!" send "COPY DTA0:BUGTAB.SMX <SYSTEM>BUGTABLE.SUMEX-AIM;13182\r"; continue' \
        'expect "[New file]" send "\r"; continue' > media/bugtable.do
else : > media/bugtable.do; fi
case "$MODE" in
    install|eddt|test) for i in 0 1 2 3 4 5 6; do : > media/pack$i.rp03; done
                  for i in 0 1; do : > media/drum$i.ddc; done; : > printer.txt
                  echo "$MON" > media/installed-mon ;;
    *) [ -s media/pack6.rp03 ] || { echo "not installed: run.sh install"; exit 1; } ;;
esac
# Something must hold terminal line 0 of the DC10, SUMEX's logging
# terminal; what the system prints there goes to line0.log.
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
    test)    $SIM test.do ;;
    check)   $SIM check.do ;;
    "")      if [ $BOOT = diskboot ]; then $SIM diskboot.do; else $SIM restart.do; fi ;;
    *)       echo "run.sh [install|dectape|eddt|rebuild|test|check]"; exit 1 ;;
esac
# TENEX's time now (for the next SUMEXDATE)
if [ -n "$OWNDATE" ]; then echo $(( t + $(date +%s) - T0 )) > media/tenex-end; else rm -f media/tenex-end; fi
