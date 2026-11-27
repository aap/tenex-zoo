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
( cd ext/ka10-simh && make pdp10-ka >/dev/null 2>&1; [ -x BIN/pdp10-ka ] ) ||
    { echo "simulator not built: ext/ka10-simh"; exit 1; }
# The IMP simulator: Open SIMH's H316 with net/h316-udp.patch (UDP errors are
# not fatal, the IMP's ready line is repeated), applied to the working tree.
git submodule update --init ext/open-simh || exit 1
( cd ext/open-simh &&
  { git apply --reverse --check ../../net/h316-udp.patch 2>/dev/null || git apply ../../net/h316-udp.patch; } &&
  make h316 >/dev/null 2>&1; [ -x BIN/h316 ] ) || echo "IMP simulator not built (ext/open-simh): the systems run, but without network"
echo "ready: system-c/run.sh install"
