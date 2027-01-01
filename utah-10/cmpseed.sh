#!/bin/sh
# cmpseed.sh [monitor|all] DIR: compare the files of a build in DIR with
# ../seed/utah-10 (with LDS1=1 ../seed/utah-10-lds1; SEED=dir for another):
# the monitor's (tenex.sav, tenex.swp, bugtable.img, monsyms.tbl,
# rlrmon.sav, bugstrings.txt) or all, with the programs (exec.sav,
# dluser.sav, dumper.sav, netser.sav, telnet.sav, ftpsrv.sav, ftp.sav; with
# LDS1=1 dptest.sav).  A file that the seed does not have is taken from
# ../seed/utah-10: ../seed/utah-10-lds1 holds only the files that differ.
cd "$(dirname "$0")" || exit 1
W=$1; D=$2; [ -n "$D" ] || { D=$1; W=all; }
case "$D" in /*) ;; *) D=$OLDPWD/$D;; esac
S=${SEED:-../seed/utah-10${LDS1:+-lds1}}
F="tenex.sav tenex.swp bugtable.img monsyms.tbl rlrmon.sav bugstrings.txt"
[ "$W" = all ] && F="$F exec.sav dluser.sav dumper.sav netser.sav telnet.sav ftpsrv.sav ftp.sav"
[ "$W" = all ] && [ -n "$LDS1" ] && F="$F dptest.sav"
[ -d "$S" ] || { echo "no seed in $S"; exit 1; }
same=1
for f in $F; do
    printf '%-16s ' $f
    s=$S/$f; [ -e $s ] || s=../seed/utah-10/$f
    if cmp -s $D/$f $s; then echo identical
    else same=; [ $f = bugstrings.txt ] && { echo differs; diff $s $D/$f | head -5; } || python3 -I ../lib/cmp36.py $s $D/$f; fi
done
[ -n "$same" ] && echo "identical to $S"
[ -n "$same" ]
