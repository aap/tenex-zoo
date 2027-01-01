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
#   run.sh demo      (LDS1=1) boot, assemble demo/DPTEST.MAC, run it on the
#                    E&S LDS-1 for some seconds, halt (demo.do; test.sh)
# "net" as a further argument connects the IMP interface (IMP 4, host 0);
# job 1 runs <SYSTEM>NETSER.SAV, NETSER the FTP server (README, "FTP").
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
# LDS1=1: the E&S LDS-1 display at device 130 and BBN's 1 ms clock at device
# 20 (OAP) are switched on; install takes ../seed/utah-10-lds1, the monitor
# with the display's driver (README.md, "The display").  No window unless
# LDS1WINDOW=1 (SDL_VIDEODRIVER=dummy otherwise); the picture goes to
# LDS1SCOPE (default media/lds1.scope) as text: every line and point, "R"
# at each 1/30 s of display time; demo/scope2png.py makes a PNG of it.
# OAPBATCH=n: the clock served n ticks at a time (default 10: the simulator
# idles; 1: every tick on time, half a host CPU).  LDS1DEBUG=cono;coni;data
# (;instr): the device's trace into LDS1LOG (default lds1.log).
if [ -n "$MON" ]; then MON=$(cd "$MON" 2>/dev/null && pwd) || { echo "no such directory: MON"; exit 1; }; fi
cd "$(dirname "$0")" || exit 1
NET=; MODE=
for a in "$@"; do case "$a" in net) NET=1;; *) MODE=$a;; esac; done
SIM=${PDP10KA:-../ext/ka10-simh/BIN/pdp10-ka}
[ -x $SIM ] || { echo "run ../setup.sh first"; exit 1; }
# one simulator on these packs at a time (as test.sh): another one that has
# them open (its directory is this one) is not disturbed
for p in $(pgrep -x "$(basename $SIM)"); do
    [ "$(readlink /proc/$p/cwd)" = "$PWD" ] && { echo "a simulator (pid $p) has the packs open"; exit 1; }
done
O=${PORTOFFSET:-0}
case "$MODE" in
    install|eddt) ;;
    *) [ -z "$MON" ] && [ -s media/installed-mon ] && MON=$(cat media/installed-mon) ;;
esac
SEED=../seed/utah-10${LDS1:+-lds1}
MON=$(cd "${MON:-$SEED}" 2>/dev/null && pwd)
[ -e "$MON/tenex.sav" ] || { echo "no monitor in ${MON:-$SEED}"; exit 1; }
# the display needs the two devices in the simulator (arpanet-zoo's and
# ../setup.sh's have them, from the patches 0014 and 0015)
if [ -n "$LDS1" ]; then
    printf 'show lds1\nshow oap\nexit\n' | SDL_VIDEODRIVER=dummy $SIM 2>&1 | grep -aq '^sim> OAP' ||
        { echo "LDS1=1: the simulator $SIM has no LDS1 and OAP devices (../setup.sh builds one that has)"; exit 1; }
elif grep -aq 'LDS-1' "$MON/bugstrings.txt" 2>/dev/null; then
    echo "(the monitor has the LDS-1's driver: LDS1=1 switches the display on)"
fi
# the variant with the display is known by the LDS-1's BUGCHK in its monitor
if [ -n "$LDS1" ] && ! grep -aq 'LDS-1' "$MON/bugstrings.txt" 2>/dev/null; then
    [ "$MODE" = demo ] &&
        { echo "run.sh demo: installed without the display ($MON has no LDS-1 driver): LDS1=1 ./run.sh install"; exit 1; }
    echo "(LDS1=1, but the monitor $MON has no LDS-1 driver: the display and the 1 ms clock are on, no JSYS drives the display)"
fi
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
if [ -n "$LDS1" ]; then
    [ "$MODE" = demo ] && mkdir -p work && LDS1SCOPE=${LDS1SCOPE:-$PWD/work/demo.scope}
    LDS1SCOPE=${LDS1SCOPE:-$PWD/media/lds1.scope}
    { echo 'set oap enable'
      echo "deposit oap batch ${OAPBATCH:-10}"
      echo 'set lds1 enable'
      echo "set lds1 scope=$LDS1SCOPE"
      if [ -n "$LDS1DEBUG" ]; then
          echo "set debug ${LDS1LOG:-$PWD/lds1.log}"
          echo "set lds1 debug=$LDS1DEBUG"
      fi
    } > media/lds1.do
    [ -n "$LDS1WINDOW" ] || { SDL_VIDEODRIVER=dummy; export SDL_VIDEODRIVER; }
else
    : > media/lds1.do
fi
# the boot DECtape is attached with write access (1.28's MOUNT wants it):
# a copy, so that the one made by mkmedia.sh stays as it is
cp $SYSTAPE media/dta0.dta && SYSTAPE=media/dta0.dta && export SYSTAPE
# Something must hold terminal line 0 of the DC10, or the CTY does not get
# the operator's job; what the system prints there goes to line0.log.
setsid sh -c "sleep 3; tail -f /dev/null | nc 127.0.0.1 $DCPORT > line0.log 2>&1" &
HELPER=$!
rm -f media/up
# On the net, job 1 starts <SYSTEM>NETSER.SAV detached at boot (swpmon.mac
# RUNNET), and NETSER the FTP server (README, "The network").
cleanup() { pkill -s $HELPER 2>/dev/null; kill $HELPER 2>/dev/null; }
trap cleanup EXIT INT TERM HUP
T0=$(date +%s)
case "$MODE" in
    install) $SIM install.do ;;
    eddt)    $SIM boot.do ;;
    rebuild) $SIM rebuild.do ;;
    test)    $SIM test.do ;;
    demo)    [ -n "$LDS1" ] || { echo "run.sh demo wants LDS1=1"; exit 1; }
             LOG=${LOG:-$PWD/work/demo.log}; export LOG
             $SIM demo.do
             python3 -I demo/scope2png.py "$LDS1SCOPE" work/demo.png ;;
    "")      $SIM restart.do ;;
    *)       echo "run.sh [install|eddt|rebuild|test|demo] [net]"; exit 1 ;;
esac
# TENEX's time now (for the next UDATE)
if [ -n "$OWNDATE" ]; then echo $(( t + $(date +%s) - T0 )) > media/tenex-end; else rm -f media/tenex-end; fi
