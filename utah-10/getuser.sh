#!/bin/sh
# getuser.sh DIR LOG OUT: the programs of a seed build (mkseed.sh) from DIR
# (the build directory as mini-dumper -x wrote it) into OUT, and the
# programs' part of the log checked.
D=$1 LOG=$2 OUT=$3
[ -n "$OUT" ] || { sed -n 2,4p "$0"; exit 1; }
newest() { ls "$D/$1".* 2>/dev/null | sort -t. -k3n | tail -1; }
pad5() { python3 -I -c 'import sys; b=open(sys.argv[1],"rb").read(); open(sys.argv[2],"wb").write(b+b"\0"*(-len(b)%5))' "$1" "$2"; }
mkdir -p "$OUT" || exit 1
ok=1
# LDS1=1 (README.md, "The display"): DPTEST.SAV too, one assembly more
P="exec.sav dluser.sav dumper.sav netser.sav telnet.sav ftpsrv.sav ftp.sav" NM=13
[ -z "$LDS1" ] || { P="$P dptest.sav"; NM=14; }
for f in $P; do
    s=$(newest $f); [ -n "$s" ] || { echo "not in the build: $f"; ok=; continue; }
    pad5 "$s" $OUT/$f
done
[ "$(newest exec.sav)" = "$D/exec.sav.15400" ] || echo "EXEC saved itself as $(basename "$(newest exec.sav)"), not EXEC.SAV;15400"
M=$(tr -d '\r\0\177' < "$LOG" | sed -n '/^@RUN MAC53\.SAV/,$p' | sed -n '/STENEX_USTHDR/,/^FINISHED\./p')
n=$(echo "$M" | grep -ac '^NO ERRORS DETECTED')
e=$(echo "$M" | grep -a 'ERRORS* DETECTED' | grep -avc '^NO ERRORS')
echo "programs: MACRO $n assemblies without errors, $e with errors ($NM expected)"
[ "$n" = $NM ] && [ "$e" = 0 ] || ok=
# FAIL reports an error with ##### and the place, or names the symbol with
# UNDEF or MULT(IPLY DEFINED)
f=$(echo "$M" | sed -n '/^\*DUMPER_/,/^\*^C/p;/^\*NETSER_/,/^\*^C/p' | grep -a '#####\|UNDEF\|MULT')
if [ -n "$f" ]; then echo "programs: FAIL said:"; echo "$f"; ok=; else echo "programs: FAIL without messages"; fi
if echo "$M" | grep -aq 'UNDEFINED'; then echo "LOADER: undefined globals:"; echo "$M" | grep -a -A3 'UNDEFINED'; ok=; fi
u=$(echo "$M" | sed -n '/^\*\/U$/,/^\*/p' | grep -av '^\*' | grep -av '^$')
[ -z "$u" ] || { echo "LOADER /U (EXEC):"; echo "$u"; ok=; }
[ -n "$ok" ] || { echo "the programs' build has problems: $LOG"; exit 1; }
echo "programs: $OUT"
