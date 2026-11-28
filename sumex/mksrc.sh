#!/bin/sh
# mksrc.sh: the source set for rebuilding SUMEX, from SUMEX's sources in
# ../ext/build-tenex/mon and the edits in src/:
#   work/src/          the sources as assembled (unix line ends), for reading
#   work/media/src.tap DUMPER magtape (9-track) with the same files for <MON>:
#                      sources with CR LF, JOBDAT.REL, and REBUILD.CMD, the
#                      RUNFIL command file that assembles, links and POSTLDs
# src/sumex.diff is the one record of what was changed in SUMEX's files and why.
cd "$(dirname "$0")" || exit 1
S=../ext/build-tenex/mon T=$PWD/../ext/tools W=work
[ -e "$S/assa.smx;3" ] || { echo "no $S: run ../setup.sh first"; exit 1; }
[ -x $T/mini-dumper ] || { echo "run ../setup.sh first"; exit 1; }
rm -rf $W/src $W/tape; mkdir -p $W/src $W/tape/mon $W/media || exit 1

# 1. every file of SUMEX's <MON> as build-tenex has it, under its TENEX name
#    in upper case without the version, with unix line ends
for f in $S/*; do
    n=$(basename "$f" | sed 's/;[0-9]*$//' | tr a-z A-Z)
    tr -d '\r' < "$f" > $W/src/$n || exit 1
done
# 2. the edits, and our own files
( cd $W/src && patch -p1 -s --no-backup-if-mismatch ) < src/sumex.diff ||
    { echo "src/sumex.diff does not apply"; exit 1; }
cp src/SXHDR.MAC src/SXEND.MAC $W/src/ || exit 1
cp src/lodx.cmd $W/src/LODX.CMD || exit 1

# 3. REBUILD.CMD for RUNFIL: RUNFIL starts an EXEC and types each line at it
#    (or at the program it runs) as soon as the previous one has been read.
#    ^^B (control-^ B) waits until input is awaited, then types control-C.
crlf() { python3 -I -c 'import sys; sys.stdout.buffer.write(sys.stdin.buffer.read().rstrip(b"\0").replace(b"\n", b"\r\n"))'; }
{ echo MACRO                            # MACRO 50: the universal STENEX, as
  echo 'STENEX.REL_SXHDR.MAC,STENEX.MAC,SXEND.MAC'      # STENEX.RUN makes it
  printf '\036B\n'                      # leave MACRO at its * prompt
  echo RESET
  echo CCL                              # SUMEX's assembly list, as MONBUILD.CTL:
  echo 'COM @ASSA.SMX'                  # 45 MACROs; CCL then exits by itself
  echo LOADER; cat src/lodx.cmd         # ends with (MG): map, then exit
  echo 'SSAVE 0 677 AMON.SMX'; echo     # the loaded monitor; RETURN confirms
  echo START                            # POSTLD: symbol table compacting,
  #   BUGTABLE, BUGSTRINGS, MONSYMS, RLRMON
  echo 'SSAVE 0 677 AMON.SMX'; echo     # the monitor after POSTLD
} | crlf > $W/tape/mon/REBUILD.CMD

# 4. the tape: CR LF line ends, no trailing NULs (TENEX text files)
for f in $W/src/*; do
    crlf < "$f" > $W/tape/mon/"${f##*/}" || exit 1
done
cp ../ext/build-tenex/install/subsys/jobdat.rel $W/tape/mon/JOBDAT.REL || exit 1
( cd $W/tape && $T/mini-dumper -c0f ../media/src.tap mon/* >/dev/null ) || exit 1
echo "$W/media/src.tap: $(ls $W/tape/mon | wc -l) files for <MON>"
