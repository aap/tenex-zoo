#!/bin/sh
# mksrc.sh: the source set for rebuilding SRI-AI, from SRI's sources in
# ../ext/tenex/133-tenex (and BBN's MAGTAP from 134-tenex) and the edits in src/:
#   work/src/          the sources as assembled (unix line ends), for reading
#   work/media/src.tap DUMPER magtape (7-track) with the same files for <MON>:
#                      sources with CR LF, JOBDAT.REL, and REBUILD.CMD, the
#                      RUNFIL command file that assembles, links and POSTLDs
# src/sri.diff is the one record of what was changed in SRI's files and why.
cd "$(dirname "$0")" || exit 1
S=../ext/tenex/133-tenex T=$PWD/../ext/tools W=work
[ -e $S/params.ai ] || { echo "no $S: run ../setup.sh first"; exit 1; }
[ -x $T/mini-dumper ] && [ -x $T/cat36 ] || { echo "run ../setup.sh first"; exit 1; }
rm -rf $W/src $W/tape; mkdir -p $W/src $W/tape/mon $W/media || exit 1

# 1. SRI's files that assaic.cmd assembles, under TENEX's upper-case names,
#    with unix line ends; PARAMS.AIK is params.ai; MAGTAP is BBN's TM10 driver
#    (SRI's drives the tapes on the PDP-15); not DRMBRY, PDP15, TV (src/sri.diff
#    says why, and what else is left out).
unix() { tr -d '\r' < "$1" > "$2"; }
for m in prolog ldinit versio sysnam sched pagem pisrv swpmon forks ttysrv impdv \
         dsk dskpak file psdoty device direct free futili gtjfn io jsys lookup \
         dectap disc filini filtty hosts linepr netwrk nil ptp ptr string mflin \
         mr mflout datime postld stenex; do
    unix $S/$m.mac $W/src/$(echo $m | tr a-z A-Z).MAC || exit 1
done
unix $S/eddt.10x $W/src/EDDT.10X && unix $S/tendmp.10x $W/src/TENDMP.10X || exit 1
unix $S/params.ai $W/src/PARAMS.AIK || exit 1
unix $S/../134-tenex/MAGTAP.MAC $W/src/MAGTAP.MAC || exit 1
# 2. the edits, and the new files (STHDR, STEND are System C's)
( cd $W/src && patch -p1 -s --no-backup-if-mismatch ) < src/sri.diff ||
    { echo "src/sri.diff does not apply"; exit 1; }
cp src/DRMDMY.MAC src/PDPDMY.MAC ../system-c/src/STHDR.MAC ../system-c/src/STEND.MAC $W/src/ || exit 1

# 3. REBUILD.CMD for RUNFIL: RUNFIL starts an EXEC and types each line at it
#    (or at the program it runs) as soon as the previous one has been read.
#    ^^B (control-^ B) waits until input is awaited, then types control-C.
#    Two MACRO runs: MACRO 53A gives "?MCRUVS UNIVERSAL VERSION SKEW" to every
#    module that searches FILEDEF and uses TITLE when FILEDEF was the first
#    universal of its run; made after STENEX and PROLOG it is fine (cause not
#    traced).  So the four universals and TENDMP first, then a new MACRO.
crlf() { python3 -I -c 'import sys; sys.stdout.buffer.write(sys.stdin.buffer.read().rstrip(b"\0").replace(b"\n", b"\r\n"))'; }
{ echo MACRO; cat src/asmuni.cmd        # MACRO 53A: STENEX, TENDMP, PROLOG, FILEDE
  printf '\036B\n'                      # leave MACRO at its * prompt
  echo RESET                            # EXEC 1.54 keeps the ^C'd fork
  echo MACRO; cat src/asm.cmd           # the other 39 assemblies
  printf '\036B\n'
  echo RESET
  echo LOADER; cat src/lodk.cmd         # LOADER 57, ends with /G
  echo 'SSAVE 0 677 CMON.SAV'; echo     # the loaded monitor; RETURN confirms
  echo START                            # POSTLD: the boundaries, the symbol
  # table (1.33's POSTLD removes the symbols it does not want without asking),
  # BUGTABLE etc.
  echo 'SSAVE 0 677 CMON.SAV'; echo     # the monitor after POSTLD
} | crlf > $W/tape/mon/REBUILD.CMD

# 4. the tape: CR LF line ends, no trailing NULs (TENEX text files)
for f in $W/src/*; do
    crlf < "$f" > $W/tape/mon/"${f##*/}" || exit 1
done
cp ../ext/imsss/files/subsys/jobdat.rel.1 $W/tape/mon/JOBDAT.REL || exit 1
( cd $W/tape && $T/mini-dumper -c0f ../media/src.dmp mon/* >/dev/null ) || exit 1
$T/cat36 -Wtape -Xtape7 $W/media/src.dmp > $W/media/src.tap < /dev/null || exit 1
rm -f $W/media/src.dmp
echo "$W/media/src.tap: $(ls $W/tape/mon | wc -l) files for <MON>"
