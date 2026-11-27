#!/bin/sh
# Fetch the submodules and build the host side: the KA10 simulator and the
# tools that write DECtapes and DUMPER tapes.
cd "$(dirname "$0")" || exit 1
git submodule update --init --depth 1 ext/tenex ext/imsss ext/build-tenex || exit 1
git submodule update --init ext/tools ext/ka10-simh || exit 1
# Fixes to the tools that are not upstream (lib/tools-patches).
( cd ext/tools &&
  for p in ../../lib/tools-patches/*.patch; do
      subj=$(sed -n 's/^Subject: \[PATCH[^]]*\] //p' "$p" | head -1)
      git log -20 --format=%s | grep -qF "$subj" ||
          git -c user.name=setup -c user.email=setup@localhost am -q "$p" || exit 1
  done ) || { echo "could not apply lib/tools-patches"; exit 1; }
( cd ext/tools && make -k ) >/dev/null 2>&1
for t in tendmp mini-dumper cat36; do
    [ -x ext/tools/$t ] || { echo "tool not built: ext/tools/$t"; exit 1; }
done
( cd ext/ka10-simh && make pdp10-ka >/dev/null 2>&1; [ -x BIN/pdp10-ka ] ) ||
    { echo "simulator not built: ext/ka10-simh"; exit 1; }
echo "ready: system-c/run.sh install"
