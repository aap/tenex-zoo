#!/bin/sh
# mktape.sh OUT.tap: the SUMEX userland as a DUMPER magtape (9-track: the
# TM10 of simh/hardware.do, as in build-tenex) with
# <SUBSYS> and <LISP> files; simh/userland.do loads it.  OUT.list says where
# each file comes from.  Not the userland of the 1.33/1.34 systems
# (../userland): SUMEX-AIM TENEX 1.31 has an older JSYS set, and the EXEC
# is Lars Brinkhoff's EXEC 1.51 (on the boot DECtape, mkmedia.sh).  Sources:
#   ext/build-tenex   Lars Brinkhoff's builds for SUMEX-AIM TENEX 1.31
#   ext/imsss         binaries of the IMSSS TENEX 1.31 tape
#   seed/userland     INTERLISP's BOOT.SAV (built on System C)
cd "$(dirname "$0")/.." || exit 1
OUT=${1:?usage: mktape.sh OUT.tap}; case "$OUT" in /*) ;; *) OUT=$OLDPWD/$OUT;; esac
TOOLS=ext/tools
W=$(dirname "$OUT")/tape.tmp; rm -rf "$W"; mkdir -p "$W/subsys" "$W/lisp"
LIST=${OUT%.tap}.list; : > "$LIST"
add() {     # add SOURCE DIRECTORY NAME.EXT
    [ -s "$1" ] || { echo "missing or empty: $1" >&2; exit 1; }
    d=$(echo "$2" | tr A-Z a-z)
    case "$3" in
        *.SAV) lib/ssave2sav.py -p "$1" "$W/$d/$3" || exit 1;;   # sharable saves: put back file page 1
        *)     cp "$1" "$W/$d/$3" || exit 1;;
    esac
    echo "$1 <$2>$3" >> "$LIST"
}
B=ext/build-tenex/install/subsys
add $B/teco.sav     SUBSYS TECO.SAV          # TECO 1.29
add $B/macro.sav    SUBSYS MACRO.SAV         # MACRO 50; the monitor is built with it (../rebuild.sh)
add $B/loader.sav   SUBSYS LOADER.SAV
add $B/jobdat.rel   SUBSYS JOBDAT.REL
add $B/ccl.sav      SUBSYS CCL.SAV           # COMPILE etc.; the monitor build uses its COM
add $B/runfil.sav   SUBSYS RUNFIL.SAV
add $B/fail.sav     SUBSYS FAIL.SAV
add $B/stenex.unv   SUBSYS STENEX.UNV        # for SEARCH STENEX
I=ext/imsss/files/subsys
# PA1050: build-tenex's pa1050.sav is empty; MACRO and LOADER need one
add $I/pa1050.sav.20 SUBSYS PA1050.SAV
add $I/xmacro.sav.1 SUBSYS MACRO53.SAV       # MACRO 53A(1152)
add $I/uddt.sav.8   SUBSYS UDDT.SAV
add $I/sddt.sav.7   SUBSYS SDDT.SAV
add $I/sos.sav.5    SUBSYS SOS.SAV
add $I/srccom.sav.1 SUBSYS SRCCOM.SAV
add $I/pip.sav.1    SUBSYS PIP.SAV
add $I/delver.sav.2 SUBSYS DELVER.SAV
add $I/files.sav.2  SUBSYS FILES.SAV
add $I/lisp.sav.5   SUBSYS LISP.SAV          # INTERLISP-10 21-JAN-76, a MAKESYS: runs <LISP>BOOT.SAV
add seed/userland/lispboot.sav LISP BOOT.SAV # INTERLISP's bootstrap, other/lisp/unknown/boot.mac
T=$PWD/$TOOLS
( cd "$W" && "$T"/mini-dumper -c0f "$OUT" subsys/* lisp/* >/dev/null ) || exit 1
rm -rf "$W"
echo "$OUT: $(wc -l < "$LIST") files"
