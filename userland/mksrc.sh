#!/bin/sh
# mksrc.sh: the source set for rebuilding the userland on System C, from the
# original sources in ../ext/tenex and the edits in src/:
#   work/src/          the sources as assembled (unix line ends), for reading
#   work/media/src.tap DUMPER magtape (7-track) with the same files for
#                      <USERLAND>: sources with CR LF, BUILD.CMD, the RUNFIL
#                      command file that assembles, loads and saves, and
#                      FLOAD.SAV (ext/imsss: LOADER 55(64), for FAIL)
# src/userland.diff is the one record of what was changed in the originals
# and why.  src/ has the three small files of our own: USTHDR.MAC (the line
# UNIVERSAL STENEX), HDR12.FAI (FAIL 12's switches), JOBDAT.MAC (the job
# data area symbols for loading FAIL); STEND.MAC is ../system-c/src's.
cd "$(dirname "$0")" || exit 1
E=../ext/tenex T=$PWD/../ext/tools W=work
[ -e $E/154-exec/XMAIN.MAC ] || { echo "no $E: run ../setup.sh first"; exit 1; }
[ -x $T/mini-dumper ] && [ -x $T/cat36 ] || { echo "run ../setup.sh first"; exit 1; }
rm -rf $W/src $W/tape; mkdir -p $W/src $W/tape/userland $W/media || exit 1

# 1. the originals, under the names they have on TENEX (MACRO 53A and FAIL
#    take six-character names), with LF line ends and no NUL padding
lf() { python3 -I -c 'import sys; b=open(sys.argv[1],"rb").read().replace(b"\0",b"").replace(b"\r\n",b"\n"); open(sys.argv[2],"wb").write(b)' "$1" "$2"; }
for f in XDEF XMAIN X1CMD X2CMD X3CMD X4CMD X5CMD XSUBRS XPRIV; do
    lf $E/154-exec/$f.MAC $W/src/$f.MAC || exit 1
done
lf $E/134-tenex/STENEX.MAC $W/src/STENEX.MAC &&
lf $E/cusps/pat.mac.10   $W/src/PAT.MAC &&
lf $E/cusps/sysjob.mac   $W/src/SYSJOB.MAC &&
lf $E/cusps/telnet.mac   $W/src/TELNET.MAC &&
lf $E/cusps/ftp.mac      $W/src/FTP.MAC &&
lf $E/cusps/sndmsg.mac   $W/src/SNDMSG.MAC &&
lf $E/cusps/readmail.mac $W/src/READMA.MAC &&
lf $E/cusps/mailer.mac   $W/src/MAILER.MAC &&
for f in ftspar ftstop ftsufk ftscom ftsmal; do
    lf $E/cusps/$f.mac $W/src/$(echo $f | tr a-z A-Z).MAC || exit 1
done &&
lf $E/cusps/netser.fai   $W/src/NETSER.FAI &&
lf $E/cusps/stallm.fai   $W/src/STALLX.FAI &&
lf $E/cusps/fail.fai     $W/src/FAIL.FAI &&
lf $E/other/lisp/unknown/boot.mac $W/src/BOOT.MAC || exit 1
# 2. the edits, and our own small files
( cd $W/src && patch -p1 -s --no-backup-if-mismatch ) < src/userland.diff ||
    { echo "src/userland.diff does not apply"; exit 1; }
cp src/USTHDR.MAC src/HDR12.FAI src/JOBDAT.MAC ../system-c/src/STEND.MAC $W/src/ || exit 1

# 3. BUILD.CMD for RUNFIL: RUNFIL starts <SYSTEM>EXEC.SAV (EXEC 1.54) in a
#    fork and types each character at it (or at the program it runs) once the
#    previous one has been read; CR LF becomes CR.  ^^B (control-^ B) waits
#    until input is awaited, then types control-C.  $ below is ESC.
#    MACRO is <SUBSYS>MACRO.SAV (MACRO 53A), LOADER is LOADER 57, FAIL is
#    <SUBSYS>FAIL.SAV (the seed's FAIL 12), FLOAD.SAV is LOADER 55(64).
#    Between programs RESET throws away the fork of the last one (EXEC 1.54
#    keeps a ^C'd or halted fork, and a LOADER started on top of a loaded
#    program would keep it).
crlf() { python3 -I -c 'import sys; sys.stdout.buffer.write(sys.stdin.buffer.read().rstrip(b"\0").replace(b"\n", b"\r\n"))'; }
ESC=$(printf '\033')
{ # all MACRO assemblies in one MACRO: STENEX.UNV first (the others SEARCH
  # it; MACRO looks in the connected directory before SYS:), then XDEF.UNV
  echo MACRO
  echo 'STENEX_USTHDR.MAC,STENEX.MAC,STEND.MAC'
  echo 'XDEF_XDEF'
  echo 'XEC_XMAIN,X1CMD,X2CMD,X3CMD,X4CMD,X5CMD'
  echo 'XSUBRS_XSUBRS'
  echo 'XPRIV_XPRIV'
  echo 'PAT_PAT'
  echo 'SYSJOB_SYSJOB'
  echo 'TELNET_TELNET'
  echo 'FTP_FTP'
  echo 'SNDMSG_SNDMSG'
  echo 'READMA_READMA'
  echo 'MAILER_MAILER'
  # the FTP server (cusps/ftpsrv.runfil): FTSPAR is a universal the other
  # four SEARCH, so it comes first
  for f in FTSPAR FTSTOP FTSUFK FTSCOM FTSMAL; do echo "${f}_$f"; done
  echo 'JOBDAT_JOBDAT'
  echo 'BOOT_BOOT'
  printf '\036B\n'; echo RESET
  # FAIL 12: NETSER, and FAIL itself
  echo FAIL
  echo 'NETSER_STALLX.FAI,NETSER.FAI'
  echo 'FAIL12_HDR12.FAI,FAIL.FAI'
  printf '\036B\n'; echo RESET
  # EXEC 1.54 (XMAIN.MAC: "/S XPRIV (MUST BE FIRST), XEC, XSUBRS").  Its
  # first START moves the symbol table pointer into a code page and SSAVEs
  # pages 3-77 as EXEC.SAV;<100*154 + n> in the connected directory
  # (XMAIN.MAC EXEC05-EXEC07): n = 0, unless the newest <SYSTEM>EXEC.SAV
  # has a version 154xx already, then n = xx + 1, and n is kept in the EXEC
  # (PATVER; the herald says "EXEC 1.54.1").  The seed was made while
  # <SYSTEM>EXEC.SAV was EXEC 1.51; to make the same, a copy of the system's
  # EXEC 1.54 is put in front of it for the START as version 15500, and
  # deleted again afterwards (RENAME is refused: the file is in use).
  # Enabled for that; COPY wants a RETURN for "[New version]", the other
  # empty lines are spares (the EXEC drops typed-ahead input after an error).
  # The new EXEC goes on as an inferior EXEC; QUIT leaves it.
  echo LOADER; echo '/SXPRIV,XEC,XSUBRS'; echo '/U'; echo "$ESC"
  echo 'ENABLE OPERATOR'; echo
  echo 'COPY <SYSTEM>EXEC.SAV;15400 <SYSTEM>EXEC.SAV;15500'; echo; echo
  echo START
  echo QUIT; echo
  echo 'DELETE <SYSTEM>EXEC.SAV;15500'; echo; echo
  echo 'CONNECT SYSTEM'; echo 'EXPUNGE'; echo 'CONNECT USERLAND'; echo
  echo RESET
  # PA1050 (PAT.MAC: "/S/B/1H/700000H", PAT$, START moves the code to its
  # place at 700000; MAKEPF$G writes the sharable PA1050.SAV)
  echo LOADER; echo '/S/B/1H/700000H'; echo "PAT$ESC"
  echo START
  echo DDT; echo "MAKEPF${ESC}G"
  echo RESET
  # SYSJOB and SNDMSG must run once before saving (they SEVEC their entry
  # vector, "RUN ONCE BEFORE SAVING"); the others are saved as loaded.
  # SSAVE wants a RETURN for "[New file]"
  for p in SYSJOB:SYSJOB SNDMSG:SNDMSG TELNET:TELNET FTP:FTP READMA:READMAIL MAILER:MAILER; do
      echo LOADER; echo "${p%:*}$ESC"
      case $p in SYSJOB*|SNDMSG*) echo START;; esac
      echo "SSAVE 0 777 ${p#*:}.SAV"; echo
      echo RESET
  done
  # FTPSRV (ftpsrv.runfil: LINK10 /NOINITIAL FTSPAR,FTSTOP,FTSUFK,FTSCOM,
  # FTSMAL /G, SSAVE 0 677 FTPSRV): code below page 77, global storage from
  # page 100, process storage from 200; nothing in page 770, where DDT would
  # make it a debugging server on socket 1003 (ftstop.mac GO)
  echo LOADER; echo "FTSPAR,FTSTOP,FTSUFK,FTSCOM,FTSMAL$ESC"
  echo 'SSAVE 0 677 FTPSRV.SAV'; echo
  echo RESET
  # BOOT, INTERLISP's bootstrap (<LISP>BOOT.SAV; BOOT.MAC: "GOTTEN INTO
  # PAGE 777"): START moves it to page 777, asks "SAVE TO FILE:" and SSAVEs
  # that one page there
  echo LOADER; echo "BOOT$ESC"
  echo START; echo BOOT.SAV
  echo RESET
  # NETSER and FAIL: plain (unshared) save files, as they were made for the
  # seed.  FAIL is loaded as the seed's FAIL 12 was, on TENEX 1.29: with
  # LOADER 55(64) (here FLOAD.SAV of the IMSSS tape, whose version word says
  # 55(64)), JOBDAT (the .JBxxx symbols, src/JOBDAT.MAC) first.  LOADER 57
  # makes the same code, but ends the modules in the symbol table
  # differently, counts the symbol table into .JBCOR, and leaves other words
  # in the rest of the last page.
  echo LOADER; echo "NETSER$ESC"
  echo 'SAVE 20 17777 NETSER.SAV'; echo
  echo RESET
  echo 'RUN FLOAD.SAV'; echo "JOBDAT,FAIL12$ESC"
  echo 'SAVE 20 117777 FAIL12.SAV'; echo
  echo RESET
  # the new FAIL assembles itself once more: FAIL13.REL should be FAIL12.REL
  echo 'RUN FAIL12.SAV'; echo 'FAIL13_HDR12.FAI,FAIL.FAI'
  printf '\036B\n'; echo RESET
} | crlf > $W/tape/userland/BUILD.CMD

# 4. the tape: CR LF line ends, no trailing NULs (TENEX text files)
for f in $W/src/*; do
    crlf < "$f" > $W/tape/userland/"${f##*/}" || exit 1
done
# and LOADER 55(64) for FAIL (a 10/50 program; PA1050 runs it)
cp ../ext/imsss/files/subsys/fload.sav.1 $W/tape/userland/FLOAD.SAV || exit 1
( cd $W/tape && $T/mini-dumper -c0f ../media/src.dmp userland/* >/dev/null ) || exit 1
$T/cat36 -Wtape -Xtape7 $W/media/src.dmp > $W/media/src.tap < /dev/null || exit 1
rm -f $W/media/src.dmp
echo "$W/media/src.tap: $(ls $W/tape/userland | wc -l) files for <USERLAND>"
