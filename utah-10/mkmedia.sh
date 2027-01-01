#!/bin/sh
# Make media/boot.dta, the boot DECtape: TENEX.SWP first (TENDMP reads it),
# then what the install takes from it: the EXEC (as a plain save file: 1.28's
# GET takes a sharable save only from the disk), DLUSER with the user list,
# DUMPER, the BUGTABLE and MONSYMS of the monitor, ERROR.MNEMONICS.  And
# media/userland.tap, a DUMPER tape with the rest of what is installed
# (README, "What is on the system").  The monitor and programs are taken from $MON (default: the
# seed); media/boot-mon says which.  A program that $MON does not have comes
# from ../seed/utah-10 (../seed/utah-10-lds1 has only what differs).
if [ -n "$MON" ]; then MON=$(cd "$MON" 2>/dev/null && pwd) || { echo "no such directory: MON"; exit 1; }; fi
cd "$(dirname "$0")" || exit 1
MON=${MON:-$PWD/../seed/utah-10}
p() { if [ -e "$MON/$1" ]; then echo "$MON/$1"; else echo "$PWD/../seed/utah-10/$1"; fi; }
T=$PWD/../ext/tools I=../ext/imsss/files/subsys
[ -x $T/tendmp ] || { echo "run ../setup.sh first"; exit 1; }
mkdir -p media; W=media/dta.tmp; rm -rf $W; mkdir -p $W
cp $MON/tenex.swp $W/tenex.swp || exit 1
python3 -I ../lib/ssave2sav.py $(p exec.sav) $W/exec.sav > /dev/null || exit 1
cp $(p dluser.sav) $(p dumper.sav) $W/ || exit 1
cp $MON/bugtable.img $W/bugtab.img && cp $MON/monsyms.tbl $W/monsym.tbl || exit 1
# the error messages ERSTR reads (jsys.mac: <SYSTEM>ERROR.MNEMONICS, an index
# of 1000 words, then the texts): the IMSSS tape's, as System C has it
cp ../ext/imsss/files/system/error.mnemonics.1 $W/error.mne || exit 1
# Users for DLUSER: u NAME PASSWORD QUOTA CAPABILITIES NUMBER [DIRECTORY
# PROTECTION, default 777760], in the format of the other systems
# (../system-c/mkmedia.sh); 1.28's CRDIR (jsys.mac) takes the same block:
# 2 disk storage, 3 capabilities, 6 number, 7 default file protection,
# 10 directory protection, 11 the backup word.
u() { printf '!%s\r\n %s\r\n#2=%s,#3=%s,#6=%s,#7=500000777752,#10=500000%s,#11=4\r\n' "$1" "$2" "$3" "$4" "$5" "${6:-777760}"; }
{ u SYSTEM SYSTEM 10000 700000 1
  u SUBSYS '' 10000 700000 3
  u OPERATOR OPERATOR 10000 777777777777 4
  u GUEST SECRET 2000 0 6
  # where the monitor is rebuilt (rebuild.sh)
  u MON MON 20000 700000 7; } > $W/users.txt
( cd $W && $T/tendmp -T -L "TENEX" -c ../boot.dta \
    tenex.swp exec.sav dluser.sav users.txt dumper.sav bugtab.img monsym.tbl error.mne ) >/dev/null || exit 1
rm -rf $W
echo "$MON" > media/boot-mon
echo "media/boot.dta: $MON"
# The DUMPER tape (the 1971 DUMPER reads the tapes of ../ext/tools'
# mini-dumper): made again when the monitor directory or this script changed
id="$MON $(cat "$MON"/*.sav $(p netser.sav) $(p ftpsrv.sav) $(p ftp.sav) $(p telnet.sav) demo/DPTEST.MAC mkmedia.sh | cksum)"
if [ ! -e media/userland.tap ] || [ "$(cat media/userland-dir 2>/dev/null)" != "$id" ]; then
    W=media/tape.tmp; rm -rf $W; mkdir -p $W/subsys $W/system
    : > media/userland.list
    add() { cp "$1" $W/$2 || exit 1; echo "$1 <$(dirname $2 | tr a-z A-Z)>$(basename $2 | tr a-z A-Z)" >> media/userland.list; }
    # the network server, which job 1 starts at boot (swpmon.mac RUNNET),
    # and the FTP server, which NETSER starts (README, "The network", "FTP")
    add $(p netser.sav) system/NETSER.SAV
    add $(p ftpsrv.sav) system/FTPSRV.SAV
    add $(p ftp.sav) subsys/FTP.SAV                # the user FTP
    add $(p telnet.sav) subsys/TELNET.SAV          # User Telnet (old protocol)
    # with the LDS-1 (README, "The display"): the demonstration, and its source
    if [ -e "$MON/dptest.sav" ]; then
        add $MON/dptest.sav subsys/DPTEST.SAV
        python3 -I -c 'import sys; sys.stdout.buffer.write(open(sys.argv[1],"rb").read().replace(b"\r\n",b"\n").replace(b"\n",b"\r\n"))' \
            demo/DPTEST.MAC > media/DPTEST.MAC && add media/DPTEST.MAC subsys/DPTEST.MAC && rm -f media/DPTEST.MAC
    fi
    # the tools that rebuild the monitor (rebuild.sh), from the IMSSS tape:
    # MACRO 53A and LOADER 55(64) are 10/50 programs, PA1050 runs them
    add $I/macro.sav.2   subsys/MACRO.SAV
    add $I/pa1050.sav.20 subsys/PA1050.SAV
    add $I/fload.sav.1   subsys/LOADER.SAV
    add $I/fail.sav.1    subsys/FAIL.SAV
    # DDT (the EXEC's DDT command maps <SUBSYS>UDDT.SAV) and RUNFIL (types
    # a command file at an EXEC, for the rebuild), IMSSS's and build-tenex's
    add $I/uddt.sav.8    subsys/UDDT.SAV
    add ../ext/build-tenex/install/subsys/runfil.sav subsys/RUNFIL.SAV
    ( cd $W && $T/mini-dumper -c0f ../userland.dmp system/* subsys/* >/dev/null ) || exit 1
    $T/cat36 -Wtape -Xtape7 media/userland.dmp > media/userland.tap < /dev/null || exit 1
    rm -rf media/userland.dmp $W
    echo "$id" > media/userland-dir
    echo "media/userland.tap: $(wc -l < media/userland.list) files"
fi
