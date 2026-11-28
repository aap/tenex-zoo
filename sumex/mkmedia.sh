#!/bin/sh
# Make media/boot.dta, the boot DECtape (swappable monitor, DLUSER with the
# user list, DUMPER, the EXEC, ERROR.MNEMONICS, BUGTABLE if the monitor has
# one), and media/userland.tap.  The
# monitor is taken from $MON (default: the seed); media/boot-mon says which
# one is on the DECtape.
if [ -n "$MON" ]; then MON=$(cd "$MON" 2>/dev/null && pwd) || { echo "no such directory: MON"; exit 1; }; fi
cd "$(dirname "$0")" || exit 1
MON=${MON:-$PWD/../seed/sumex}
T=$PWD/../ext/tools; B=../ext/build-tenex/install
[ -x $T/tendmp ] || { echo "run ../setup.sh first"; exit 1; }
mkdir -p media; W=media/dta.tmp; rm -rf $W; mkdir -p $W
cp $MON/tenex.swp $W/tenex.swp || exit 1
# Lars Brinkhoff's EXEC 1.51 (SUMEX-AIM EXEC 1.51), DLUSER, DUMPER
cp $B/system/exec.sav $B/subsys/dluser.sav $B/subsys/dumper.sav $W/ || exit 1
cp ../ext/imsss/files/system/error.mnemonics.1 $W/error.mne || exit 1
B2=; [ -e $MON/bugtable.sumex-aim ] && { cp $MON/bugtable.sumex-aim $W/bugtab.smx || exit 1; B2=bugtab.smx; }
# Users for DLUSER: #2 disk quota, #3 capabilities, #6 directory number, #7
# default file protection, #10 directory protection, #11 versions; 777752 and
# 777740 as in Lars Brinkhoff's USERS.TXT (ext/build-tenex/install/boot).
# u NAME PASSWORD QUOTA CAPABILITIES NUMBER [DIRECTORY PROTECTION, 777740].
u() { printf '!%s\r\n %s\r\n#2=%s,#3=%s,#6=%s,#7=500000777752,#10=500000%s,#11=4\r\n' "$1" "$2" "$3" "$4" "$5" "${6:-777740}"; }
{ u PMFDIR0 '' 764 700000 2
  u SUBSYS '' 10000 700000 3
  u OPERATOR OPERATOR 10000 777777777777 4
  # <ACCOUNTS>FACT: the accounting file EFACT appends to (an EFACT FAILURE
  # BUGCHK at every login and logout without the directory)
  u ACCOUNTS '' 764 700000 5
  u GUEST SECRET 2000 0 6
  # INTERLISP's <LISP>BOOT.SAV: page 0 of every INTERLISP save file gets it
  # by that name, for every user, so <LISP> is open to all (777777)
  u LISP '' 1000 700000 7 777777
  # the monitor's sources and build (rebuild.sh)
  u MON '' 20000 700000 10; } > $W/users.txt
( cd $W && $T/tendmp -T -L "TENEX" -b ../../$B/boot/dtboot.bin -c ../boot.dta \
    tenex.swp dluser.sav users.txt dumper.sav exec.sav error.mne $B2 ) >/dev/null || exit 1
rm -rf $W
echo "$MON" > media/boot-mon
echo "media/boot.dta: $MON"
# The userland tape does not depend on the monitor; its inputs are in the
# submodules and the seed, so it is remade when mktape.sh changed
# (media/userland-dir: a checksum of it).
id="$(cksum < mktape.sh)"
if [ ! -e media/userland.tap ] || [ "$(cat media/userland-dir 2>/dev/null)" != "$id" ]; then
    ./mktape.sh media/userland.tap || exit 1
    echo "$id" > media/userland-dir
fi
