#!/bin/sh
# Fetch the submodules and build the host side: the KA10 simulator and the
# tools that write DECtapes and DUMPER tapes.
cd "$(dirname "$0")" || exit 1
git submodule update --init --depth 1 ext/tenex ext/imsss ext/build-tenex || exit 1
git submodule update --init ext/tools ext/ka10-simh || exit 1
# Fixes to the tools that are not upstream (lib/tools-patches), applied to the
# working tree only: the submodule stays at its pinned commit.
( cd ext/tools &&
  for p in ../../lib/tools-patches/*.patch; do
      git apply --reverse --check "$p" 2>/dev/null || git apply "$p" || exit 1
  done ) || { echo "could not apply lib/tools-patches"; exit 1; }
( cd ext/tools && make -k ) >/dev/null 2>&1
for t in tendmp mini-dumper cat36; do
    [ -x ext/tools/$t ] || { echo "tool not built: ext/tools/$t"; exit 1; }
done
# Fixes to the simulator that are not upstream (lib/simh-patches, the same as
# arpanet-zoo's patches of that number), applied to the working tree only;
# the simulators are made again when a patch was applied.  0008: JSA, ORCBM
# and DFN restart right after a page fault on their store -- with the BBN
# pager, TENEX BASIC's compiled programs and EMACS (stuffed userland) need it.
# 0014, 0015: the E&S LDS-1 display (device 130) and BBN's 1 ms clock (device
# 20, OAP) for UTAH-10 with LDS1=1 (utah-10/README.md, "The display"); both
# are disabled unless a do-file enables them.  The patches are a series
# (0015 changes lines next to 0014's): the ones after the last that is found
# applied are applied, in order.
( cd ext/ka10-simh &&
  todo=
  for p in ../../lib/simh-patches/*.patch; do
      if git apply --reverse --check "$p" 2>/dev/null; then todo=; else todo="$todo $p"; fi
  done
  for p in $todo; do git apply --whitespace=nowarn "$p" || exit 1; done
  [ -z "$todo" ] || rm -f BIN/pdp10-ka BIN/pdp10-ki ) || { echo "could not apply lib/simh-patches"; exit 1; }
( cd ext/ka10-simh && make pdp10-ka >/dev/null 2>&1; [ -x BIN/pdp10-ka ] ) ||
    { echo "simulator not built: ext/ka10-simh"; exit 1; }
# The KI10 simulator, for SUMEX (sumex/); the KA10 systems do not need it.
( cd ext/ka10-simh && make pdp10-ki >/dev/null 2>&1; [ -x BIN/pdp10-ki ] ) ||
    echo "KI10 simulator not built (ext/ka10-simh): the KA10 systems run, but not SUMEX"
# The IMP simulator: Open SIMH's H316 with net/h316-udp.patch (UDP errors are
# not fatal, the IMP's ready line is repeated) and net/h316-eom.patch (the
# host interface flags the end of a message with its last word), applied to
# the working tree; rebuilt when a patch was applied.
git submodule update --init ext/open-simh || exit 1
( cd ext/open-simh &&
  for p in ../../net/h316-udp.patch ../../net/h316-eom.patch; do
      git apply --reverse --check "$p" 2>/dev/null || { git apply "$p" && rm -f BIN/h316; } || exit 1
  done &&
  { [ -x BIN/h316 ] || make h316 >/dev/null 2>&1; } && [ -x BIN/h316 ] ) ||
    echo "IMP simulator not built (ext/open-simh): the systems run, but without network"
echo "ready: system-c/run.sh install"
