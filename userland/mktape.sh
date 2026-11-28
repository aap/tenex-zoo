#!/bin/sh
# mktape.sh OUT.tap: the userland of the 1.33/1.34 systems as a 7-track DUMPER
# magtape with <SYSTEM>, <SUBSYS> and <LISP> files; install.do loads it.
# OUT.list says where each file comes from.  Sources:
#   seed/userland     built on System C from ext/tenex (154-exec, cusps,
#                     other/lisp); or $USERLAND, a directory with the same
#                     fourteen files (for example userland/work/bin, what
#                     userland/rebuild.sh made)
#   ext/build-tenex   Lars Brinkhoff's builds for SUMEX-AIM TENEX 1.31
#   ext/imsss         binaries of the IMSSS TENEX 1.31 tape that run unchanged
if [ -n "$USERLAND" ]; then USERLAND=$(cd "$USERLAND" 2>/dev/null && pwd) || { echo "no such directory: USERLAND" >&2; exit 1; }; fi
cd "$(dirname "$0")/.." || exit 1
OUT=${1:?usage: mktape.sh OUT.tap}; case "$OUT" in /*) ;; *) OUT=$OLDPWD/$OUT;; esac
TOOLS=ext/tools
W=$(dirname "$OUT")/tape.tmp; rm -rf "$W"; mkdir -p "$W/system" "$W/subsys" "$W/lisp"
LIST=${OUT%.tap}.list; : > "$LIST"
add() {     # add SOURCE DIRECTORY NAME.EXT
    [ -e "$1" ] || { echo "missing: $1" >&2; exit 1; }
    d=$(echo "$2" | tr A-Z a-z)
    case "$3" in
        *.SAV) lib/ssave2sav.py -p "$1" "$W/$d/$3" || exit 1;;   # sharable saves: put back file page 1
        *)     cp "$1" "$W/$d/$3" || exit 1;;
    esac
    echo "$1 <$2>$3" >> "$LIST"
}
S=${USERLAND:-seed/userland}
add $S/exec154.sav  SYSTEM EXEC154.SAV       # becomes <SYSTEM>EXEC.SAV;15400
add $S/sysjob.sav   SYSTEM SYSJOB.SAV        # job 0 runs it; it runs what SYSJOB.RUN says
add userland/sysjob.run SYSTEM SYSJOB.RUN
add $S/netser.sav   SYSTEM NETSER.SAV
add $S/ftpsrv.sav   SYSTEM FTPSRV.SAV        # FTP and mail server; SYSJOB.RUN starts it
add userland/hosts.txt  SYSTEM HOSTS.TXT     # becomes HOST-NAME/DESCRIPTOR-FILE.TXT
add $S/pa1050.sav   SUBSYS PA1050.SAV
add $S/telnet.sav   SUBSYS TELNET.SAV
add $S/ftp.sav      SUBSYS FTP.SAV
add $S/sndmsg.sav   SUBSYS SNDMSG.SAV
add $S/readmail.sav SUBSYS READMAIL.SAV
add $S/mailer.sav   SUBSYS MAILER.SAV
add $S/stenex.unv   SUBSYS STENEX.UNV
add $S/stenex.rel   SUBSYS STENEX.REL
add $S/fail12.sav   SUBSYS FAIL.SAV
add $S/lispboot.sav LISP BOOT.SAV            # INTERLISP's bootstrap, other/lisp/unknown/boot.mac
B=ext/build-tenex/install/subsys
add $B/teco.sav     SUBSYS TECO.SAV
add $B/loader.sav   SUBSYS LOADER.SAV        # LOADER 57
add $B/jobdat.rel   SUBSYS JOBDAT.REL
add $B/runfil.sav   SUBSYS RUNFIL.SAV
add $B/ccl.sav      SUBSYS CCL.SAV
add $B/macro.sav    SUBSYS MACRO50.SAV
I=ext/imsss/files/subsys
add $I/xmacro.sav.1 SUBSYS MACRO.SAV         # MACRO 53A(1152)
add $I/link10.sav.4 SUBSYS LINK10.SAV
add $I/uddt.sav.8   SUBSYS UDDT.SAV
add $I/sddt.sav.7   SUBSYS SDDT.SAV
add $I/iddt.sav.1   SUBSYS IDDT.SAV
add $I/srccom.sav.1 SUBSYS SRCCOM.SAV
add $I/runoff.sav.2 SUBSYS RUNOFF.SAV
add $I/sos.sav.5    SUBSYS SOS.SAV
add $I/pip.sav.1    SUBSYS PIP.SAV
add $I/cref.sav.2   SUBSYS CREF.SAV
add $I/delver.sav.2 SUBSYS DELVER.SAV
add $I/copym.sav.1  SUBSYS COPYM.SAV
add $I/files.sav.2  SUBSYS FILES.SAV
add $I/lisp.sav.5   SUBSYS LISP.SAV          # INTERLISP-10 21-JAN-76, a MAKESYS: runs <LISP>BOOT.SAV
T=$PWD/$TOOLS
( cd "$W" && "$T"/mini-dumper -c0f ../tape.dmp system/* subsys/* lisp/* >/dev/null ) || exit 1
"$T"/cat36 -Wtape -Xtape7 "$W/../tape.dmp" > "$OUT" < /dev/null || exit 1
rm -rf "$W" "$(dirname "$OUT")/tape.dmp"
echo "$OUT: $(wc -l < "$LIST") files"
