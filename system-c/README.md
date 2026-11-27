# System C: BBN TENEX 1.34 on the emulated KA10

BBN's TENEX 1.34.0 as it ran on BBN-SYSTEM-C (ARPANET host 241, Dec 1975),
built from BBN's sources (`../ext/tenex/134-tenex`) with System C's own
parameter file and disks.  The simulator (`../ext/ka10-simh`) provides a
KA10 with the BBN pager and 256K words, the Systems Concepts SA-10 at device
274 with five 3330-1 packs (Calcomp CD230) on its channel 0, a DC10 scanner
with 8 lines, a TM10 magtape, DECtapes, BBN's real-time clock (the date is
today's, 51 years back) and the IMP interface.  The herald says
`BBN-TENEX 1.34.0, BBN-SYSTEM-C (KA10 EMULATOR, SA-10)`.

## Running it

    ./run.sh install    fresh packs: refresh, bit table, users, EXEC, userland (about a minute);
                        ends logged in as OPERATOR at !
    ./run.sh            boot from the packs (RLRMON reads the monitor from pack 4)
    ./run.sh dectape    the same with the swappable monitor from the boot DECtape
    ./run.sh eddt       fresh packs, monitor loaded, stops in EDDT (SYSLOD$G is next)
    ./run.sh ... net    with the IMP interface connected (IMP 49, host 3)
    ./run.sh userland   boot and rebuild the userland (../userland/rebuild.sh does this)
    ./run.sh test       boot and smoke-test the userland (../userland/test.sh)

`MON=dir` takes the monitor from `dir` (relative to where you are) instead
of `../seed/system-c`, for example `MON=work/monitor ./run.sh install`; the
packs remember what they were installed from (`media/installed-mon`), and the
other modes boot that.  `USERLAND=dir` (install) takes the userland files
built here from `dir` instead of `../seed/userland`, for example
`../userland/work/bin` (see `../userland/README.md`).  `PORTOFFSET=n` moves
the ports.

Users: OPERATOR/OPERATOR, GUEST/SECRET, account 1; `ENABLE OPERATOR` for
the capabilities.  The console is the operator's terminal; control-C gets the
EXEC.  More terminals: `telnet localhost 12347` (line 0 is held by run.sh;
what the system prints there goes to `line0.log`).  Shut down as OPERATOR:
`ENABLE OPERATOR`, `QUIT`, `H`, `.` (prints `HALT TENEX.`), then control-\
and `q` in the simulator (the first control-\ may land back in the
do-file's `continue`: look for `sim>`).

## Rebuilding the monitor on System C

    ./run.sh install    (once; then halt it)
    ./rebuild.sh        about a minute

`rebuild.sh` does, unattended:

1. `mksrc.sh`: copies BBN's sources to `work/src/`, applies `src/sysc.diff`
   (every change to BBN's files, each with its reason), adds `src/DRMDMY.MAC`,
   `STHDR.MAC`, `STEND.MAC`, and writes a DUMPER tape `work/media/src.tap` with
   them (CR LF), `JOBDAT.REL` (from `ext/imsss`) and `REBUILD.CMD`.
2. `run.sh rebuild` (`rebuild.do`, simh `expect`/`send`): boots from the
   packs, logs in as OPERATOR, makes `<MON>` (`^ECREATE`, disk limit 20000;
   `[OLD]` on a second run), loads the tape into it with DUMPER, and runs
   `RUNFIL REBUILD.CMD`.  RUNFIL types the file at an EXEC of its own:
   `MACRO` (MACRO 53A, `<SUBSYS>MACRO.SAV`) with the 52 assemblies of
   `src/asm.cmd` (BBN's ASSCL.CMD order), control-C, `RESET`, `LOADER`
   (LOADER 57) with `src/lodk.cmd`, `SSAVE 0 677 CMON.SAV`, `START` (POSTLD:
   boundaries, symbol table, BUGTABLE, BUGSTRINGS, MONSYMS, RLRMON), `SSAVE 0
   677 CMON.SAV`.  Then DUMPER (not enabled) dumps `<MON>` to
   `work/media/out.tap`, and TENEX is halted.  The console is in
   `work/rebuild.log`.
3. Reads the tape on the host (`cat36`, `mini-dumper -x`) into `work/out/`.
4. Makes `work/monitor/`: `cmon.sav` (the SSAVE file), split with
   `../lib/ssave2sav.py` and `dump` into `tenex.sav` (resident, 20-377777,
   loaded by simh) and `tenex.swp` (swappable, 400000-451777, on the boot
   DECtape), and `bugtable.bbn-system-c`, `rlrmon.bbn-system-c`,
   `monsyms.bbn-system-c`, `bugstrings.txt`.
5. Checks the log (52 times `NO ERRORS DETECTED`, nothing undefined at
   LOADER's `/U`; POSTLD reports `451 IS LAST PAGE OF SWAPPABLE CODE`,
   `SWPCOR= 160`) and compares the files with `../seed/system-c`.

The result is identical to the seed, all six files, and a System C installed
from the rebuilt monitor (`MON=work/monitor ./run.sh install`) rebuilds it
identically again.  No word of the images depends on the date or time of the
build.

By hand, on a system where `rebuild.sh` has run once (the sources and
`REBUILD.CMD` stay in `<MON>`):

    @LOGIN OPERATOR OPERATOR 1
    @CONNECT MON MON
    @RUNFIL
    COMMANDS FROM FILE: REBUILD.CMD
    ...
    FINISHED.

To get the files out, attach a new tape image (`attach mta0 out.tap` at
`sim>`) and run `DUMPER`, `D`, an identification line, unit `0`; after the
totals DUMPER waits for LPT:, which System C does not have (`[LPT: Busy-`):
control-C twice.

## What was changed in BBN's sources, and why

All of it is in `src/sysc.diff`, with the reasons; in short:

| File | Change | Why |
|---|---|---|
| `PARAMS.S` (= `PARAMS.MAC`, System C's `PARAMS.C` of 3 Dec 1975) | DC10 scanner with 8 lines (`NSCNLN`, `NDLS`, `DECDLS`), operator terminal the CTY (`OTYLNE`) | System C had no scanner; the emulator's DC10 is DEC's |
| | `SSATF` off | magtapes on the TM10: the STC drives on SA-10 channel 1 are not emulated |
| | `JTRPSW` 1 instead of 2 | JSYS trapping without BBN's page-600 hardware modification |
| | `.DIRECTIVE XSRCVN` commented out | not known to DEC MACRO 53A |
| `PROLOG.MAC` | `OPDEF UMOVE/UMOVEI/UMOVEM/UMOVES` | built into BBN's MACRO, not DEC's |
| `SCHED.MAC` | `SCDVE==RESMA0-1` for `.-1` | LOADER cannot define a symbol by polish |
| `STORAG.MAC` | `=:NRPLBG+n` for `=:GRPFIL+n` | the same |
| `SYSINI.MAC` | `SKIPE ACCIFG` before `CALL MAPBTF` | BBN's own fix of 14 Jan 76 (`PATCHES.GRIPES`): without it a refresh stops with BUGHLT `FAILED TO GTJFN DSKBTTBL` |
| `DSKPAK.MAC` | four `BYTE (WCSZ)..(ADSZ)` words as `XWD` | MACRO 53A cannot put an external into a BYTE field (E errors); same words |
| `SYSNAM.MAC` | `(KA10 EMULATOR, SA-10)` in the herald | marker |
| new: `DRMDMY.MAC` | dummy drum: the later `<134-TENEX>DRMDMY.MAC` (1978, from 135-tenex) + `NDRMEW`, `DRMCFE`, `CHKDRM` | assembled by ASSCL.CMD but missing from the tree |
| new: `STHDR.MAC`, `STEND.MAC` | around `STENEX.MAC`: `UNIVERSAL STENEX` with the UMOVE opcodes | the universal for MACRO 53A |

`src/lodk.cmd` is BBN's link order (ASSCL.CMD) for LOADER, with `/-H`
before `EDDT` so that EDDT stays in the resident monitor.

## Files

    run.sh, mkmedia.sh, install.do, boot.do, diskboot.do, restart.do, simh/*.do   running it
    rebuild.sh, mksrc.sh, rebuild.do                                              rebuilding it
    src/        sysc.diff, DRMDMY.MAC, STHDR.MAC, STEND.MAC, asm.cmd, lodk.cmd
    media/      generated: packs, boot DECtape, userland tape
    work/       generated by rebuild.sh: src/, tape/, media/, out/, monitor/, rebuild.log

Background and the history of how this was first done:
`findings/16-system-c.md`, `findings/21-sa10-emulation.md`,
`findings/13-toolchain-for-134.md` in the research workspace.
