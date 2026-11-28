# SUMEX: SUMEX-AIM TENEX 1.31.82 on the emulated KI10

The TENEX of SUMEX-AIM (Stanford, ARPANET host 56), version 1.31.82 of
1977, built from SUMEX's own sources as Lars Brinkhoff recovered them
(`../ext/build-tenex/mon`, assembled by SUMEX's `ASSA.SMX` and linked by
`LODX.SMX`) with one change: SUMEX's own fix of 1978 to DDMP.  Unlike
System C and SRI-AI this is a KI10 monitor: it runs the KI10's own paging
hardware as a BBN pager (`KISRV.MAC`).  The simulator is `pdp10-ki` from
`../ext/ka10-simh` (`../setup.sh` builds it), with the devices of Lars's
build-tenex: 512K, an RP10 with seven RP03 packs (`dpa0-6`), two RES-10
drums on the DDC (swapping), the DK10 clock, a DC10 scanner, a TM10 magtape
(9-track), DECtapes, a line printer, the TYMNET base and the IMP interface
(both enabled, nothing connected).  The monitor is assembled for two
processors (DUAL) and runs as CPU0 alone.  The herald says
`SUMEX-AIM Tenex 1.31.82, SUMEX-AIM EXEC 1.51` (no emulator marker, so
that the monitor can be compared with Lars's binaries word for word).

The userland is not the one of the 1.33/1.34 systems: see below.

## Running it

    ./run.sh install    fresh packs: refresh, bit table, EXEC, users, userland
                        (about 75 seconds); ends logged in as OPERATOR at !
    ./run.sh            boot from the packs (RLRMON reads the monitor from the disk)
    ./run.sh dectape    the same with the swappable monitor from the boot DECtape
    ./run.sh eddt       fresh packs, monitor loaded, stops in EDDT (SYSLOD$G is next)
    ./test.sh           install again and smoke-test (about 100 seconds, see below)

`MON=dir` takes the monitor from `dir` instead of `../seed/sumex` (install,
eddt, test); the packs remember what they were installed from
(`media/installed-mon`).  `PORTOFFSET=n` moves the ports.  The EXEC asks for
the date at every start (the DK10 does not keep one); the do-files answer
with today in 1977 (`SUMEXDATE="mm/dd/77 hh:mm"` gives another), never
before the time TENEX had at the end of the last run (`media/tenex-end`).

Users: OPERATOR/OPERATOR, GUEST/SECRET, account 1; `ENABLE` for the
capabilities.  The console is TTY100 (64 scanner lines, then the CTY);
control-C gets the EXEC.  More terminals: `telnet localhost 12349` (line 0
is SUMEX's logging terminal, which takes no logins; run.sh holds it and what
the monitor prints there goes to `line0.log`); the TYMNET base listens on
12350, but nothing on the host speaks its protocol.  Shut down as OPERATOR:
`ENABLE`, `QUIT`, `H`, `.` (prints `HALT TENEX.`), then control-\ and `q` in
the simulator (the first control-\ may land back in the do-file's
`continue`: look for `sim>`).

An idle SUMEX keeps one host processor busy: the monitor runs the DK10 at
1 ms, which the simulator cannot sleep through.

## The userland

`mktape.sh` writes the tape the install loads (its `.list` names the origin
of every file); the boot DECtape (`mkmedia.sh`) has the EXEC, DLUSER,
DUMPER, `ERROR.MNEMONICS` (IMSSS) and the BUGTABLE.

* From `ext/build-tenex` (Lars Brinkhoff's builds for this monitor): EXEC
  1.51 (`<SYSTEM>EXEC.SAV`), DLUSER, DUMPER (MINI-DUMPER), TECO 1.29, MACRO
  (MACRO 50; the monitor is built with it), LOADER, JOBDAT.REL, CCL, RUNFIL,
  FAIL, STENEX.UNV.
* From `ext/imsss` (IMSSS TENEX 1.31, the same generation): PA1050
  (`pa1050.sav.20`; build-tenex's is an empty file, and MACRO and LOADER
  need one), MACRO53 (MACRO 53A), UDDT, SDDT, SOS, SRCCOM, PIP, DELVER,
  FILES, LISP (INTERLISP-10 of 21 Jan 1976).
* From `../seed/userland`: `<LISP>BOOT.SAV`, INTERLISP's bootstrap.

Why not `../userland`: it is built for BBN 1.34, and SUMEX 1.31 lacks
JSYSes it uses; its SNDMSG stops at once with `ILLEG INST 104000000165 -
JSYS ERROR: Unassigned JSYS executed`.  Its EXEC 1.54 does start on SUMEX
(`SUMEX-AIM Tenex 1.31.82, SUMEX-AIM EXEC 1.54`, DIRECTORY, SYSTAT and TYPE
worked in a trial) but was not tried further; EXEC 1.51 is the EXEC that
goes with this monitor.  Every program of the tape above starts; TECO,
MACRO 50, LOADER, SAVE, INTERLISP and DUMPER are used by the test or the
rebuild.  There is no mail and no network software on the tape.

## The smoke test

`test.sh` re-installs (the packs are cleared) and runs two simulators one
after the other: `run.sh test` (`test.do`: the install, then TECO writes
`TEST.TXT`, TECO writes `HELLO.MAC`, MACRO, LOADER, START, `SAVE HELLO.SAV`,
INTERLISP adds and defines a function, HALT) and `run.sh check` (`check.do`:
boot from the disk, `TYPE TEST.TXT`, `RUN HELLO.SAV`, TECO, SYSTAT, GUEST
logs in, HALT).  20 PASS lines (19 for a monitor without RLRMON); FILE-KEPT and PROGRAM-KEPT are the files
written before the HALT, read after the reboot.  With Lars Brinkhoff's
binaries as they are (no DDMP fix: `MON=dir` with only his `tenex.sav` and
`tenex.swp`) PROGRAM-KEPT fails: `RUN HELLO.SAV` gives `ILLEG INSTRUCTION
TRAP IN EXEC`.

## Rebuilding the monitor on SUMEX

    ./run.sh install    (once; then halt it)
    ./rebuild.sh        about 100 seconds

`rebuild.sh`, unattended:

1. `mksrc.sh`: copies every file of `ext/build-tenex/mon` to `work/src/`
   (TENEX names, versions dropped), applies `src/sumex.diff`, adds
   `src/SXHDR.MAC`, `src/SXEND.MAC` and `src/lodx.cmd` (as `LODX.CMD`), and
   writes the DUMPER tape `work/media/src.tap` with them (CR LF),
   `JOBDAT.REL` and `REBUILD.CMD`.
2. `run.sh rebuild` (`rebuild.do`): boots from the packs, logs in as
   OPERATOR, empties `<MON>` (made by DLUSER at the install), loads the tape
   into it and runs `RUNFIL REBUILD.CMD`: `MACRO` with
   `STENEX.REL_SXHDR.MAC,STENEX.MAC,SXEND.MAC` (the universal, as SUMEX's
   `STENEX.RUN` makes it from TTY:), `CCL` with `COM @ASSA.SMX` (SUMEX's
   45 assemblies, as in `MONBUILD.CTL`), `LOADER` with `LODX.CMD`, `SSAVE 0
   677 AMON.SMX`, `START` (POSTLD: symbol table, BUGTABLE, BUGSTRINGS,
   MONSYMS, RLRMON), `SSAVE 0 677 AMON.SMX`.  DUMPER dumps `<MON>` to
   `work/media/out.tap`, TENEX is halted.  Console: `work/rebuild.log`.
3. Reads the tape on the host (`mini-dumper -x`) into `work/out/`.
4. Makes `work/monitor/`: `amon.sav` (the SSAVE file), split into
   `tenex.sav` (resident, 20-377777) and `tenex.swp` (swappable,
   400000-450777), and `bugtable.sumex-aim`, `rlrmon.sumex-aim`,
   `monsyms.sumex-aim`, `bugstrings.txt`.
5. Checks the log (STENEX without errors; 45 CCL assemblies with the one
   error SUMEX's sources have, `LKPBIT` undefined in PAGEM; LOADER: `1
   UNDEFINED GLOBAL(S)`, LKPBIT; POSTLD: `450 IS LAST PAGE OF SWAPPABLE
   CODE`) and compares the files with `../seed/sumex`.

`<MON>` is emptied first because CCL's COMPILE leaves a `VERSIO.MAC` one
version up (13183) and skips sources whose `.SRL` is newer.  LKPBIT is an
ILLIAC 4 symbol defined nowhere (`RELKI1: TLZE 2,LKPBIT`); SUMEX removed
the reference on 4 Aug 1977; it assembles as `TLZE 2,0`, as in Lars's
binary, and is left alone.

### Where the seed comes from

`bootstrap.sh` is the record: Lars Brinkhoff's `tenex.sav`/`tenex.swp`
(built on TOPS-20) with the DDMP fix as two deposits (`patch.do`: JFCL at
105617 and 105620), installed and tested, then `rebuild.sh` on that system
with the fix in the source; its `work/monitor` is `../seed/sumex`.  A
SUMEX installed from the seed rebuilds it identically, all six files.

Against Lars's binaries (`cmplars.py`): built on SUMEX from the unchanged
sources (in the first bring-up, `../doc/notes/24-sumex-ki10.md`), the
swappable monitor was identical and the resident one differed in six words:
20-22, leftovers of the building fork in low core, and the three floating
constants of SCHED's EXPFF table at 101300-101302, one unit in the last bit
(his `200767423111`, here `...110`, the nearer value).  With the fix the two
instructions (DDMP9+12, +13) are gone, so everything after them is two words
lower, and every reference to it, in the swappable monitor too.
`./cmplars.py ../ext/build-tenex/install/boot/tenex.sav ../seed/sumex/tenex.sav`
allows for that shift and finds, besides it, the same six words, the two
words at 120-121 (`170353` there, `170351` here: two lower as well, though
past the shifted range) and one symbol more, SKDPDL, at 170776-170777 at the
top of POSTLD's compacted symbol table (why there is room for it now was not
traced).  For `tenex.swp` the shift is the only difference.

## What was changed in SUMEX's sources, and why

All of it is in `src/sumex.diff`, with the reasons:

| File | Change | Why |
|---|---|---|
| `PAGEM.MAC` | `TLNN 1,-1B31` / `JRST DDMP1S` in DDMP9 under `repeat 0`, with SUMEX's comment | DDMP skipped the index blocks of closed files still in core, and HALT does not flush them: files written before a HALT were empty after the reboot.  SUMEX's own fix of 1 Nov 1978 (`ext/imsss/files/mon/pagem.smx.1`) |

Our own files: `src/SXHDR.MAC`, `src/SXEND.MAC` (the lines `STENEX.RUN`
types from TTY: around `STENEX.MAC`) and `src/lodx.cmd` (`LODX.SMX`'s LOADER
lines with `DSK:` for `SYS:` and no FORLIB search, `(MG)` for `(FMG)`).

## Things to know

* A tape is on MTA0 from the start (the userland tape): with none, the
  emulated TM10 interrupts at start-up while MAGTAP has no unit going, and
  MTNXT, entered with UNIT 0 instead of an AOBJN pointer, loops for ever in
  the scheduler (the system hangs after `TENEX RESTARTING` or at the first
  prompt).  Whether the real TM10 would interrupt there is not known.
* DLUSER says `? CAN'T CREATE USER x AS DIRECTORY NUMBER n, CONTINUING...`
  for every user: SUMEX's CRDIR returns +1 always, Lars's DLUSER (the 1975
  source) expects +2.  The directories are made.
* Run DUMPER from `<SUBSYS>` only for tapes without `DUMPER.SAV` on them:
  restoring the running DUMPER over itself fails (`IO DATA ERROR`).
* BUGCHKs go to line 0 (`line0.log`); `SCHED HALTED` at every HALT.
* Not done: the network (IMP, NCP; the host table), TYMNET, the plotter,
  the second processor, the later SUMEX fixes in `pagem.smx.1` (among them
  "Moved PLKV decrement after the DPB in SWPI1", 1981).

## Files

    run.sh, mkmedia.sh, mktape.sh, install.do, boot.do, diskboot.do, restart.do, simh/*.do   running it
    test.sh, test.do, check.do                                                                  the smoke test
    rebuild.sh, mksrc.sh, rebuild.do, bootstrap.sh, cmplars.py                                  rebuilding it
    src/        sumex.diff, SXHDR.MAC, SXEND.MAC, lodx.cmd
    media/      generated: packs, drums, boot DECtape, userland tape
    work/       generated: src/, tape/, media/, out/, monitor/, logs

Background: `../doc/notes/24-sumex-ki10.md` (the first bring-up, with the
simulator fixes it needed).
