# SRI-AI: SRI-AIC TENEX 1.33.23 on the emulated KA10

SRI-AIC's TENEX 1.33.23 as it ran on SRI-AI (ARPANET host 66, May 1975),
built from SRI's sources (`../ext/tenex/133-tenex`, assembled as SRI's
`assaic.cmd` does, with the parameter file `PARAMS.AI`) with as few changes
as the emulated machine needs.  The simulator (`../ext/ka10-simh`) provides
a KA10 with the BBN pager and 256K words, DEC's RP10 with eight RP02 packs
(`dpa0-7`, all in one file structure as SRI's NPACKS 8), a DC10 scanner with
8 lines, a TM10 magtape, DECtapes, BBN's 1 ms clock and the IMP interface.
SRI had no clock with the date: every start asks for it, and the do-files
answer with today's date and time in 1975 (`SRIDATE`).  Not here: SRI's
Bryant drum (swapping goes to the swap band in the middle of the packs), the
PDP-15 with its displays, arm, voice box etc., and the TV camera.  The
herald says `SRI-AIC Tenex 1.33.23, SRI-AI (KA10 EMULATOR)`.

The userland is System C's (`../userland`, the same tape and install).

## Running it

    ./run.sh install    fresh packs: refresh, bit table, users, EXEC, the date, userland
                        (about a minute); ends logged in as OPERATOR at !
    ./run.sh            boot from the packs (RLRMON reads the monitor from pack 7)
    ./run.sh dectape    the same with the swappable monitor from the boot DECtape
    ./run.sh eddt       fresh packs, monitor loaded, stops in EDDT (SYSLOD$G is next)
    ./run.sh ... net    with the IMP interface connected (IMP 2, host 1: UDP
                        24052 here, 24051 the IMP's, plus PORTOFFSET)
    ./run.sh test       boot and smoke-test the userland (SYSTEM=sri-ai ../userland/test.sh)

`MON=dir`, `USERLAND=dir` and `PORTOFFSET=n` as for System C
(`../system-c/README.md`): the monitor defaults to `../seed/sri-ai`, the packs
remember what they were installed from (`media/installed-mon`).
`SRIDATE="mm/dd/75 hh:mm"` sets the date typed at start-up; by default it is
the next minute of today in 1975, and never before the time TENEX had at the
end of the last run (`media/tenex-end`): a clock that goes back makes newer
files look older (no `[YOU HAVE NEW MAIL]`; EXEC 1.54 asks `PLEASE RECONFIRM`
when the date is before the last write of `<ACCOUNTS>FACT.`, and the
do-files then confirm).

Users: OPERATOR/OPERATOR, GUEST/SECRET, account 1; `ENABLE OPERATOR` for
the capabilities.  The console is TTY10 (8 scanner lines, then the CTY);
control-C gets the EXEC.  More terminals: `telnet localhost 12348` (line 0 is
held by run.sh; job 0's log goes to `line0.log`).  Every start logs two
harmless BUGCHKs (`ACTINI: Failed to find UACHK.FILE`, `MAPGRP - FAILED TO
GTJFN FOR PIE-SLICE-GROUP.DATA`).  Shut down as OPERATOR: `ENABLE OPERATOR`,
`QUIT`, `H`, `.` (prints `HALT TENEX.` and the BUGCHK `SCHED HALTED`), then
control-\ and `q` in the simulator (the first control-\ may land back in the
do-file's `continue`: look for `sim>`).

The CTY puts five rubouts (fill) between CR and LF; the do-files match that
line end as `%CTYNL%` (set in `run.sh`).

## Rebuilding the monitor on SRI-AI

    ./run.sh install    (once; then halt it)
    ./rebuild.sh        about a minute

`rebuild.sh` does, unattended, what System C's does (`../system-c/README.md`):

1. `mksrc.sh`: copies SRI's modules to `work/src/`, applies `src/sri.diff`,
   adds `src/DRMDMY.MAC`, `src/PDPDMY.MAC` and System C's `STHDR.MAC`,
   `STEND.MAC`, and writes the DUMPER tape `work/media/src.tap` with them
   (CR LF), `JOBDAT.REL` (from `ext/imsss`) and `REBUILD.CMD`.
2. `run.sh rebuild` (`rebuild.do`): boots from the packs, logs in as
   OPERATOR, makes `<MON>`, loads the tape and runs `RUNFIL REBUILD.CMD`:
   `MACRO` (MACRO 53A) with the four assemblies of `src/asmuni.cmd`, control-C,
   `RESET`, a second `MACRO` with the 39 of `src/asm.cmd` (assaic.cmd's order),
   control-C, `RESET`, `LOADER` (LOADER 57) with `src/lodk.cmd`, `SSAVE 0 677
   CMON.SAV`, `START` (POSTLD), `SSAVE 0 677 CMON.SAV`.  Then the printer is
   detached (below), DUMPER dumps `<MON>` to `work/media/out.tap`, and TENEX
   is halted.  The console is in `work/rebuild.log`.
3. Reads the tape on the host into `work/out/`.
4. Makes `work/monitor/`: `cmon.sav`, `tenex.sav` (resident, 20-174777),
   `tenex.swp` (swappable, 400000-447777), `bugtable.sri-ai`,
   `rlrmon.sri-ai`, `monsyms.sri-ai`, `bugstrings.txt`.
5. Checks the log (43 times `NO ERRORS DETECTED`, nothing undefined at
   LOADER's `/U`, POSTLD's `447 IS LAST PAGE OF SWAPPABLE CODE`) and compares
   the files with `../seed/sri-ai`.

The result is identical to the seed, all six files, and an SRI-AI installed
from the rebuilt monitor (`MON=work/monitor ./run.sh install`) rebuilds it
identically again.  The seed itself was built on System C (MACRO 53A and
LOADER 57 there too) from the same sources, when SRI-AI was first brought up;
building on SRI-AI gives the same words.  About a minute on fresh packs.

Two MACRO runs: with FILEDEF (`FILE.MAC`) the first universal of a MACRO
53A run, every module that searches it and uses TITLE stops with `?MCRUVS
UNIVERSAL VERSION SKEW, REASSEMBLE UNIVERSAL FILEDE`; made after STENEX and
PROLOG in the same run it is fine (found by bisection when SRI-AI was first
built; the cause in MACRO was not traced, there is no MACRO 53 source).

The printer: the emulated LP10 ignores a DATAO that follows a CONO without
the done bit, and SRI's LINEPR starts every buffer after the first that way
(`LPTST1`), so a long listing stops after two buffers and the job hangs, with
the CTY.  DUMPER's listing is long; `rebuild.do` detaches the printer before
the dump, LPT: is then off line ("busy", as on System C, which has none), and
two control-C get the EXEC back (`../lib/dumphalt.do`).

## What was changed in SRI's sources, and why

All of it is in `src/sri.diff`, with the reasons; in short:

| File | Change | Why |
|---|---|---|
| `PARAMS.AIK` (= SRI's `PARAMS.AI` of 27 Mar 1975) | `NSCNLN` 8 instead of 100 | the emulated DC10 has 8 lines |
| | `TVN`, `FIFN` and the PDP-15's devices off | not emulated |
| | `DRMCHN` off | no Bryant drum: swapping on the packs (SRI's own swap band) |
| | `MTDCHN`, `MTACHN` added | PI channels for the TM10 (as BBN 1.34) |
| `PROLOG.MAC` | `OPDEF UMOVE/UMOVEI/UMOVEM/UMOVES` | built into BBN's MACRO, not DEC's |
| `PROLOG.MAC`, `FILE.MAC` | `SYN .ORG,ORG`, `SYN .ASSIGN,ASSIGN` | DEC MACRO 50 and later have only `.ORG`, `.ASSIGN`; BBN's own fix in 1.34 |
| `DSK.MAC` | `)` added to a BUG call | source bug, fixed in 1.34 |
| `DSKPAK.MAC` | `NCRSTK` defined before use | V error; as 1.34 |
| `SCHED.MAC` | six tables (FKINTT FKINTW FKIFAV FKCAPT JOBACT SKDUSR) | used by SRI's FORKS, PAGEM, SWPMON and defined nowhere; storage only |
| | `MAXQ` defined before use | V errors; as 1.34 |
| | `SCDVE==RESMA0-1` for `.-1` | LOADER cannot define a symbol by polish |
| `SWPMON.MAC` | `=:NRPLBG+n` for `=:GRPFIL+n` | the same |
| `MAGTAP.MAC` (BBN's, for SRI's) | `SEARCH FILEDEF,STENEX,PROLOG` | SRI's MAGTAP drives the tapes on the PDP-15; BBN's TM10 driver needs 1.33's FILEDEF |
| `SYSNAM.MAC` | `(KA10 EMULATOR)` in the herald | marker |
| new: `DRMDMY.MAC` | dummy drum: System C's without CHKDRM | for SRI's DRMBRY |
| new: `PDPDMY.MAC` | `.TVPIC`/`.FIFOP` = `JRST UJSYS`, `TVINI`/`FIFBEG` = `RET`, four words | for PDP15 and TV, whose symbols SWPMON, FILINI and the JSYS table use |

`src/lodk.cmd` is the link order, reconstructed from `assaic.cmd` and System
C's `lodk.cmd` (SRI's `lod10x.ctl`/`.run` are unreadable): `/73000O` is
SRI's RESMA0, `/-H` before EDDT keeps EDDT in the resident monitor.

Not done (as in the first bring-up): IIT (JSYS 630) is inert and JOBACT
stays zero (the six tables are storage only); no `<SYSTEM>UACHK.FILE`,
CHECKDSK, PIE-SLICE-GROUP.DATA or AUTOJOBS; READMAIL answers a plain RETURN
with `? Need a date` (not traced; `D` and a date works); the network is
assembled in but not tried against an IMP here.

## Files

    run.sh, mkmedia.sh, install.do, boot.do, diskboot.do, restart.do, simh/*.do   running it
    rebuild.sh, mksrc.sh, rebuild.do                                              rebuilding it
    src/        sri.diff, DRMDMY.MAC, PDPDMY.MAC, asmuni.cmd, asm.cmd, lodk.cmd
    media/      generated: packs, boot DECtape, userland tape
    work/       generated by rebuild.sh: src/, tape/, media/, out/, monitor/, rebuild.log

Background and the history of how this was first done (built on System C):
`findings/20-sri-ai.md` in the research workspace.
