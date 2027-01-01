#!/bin/sh
# mkuser.sh: the sources of the programs in UTAH-10's seed, for 1.28 (after
# mksrc.sh, into the same work/tape/utah10), and USER.CMD, the RUNFIL
# command file that builds them on System C (mkseed.sh):
#   EXEC.SAV    EXEC 1.54 as ../userland builds it + src/exec128.diff (T128)
#   DLUSER.SAV  ext/build-tenex dluser.mac (1975) + src/user128.diff (T128)
#   DUMPER.SAV  the 1971 tape's own DUMPER (128-tenex/dumper.mac, 3 Dec 71)
#   NETSER.SAV  ext/tenex/cusps/netser.fai (1975) + src/user128.diff (T128)
#   TELNET.SAV  ext/tenex/cusps/telnet.mac, User Telnet of 1972-74 (old
#               Telnet; it reads the monitor's host table) + src/user128.diff
#   FTPSRV.SAV  the FTP server 1.43 (cusps/fts*.mac, as System C's) and
#   FTP.SAV     the user FTP 1.22 (cusps/ftp.mac) + src/ftp128.diff (T128)
# With LDS1=1 also (README.md, "The display"):
#   DPTEST.SAV  demo/DPTEST.MAC (ours), a program for the LDS-1's JSYSes
# Tools: MAC53.SAV (MACRO 53A), FAIL1.SAV (early FAIL, for the 1971 DUMPER),
# System C's FAIL (FAIL 12, for NETSER) and LOADER (LOADER 57).
cd "$(dirname "$0")" || exit 1
W=work U=work/user
[ -e $W/tape/utah10/STEN71.MAC ] || { echo "run mksrc.sh first"; exit 1; }
../userland/mksrc.sh > /dev/null || exit 1
rm -rf $U; mkdir -p $U || exit 1
for f in XDEF XMAIN X1CMD X2CMD X3CMD X4CMD X5CMD XSUBRS XPRIV STENEX USTHDR STEND; do
    cp ../userland/work/src/$f.MAC $U/ || exit 1
done
cp ../userland/work/src/STALLX.FAI ../userland/work/src/NETSER.FAI $U/ || exit 1
for f in FTSPAR FTSTOP FTSUFK FTSCOM FTSMAL FTP; do
    cp ../userland/work/src/$f.MAC $U/ || exit 1
done
lf() { python3 -I -c 'import sys; b=open(sys.argv[1],"rb").read().replace(b"\0",b"").replace(b"\r\n",b"\n"); open(sys.argv[2],"wb").write(b)' "$1" "$2"; }
lf ../ext/build-tenex/install/sources/dluser.mac $U/DLUSER.MAC &&
lf ../ext/tenex/128-tenex/dumper.mac $U/DUMPER.FAI &&
lf ../ext/tenex/cusps/telnet.mac $U/TELNET.MAC || exit 1
( cd $U && patch -p1 -s --no-backup-if-mismatch ) < src/exec128.diff ||
    { echo "src/exec128.diff does not apply"; exit 1; }
( cd $U && patch -p1 -s --no-backup-if-mismatch ) < src/user128.diff ||
    { echo "src/user128.diff does not apply"; exit 1; }
( cd $U && patch -p1 -s --no-backup-if-mismatch ) < src/ftp128.diff ||
    { echo "src/ftp128.diff does not apply"; exit 1; }
cp src/T128.MAC src/T128.FAI $U/ || exit 1
[ -z "$LDS1" ] || cp demo/DPTEST.MAC $U/ || exit 1

crlf() { python3 -I -c 'import sys; sys.stdout.buffer.write(sys.stdin.buffer.read().rstrip(b"\0").replace(b"\n", b"\r\n"))'; }
ESC=$(printf '\033')
{ echo 'RUN MAC53.SAV'
  # the universal STENEX (1.34's, as the userland makes it), XDEF with T128
  echo 'STENEX_USTHDR.MAC,STENEX.MAC,STEND.MAC'
  echo 'XDEF_T128,XDEF'
  echo 'XEC_XMAIN,X1CMD,X2CMD,X3CMD,X4CMD,X5CMD'
  echo 'XSUBRS_XSUBRS'
  echo 'XPRIV_XPRIV'
  echo 'DLUSER_T128,DLUSER'
  echo 'TELNET_T128,TELNET'
  # the FTP server: the universal FTSPAR first (unchanged), then the four
  # modules with T128; and the user FTP
  echo 'FTSPAR_FTSPAR'
  for f in FTSTOP FTSUFK FTSCOM FTSMAL; do echo "${f}_T128,$f"; done
  echo 'FTP_T128,FTP'
  [ -z "$LDS1" ] || echo 'DPTEST_DPTEST'
  printf '\036B\n'; echo RESET
  # the 1971 DUMPER: the early FAIL, with the 1971 STENEX
  echo 'RUN FAIL1.SAV'
  echo 'DUMPER_STEN71.MAC,DUMPER'
  printf '\036B\n'; echo RESET
  # NETSER: FAIL 12, as the userland does
  echo 'FAIL'
  echo 'NETSER_T128.FAI,STALLX.FAI,NETSER.FAI'
  printf '\036B\n'; echo RESET
  # EXEC: loaded as the userland's (XMAIN.MAC: "/S XPRIV (MUST BE FIRST),
  # XEC, XSUBRS"); its first START SSAVEs it as EXEC.SAV;15400 in the
  # connected directory (with T128 no patch version from <SYSTEM>), then
  # goes on as an inferior EXEC, which QUIT leaves
  echo LOADER; echo '/SXPRIV,XEC,XSUBRS'; echo '/U'; echo "$ESC"
  echo START
  echo QUIT; echo
  echo RESET
  # the others: plain save files (SAVE), as 1.28 makes them
  echo LOADER; echo "DLUSER$ESC"; echo 'SAVE 20 17777 DLUSER.SAV'; echo; echo RESET
  echo LOADER; echo "DUMPER$ESC"; echo 'SAVE 20 37777 DUMPER.SAV'; echo; echo RESET
  echo LOADER; echo "NETSER$ESC"; echo 'SAVE 20 17777 NETSER.SAV'; echo; echo RESET
  # the FTP server: code below page 77, its storage from page 100 made when
  # it runs (ftspar.mac); nothing in page 770 (DDT there makes it a
  # debugging server on socket 1003); the user FTP likewise below page 100
  echo LOADER; echo "FTSPAR,FTSTOP,FTSUFK,FTSCOM,FTSMAL$ESC"; echo 'SAVE 20 77777 FTPSRV.SAV'; echo; echo RESET
  echo LOADER; echo "FTP$ESC"; echo 'SAVE 20 77777 FTP.SAV'; echo; echo RESET
  # TELNET as the userland saves it (sharable; 1.28 GETs it from the disk)
  echo LOADER; echo "TELNET$ESC"; echo 'SSAVE 0 777 TELNET.SAV'; echo; echo RESET
  # DPTEST: pages 0-3, all four there (its display list maps them)
  [ -z "$LDS1" ] || { echo LOADER; echo "DPTEST$ESC"; echo 'SAVE 0 3777 DPTEST.SAV'; echo; echo RESET; }
} | crlf > $W/tape/utah10/USER.CMD
for f in $U/*; do
    crlf < "$f" > $W/tape/utah10/"${f##*/}" || exit 1
done
echo "$W/tape/utah10: $(ls $W/tape/utah10 | wc -l) files (with the programs)"
