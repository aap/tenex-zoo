#!/bin/sh
# Make media/boot.dta, the boot DECtape (swappable monitor, DLUSER with the
# user list, DUMPER, an EXEC for the mini-exec, ERROR.MNEMONICS, BUGTABLE),
# and media/userland.tap.  The monitor is taken from $MON (default: the seed);
# media/boot-mon says which one is on the DECtape.
if [ -n "$MON" ]; then MON=$(cd "$MON" 2>/dev/null && pwd) || { echo "no such directory: MON"; exit 1; }; fi
cd "$(dirname "$0")" || exit 1
MON=${MON:-$PWD/../seed/system-c}
T=$PWD/../ext/tools; B=../ext/build-tenex/install
[ -x $T/tendmp ] || { echo "run ../setup.sh first"; exit 1; }
mkdir -p media; W=media/dta.tmp; rm -rf $W; mkdir -p $W
cp $MON/tenex.swp $W/tenex.swp || exit 1
# EXEC 1.51 for the mini-exec: EXEC 1.54 does not start from it on a fresh
# disk; 1.54 comes from the userland tape.
cp $B/system/exec.sav $B/subsys/dluser.sav $B/subsys/dumper.sav $W/ || exit 1
cp ../ext/imsss/files/system/error.mnemonics.1 $W/error.mne || exit 1
cp $MON/bugtable.bbn-system-c $W/bugtab.c || exit 1
# Users for DLUSER: u NAME PASSWORD QUOTA CAPABILITIES NUMBER [DIRECTORY
# PROTECTION, default 777760]; see ../sri-ai/mkmedia.sh for the fields.
u() { printf '!%s\r\n %s\r\n#2=%s,#3=%s,#6=%s,#7=500000777752,#10=500000%s,#11=4\r\n' "$1" "$2" "$3" "$4" "$5" "${6:-777760}"; }
{ u SYSTEM SYSTEM 10000 700000 1
  u PMFDIR0 '' 764 700000 2
  u SUBSYS '' 10000 700000 3
  u OPERATOR OPERATOR 10000 777777777777 4
  u ACCOUNTS '' 764 700000 5
  u GUEST SECRET 2000 0 6
  # INTERLISP's <LISP>BOOT.SAV: page 0 of every INTERLISP save file gets it
  # by that name, for every user, so <LISP> is open to all (777777)
  u LISP '' 1000 700000 7 777777
  # the stuffed userland (STUFFED=1, ../userland/stuffed): TENEX BASIC's
  # run-time package <SYSSUP>BRTP.SAV, which every compiled BASIC program
  # maps; EMACS's files, which every EMACS reads; <DOC>, what each program
  # is.  All open to all, as <LISP>.
  if [ -n "$STUFFED" ]; then
      u SYSSUP '' 1000 700000 10 777777
      u EMACS '' 10000 700000 11 777777
      u DOC '' 1000 700000 12 777777
  fi; } > $W/users.txt
( cd $W && $T/tendmp -T -L "TENEX" -b ../../$B/boot/dtboot.bin -c ../boot.dta \
    tenex.swp dluser.sav users.txt dumper.sav exec.sav error.mne bugtab.c ) >/dev/null || exit 1
rm -rf $W
echo "$MON" > media/boot-mon
echo "media/boot.dta: $MON"
# The userland tape does not depend on the monitor; it is made from $USERLAND
# (default ../seed/userland), and remade when that directory or a file in it
# changed, or the text files ../userland/mktape.sh adds from ../userland (the
# host table, SYSJOB.RUN) or mktape.sh itself (media/userland-dir: the
# directory and a checksum of its files and those).
U=$(cd ../seed/userland && pwd)
[ -n "$USERLAND" ] && { U=$(cd "$USERLAND" 2>/dev/null && pwd) || { echo "no such directory: USERLAND"; exit 1; }; }
id="$U $(cat "$U"/* ../userland/hosts.txt ../userland/sysjob.run ../userland/mktape.sh | cksum)"
if [ ! -e media/userland.tap ] || [ "$(cat media/userland-dir 2>/dev/null)" != "$id" ]; then
    USERLAND=$U ../userland/mktape.sh media/userland.tap || exit 1
    echo "$id" > media/userland-dir
fi
# The stuffed userland's tape (STUFFED=1): every installed line of
# ../userland/stuffed/MANIFEST from ../seed/userland-stuffed, and <DOC>;
# ../userland/stuffed/install.do loads it after the userland.  Made again
# each time (a few seconds).
if [ -n "$STUFFED" ]; then
    ../userland/stuffed/tools/stuffed mktape media/stuffed.tap || exit 1
fi
