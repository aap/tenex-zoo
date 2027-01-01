#!/bin/sh
# mksrc.sh: the source set of the UTAH-10 monitor (TENEX 1.28), from the
# 1971 sources in ../ext/tenex/128-tenex and the files in src/:
#   work/src/          the sources as assembled (unix line ends), for reading
#   work/tape/utah10/  the same with CR LF, the tools and MONITOR.CMD, the
#                      RUNFIL command file that assembles, loads and POSTLDs
# Used by mkseed.sh (the build on System C) and rebuild.sh (the build on
# UTAH-10 itself), which put work/tape/utah10 on a tape for <UTAH10>.
# src/utah10.diff is the one record of what was changed in the 1971 files
# and why; src/ has our new files (each says so in its first lines).
cd "$(dirname "$0")" || exit 1
S=../ext/tenex/128-tenex I=../ext/imsss/files W=work
[ -e $S/parmac.mac ] || { echo "no $S: run ../setup.sh first"; exit 1; }
rm -rf $W/src $W/tape/utah10; mkdir -p $W/src $W/tape/utah10 || exit 1

# 1. the 1971 files, under the names they get on TENEX, LF line ends and no
#    NUL padding.  The monitor group (MACRO):
lf() { python3 -I -c 'import sys; b=open(sys.argv[1],"rb").read().replace(b"\0",b"").replace(b"\r\n",b"\n"); open(sys.argv[2],"wb").write(b)' "$1" "$2"; }
for f in parmac sched pagem pidisp swpmon ttysrv impdrv rp2drv dskind dumdrv \
         postld flin flout rith datim eddt; do
    lf $S/$f.mac $W/src/$(echo $f | tr a-z A-Z).MAC || exit 1
done
# System B's parameters (24 Nov 71) become UTAH-10's, System A's file
# system parameters (FPARAM) likewise (see src/utah10.diff)
lf $S/paramb.mac $W/src/PARAMU.MAC && lf $S/fssysa.mac $W/src/FSSYSU.MAC || exit 1
# the file system group (FAIL); i{o.mac is IO
for f in fsdef devtab free gtjfn jsys dtasrv dskdev magtap netac1 ptp ptr; do
    lf $S/$f.mac $W/src/$(echo $f | tr a-z A-Z).FAI || exit 1
done
lf "$S/i{o.mac" $W/src/IO.FAI || exit 1
# LDS1=1: the E&S LDS-1 display (the build variant of ../seed/utah-10-lds1,
# src/lds1.diff; README.md, "The display"):
# DISPLA (disp.mac, Tomlinson, 23 Sep 71, FAIL text) joins the file system
# assembly, as the manual has it; last before ZLAST, not after DSKDEV as in
# the manual's list: there the early FAIL (fail1.sav) fails on one of
# DISPLA's OPDEFs ("UNREC TERMINATION CHR. -- OPDEF"; after DSKDEV with only
# IO and JSYS before it, "VALUE OF OPDEF MUST BE DEFINED" at POLRA), an
# assembler-capacity fault like FSDEF's (utah10.diff); at the end it
# assembles without a message
FSDSP=
if [ -n "$LDS1" ]; then lf $S/disp.mac $W/src/DISP.FAI || exit 1; FSDSP=DISP,; fi
# STENEX of 24 Nov 71 (Murphy): it survives only at the head of sys.collec,
# the concatenation of the monitor group's files on the 1971 tape (its first
# 8084 bytes, up to PARAMA).  128-tenex/stenex.mac is a 1976 STENEX.
python3 -I - $S/sys.collec $W/src/STEN71.MAC <<'EOF' || exit 1
import sys
b = open(sys.argv[1], 'rb').read()[:8084]
assert b.rstrip(b'\0\r\n\f').endswith(b'LIST') and open(sys.argv[1], 'rb').read()[8085:8094] == b';8 NOV 71', 'sys.collec: STENEX does not end at 8084'
open(sys.argv[2], 'wb').write(b.replace(b'\0', b'').replace(b'\r\n', b'\n'))
EOF
# TENDMP: no 1971 text survives; Murphy's of Oct 1972 from the IMSSS tape
lf $I/mon/tendmp.10x.1 $W/src/TENDMP.MAC || exit 1

# 2. the edits, and our new files
( cd $W/src && patch -p1 -s --no-backup-if-mismatch ) < src/utah10.diff ||
    { echo "src/utah10.diff does not apply"; exit 1; }
if [ -n "$LDS1" ]; then
    ( cd $W/src && patch -p1 -s --no-backup-if-mismatch ) < src/lds1.diff ||
        { echo "src/lds1.diff does not apply"; exit 1; }
fi
# the host names of src/hosts.txt (or $HOSTS) added to the 1971 host table
# in NETAC1 (HOSTAB: SIXBIT names, right adjusted; HOSTN: the numbers),
# before the eight words of patch space each table has
python3 -I - "${HOSTS:-src/hosts.txt}" $W/src/NETAC1.FAI <<'EOF2' || exit 1
import sys, re
hosts = []
for ln in open(sys.argv[1]):
    ln = ln.split(';')[0].split()
    if not ln: continue
    name, num = ln[0].upper(), ln[1]
    if not re.fullmatch(r'[A-Z0-9]{1,6}', name) or not re.fullmatch(r'[0-7]{1,3}', num) or int(num, 8) > 0o377:
        sys.exit('hosts: bad line %r' % ' '.join(ln))
    hosts.append((name, num))
t = open(sys.argv[2], encoding='latin-1').read()
a = 'NHOSTS__.-HOSTAB\n'
b = 'IFN .-HOSTN-NHOSTS,'
assert t.count(a) == 1 and t.count(b) == 1, 'NETAC1: host tables not found'
t = t.replace(a, ''.join('\tSIXBIT /%6s/\t; (HOSTS.TXT)\n' % n for n, _ in hosts) + a)
t = t.replace(b, ''.join('\t%s\t\t; %s (HOSTS.TXT)\n' % (v, n) for n, v in hosts) + b)
open(sys.argv[2], 'w', encoding='latin-1').write(t)
EOF2
cp src/LDI0.MAC src/LDI1.MAC src/STEN0.MAC src/ZLAST.FAI $W/src/ || exit 1

# 3. MONITOR.CMD for RUNFIL (RUNFIL types each line at the EXEC or at the
#    program it runs once the previous one has been read; ^^B, control-^ B,
#    waits until input is awaited and types control-C; $ is ESC).  The
#    tools come with the sources (identical builds on both hosts): MAC53.SAV
#    (MACRO 53A, IMSSS), FAIL1.SAV (the early FAIL of the IMSSS tape: FAIL
#    12 does not take the 1971 dialect), FLOAD.SAV (LOADER 55(64), IMSSS).
#    MACRO and LOADER are 10/50 programs: PA1050 runs them.
crlf() { python3 -I -c 'import sys; sys.stdout.buffer.write(sys.stdin.buffer.read().rstrip(b"\0").replace(b"\n", b"\r\n"))'; }
ESC=$(printf '\033')
P=PARAMU
{ echo 'RUN MAC53.SAV'
  # the monitor group as the Feb 1972 manual lists it (LDINIT, MON =
  # SCHED+PAGEM+PISRV, SWPMON = SWPMON+TTYSRV+IMPDV+DSK+DSKPAK+DRMDMY; 1.28
  # calls them PIDISP, IMPDRV, DSKIND, RP2DRV, DUMDRV), POSTLD, the utilities
  echo "LDINIT_$P,LDI0,PARMAC,LDI1"
  echo "MON_$P,PARMAC,SCHED,PAGEM,PIDISP"
  echo "SWPMON_$P,PARMAC,SWPMON,TTYSRV,IMPDRV,RP2DRV,DSKIND,DUMDRV"
  echo "POSTLD_STEN0,STEN71,$P,POSTLD"
  for m in FLIN FLOUT RITH DATIM; do echo "${m}_STEN71,$m"; done
  echo 'EDDT_EDDT'
  echo 'TENDMP_TENDMP'
  printf '\036B\n'; echo RESET
  # the file system: one FAIL assembly, FPARAM first and ZLAST last
  # (manual); no listing (fail1.sav runs out of pushdown list writing one)
  echo 'RUN FAIL1.SAV'
  echo "FILE_FSSYSU.MAC,FSDEF,DEVTAB,FREE,GTJFN,IO,JSYS,DTASRV,DSKDEV,MAGTAP,NETAC1,PTP,PTR,${FSDSP}ZLAST"
  printf '\036B\n'; echo RESET
  # the load (README, "The load"): TENDMP at 200 without symbols; the
  # resident code from 30460 (PARAMU's RESMON) after LDINIT; MON, SWPMON
  # and the file system with their local symbols; EDDT and POSTLD without;
  # the utilities at the end of SWPMON's swappable code (SWPPC), so that
  # they are swappable and the last thing loaded (POSTLD takes the end of
  # the swappable monitor from .JBFF); undefined globals, map, no library
  # search, end
  echo 'RUN FLOAD.SAV'
  for c in /-S /-B /200O TENDMP /30460O LDINIT /S MON SWPMON FILE /W EDDT POSTLD \
           '/&SWPPC&O' FLIN RITH FLOUT DATIM /W /U /M /P /G; do echo "$c"; done
  echo 'SSAVE 0 777 UMON.SAV'; echo
  # the manual's check for storage overlap, in DDT: a negative difference
  # means overlap (mkseed.sh and rebuild.sh read the values from the log)
  echo DDT
  echo "MON$ESC:"
  for e in RESVLC NRESLC NRPLOC TSBLOC JSBLOC SWPPC P2-RESVLC SPT-RESVLC \
           SWPMP0*1000-NRESLC PJMA-NRPLOC UACB-TSBLOC; do echo "$e="; done
  printf '\036B\n'; echo RESET
  # POSTLD (its start address is the entry vector): symbol table, BUGTABLE,
  # BUGSTRINGS, MONSYMS, RLRMON; then the monitor is saved again
  echo 'GET UMON.SAV'
  echo START
  echo 'SSAVE 0 777 UMON.SAV'; echo
  # and as two plain save files, the resident and the swappable monitor:
  # 1.28's SSAVE gives a file the length of its page map only, and DUMPER
  # (and mini-dumper on the host) take a file to be that long
  echo 'SAVE 20 177777 URES.SAV'; echo
  echo 'SAVE 240000 377777 USWP.SAV'; echo
} | crlf > $W/tape/utah10/MONITOR.CMD

# 4. the tape directory: CR LF line ends, no trailing NULs (TENEX text files)
for f in $W/src/*; do
    crlf < "$f" > $W/tape/utah10/"${f##*/}" || exit 1
done
cp $I/subsys/macro.sav.2 $W/tape/utah10/MAC53.SAV &&
cp $I/subsys/fail.sav.1 $W/tape/utah10/FAIL1.SAV &&
cp $I/subsys/fload.sav.1 $W/tape/utah10/FLOAD.SAV || exit 1
echo "$W/tape/utah10: $(ls $W/tape/utah10 | wc -l) files"
