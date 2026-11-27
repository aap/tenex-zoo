#!/bin/sh
# mksrc.sh: the source set for rebuilding System C, from BBN's sources in
# ../ext/tenex/134-tenex and the edits in src/:
#   work/src/          the sources as assembled (unix line ends), for reading
#   work/media/src.tap DUMPER magtape (7-track) with the same files for <MON>:
#                      sources with CR LF, JOBDAT.REL, and REBUILD.CMD, the
#                      RUNFIL command file that assembles, links and POSTLDs
# src/sysc.diff is the one record of what was changed in BBN's files and why.
cd "$(dirname "$0")" || exit 1
S=../ext/tenex/134-tenex T=$PWD/../ext/tools W=work
[ -e $S/PARAMS.MAC ] || { echo "no $S: run ../setup.sh first"; exit 1; }
[ -x $T/mini-dumper ] && [ -x $T/cat36 ] || { echo "run ../setup.sh first"; exit 1; }
rm -rf $W/src $W/tape; mkdir -p $W/src $W/tape/mon $W/media || exit 1

# 1. BBN's files that the build uses (not PARAMS.MAC, VERSIO.MAC under their
#    own names; not ERRMES, which is not assembled, nor the drum driver DRMDDC).
for f in $S/*.MAC $S/*.10X; do
    case "${f##*/}" in PARAMS.MAC|VERSIO.MAC|ERRMES.MAC|DRMDDC.MAC) continue;; esac
    cp "$f" $W/src/ || exit 1
done
cp $S/PARAMS.MAC $W/src/PARAMS.S && cp $S/VERSIO.MAC $W/src/VERSIO.C || exit 1
# 2. the edits, and the three new files
( cd $W/src && patch -p1 -s --no-backup-if-mismatch ) < src/sysc.diff ||
    { echo "src/sysc.diff does not apply"; exit 1; }
cp src/DRMDMY.MAC src/STHDR.MAC src/STEND.MAC $W/src/ || exit 1

# 3. REBUILD.CMD for RUNFIL: RUNFIL starts an EXEC and types each line at it
#    (or at the program it runs) as soon as the previous one has been read.
#    ^^B (control-^ B) waits until input is awaited, then types control-C.
crlf() { python3 -I -c 'import sys; sys.stdout.buffer.write(sys.stdin.buffer.read().rstrip(b"\0").replace(b"\n", b"\r\n"))'; }
{ echo MACRO; cat src/asm.cmd           # MACRO 53A: 52 assemblies
  printf '\036B\n'                      # leave MACRO at its * prompt
  echo RESET                            # EXEC 1.54 keeps the ^C'd fork
  echo LOADER; cat src/lodk.cmd         # LOADER 57, ends with /G
  echo 'SSAVE 0 677 CMON.SAV'; echo     # the loaded monitor; RETURN confirms
  echo START                            # POSTLD: the boundaries, the symbol
  # table and BUGTABLE etc.; its "REMOVE SYMBOLS FOR" questions are answered
  # yes, since the next line is already typed ahead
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
