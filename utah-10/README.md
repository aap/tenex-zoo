# UTAH-10: TENEX 1.28 of 1971, configured as UTAH-10 (the configuration is chosen, see below)

TENEX 1.28 is the earliest TENEX monitor whose sources survive: BBN's
monitor of November and December 1971 (Tomlinson and Murphy), from a tape
of MIT's (`../ext/tenex/128-tenex`).  Here it is assembled and loaded from
those sources, runs on the emulated KA10 with BBN pager, has an EXEC, keeps
users and files, is on the ARPANET with the old Telnet protocol and with
BBN's FTP server of 1975 and the user FTP (made to run on it), and
rebuilds its own monitor, identical to the seed.  The herald:

     BBN-TENEX 1.28, UTAH-10 EXEC 1.54 FOR TENEX 1.28

Nothing here comes from BBN's private 1972 tape: the 1971 sources, the
later public TENEX sources of `../ext/tenex` (EXEC 1.54, NETSER, TELNET,
the FTP server and the user FTP),
the IMSSS tape (`../ext/imsss`: TENDMP's source, MACRO 53A, the early FAIL,
LOADER 55(64), PA1050, UDDT), build-tenex (DLUSER's source, RUNFIL) and
files of our own, each marked as such.

## Running it

    ./run.sh install    fresh packs: refresh, bit table, users, EXEC, the programs (about 90 s);
                        ends logged in as OPERATOR at !
    ./run.sh            boot the installed packs (SYSGO1: the resident monitor loaded by simh,
                        the swappable one from the boot DECtape); the date is typed for you
    ./run.sh ... net    the same with the IMP interface (IMP 4, host 0); job 1 runs NETSER,
                        NETSER the FTP server (see "The network", "FTP")
    ./run.sh eddt       fresh packs, the monitor loaded, stops in EDDT (SYSLOD$G is next)
    ./rebuild.sh        on the installed, halted UTAH-10: the monitor rebuilt on itself (3 min)
    ./test.sh           on the installed, halted UTAH-10: a scripted session of the EXEC's
                        commands, PASS/FAIL for each (3 min)
    ./mkseed.sh         on an installed, halted System C (../system-c): the seed built there
    LDS1=1 ...          any of these with the E&S LDS-1 display and BBN's 1 ms clock
                        (the variant of ../seed/utah-10-lds1; see "The display")
    LDS1=1 ./run.sh demo   boot, assemble and run DPTEST on the display, halt; the
                        picture in work/demo.png

`MON=dir` installs from another monitor and set of programs than
`../seed/utah-10` (for example `MON=work/seed` after `mkseed.sh`).
`PORTOFFSET=n` moves the ports; the terminal lines are on `telnet
localhost 12350+n` (line 0 is held by run.sh: the operator's log goes to
`line0.log`).  For a network described elsewhere (arpanet-zoo) run.sh
takes `DCPORT`, `IMPLINK` and `PDP10KA`.  There is no clock with the date:
every start asks for it, and the do-files answer with today in 1972
(`UDATE` sets another).

Users: OPERATOR/OPERATOR (all capabilities), GUEST/SECRET, account 1;
`ENABLE` (no password: see the EXEC below).  The console is the operator's
terminal; control-C gets the EXEC.  Shut down as OPERATOR: `LOGOUT`,
control-C, `LOGIN OPERATOR OPERATOR 1`, `ENABLE`, `QUIT`, `H`, `.`; then
control-\ and `q` in the simulator.  The log-out first matters: 1.28's halt
(the mini-exec's H) waits for DDMP, which only marks a changed page of a
file for the disk at its next swap-out; pages still in a working set are
not written, and a file written just before the halt is lost (found here;
`simh/halt.do`).

## Why "UTAH-10"

The configuration is ours: no Utah parameter file, disk or terminal list
survives.  What there is:

- RFC 101 (Feb 1971): Utah's "PDP-10/50 probably going to be running TENEX
  in the fall"; RFC 254 (Oct 1971): "UTAH PDP-10 TENEX Network address 4
  ... similar to the system at BBN";
- RFC 325 (Apr 1972) shows Utah's herald, `UTAH TENEX 1.28.03, JANUARY 31,
  1972` with an EXEC 1.33.3 (OCR);
- RFC 597 (1973): UTAH-10, host 4 (IMP 4, host 0), a "limited server"; the
  Telnet surveys of 1974-75 list UTAH-10 with the old Telnet only, which is
  what 1.28's NCP speaks.

So: TENEX 1.28 at Utah, host 4.  The rest is chosen: the KA10 with BBN
pager and 256K the emulator has; BBN's System B of 24 Nov 71
(`paramb.mac`: 10 jobs, RP02 packs, no drum, swapping on the disk) as the
nearest 1971 configuration to the emulator's devices; an RP10 with two RP02
packs (files on tracks 0-149 and swapping on 150-199 of pack 0, the monitor
image for reloading at track 200); a DEC DC10 with 8 lines and the CTY;
a TM10 magtape; Mountain time.  Utah's own 1.28.03 edits do not survive;
this is BBN's 1.28 configured for host 4.

## What is 1971 text and what is ours

| | Lines | From |
|---|---|---|
| Monitor sources as assembled (36 files) | 36 349 | |
| of which 1971 text, unchanged | about 35 600 | `128-tenex`: parmac, sched, pagem, pidisp, swpmon, ttysrv, impdrv, rp2drv, dskind, dumdrv, postld, the utilities, the file system; STENEX of 24 Nov 71 from `sys.collec` |
| 1971 text, changed (`src/utah10.diff`) | 23 lines out, 18 in, 6 places | PARAMU (from System B's), FSSYSU (from System A's), FSDEF, NETAC1 |
| later public text | 357 (TENDMP) | the IMSSS tape's TENDMP.10X of Oct 1972, one line changed |
| ours | 50 (+ the host list) | `src/LDI0.MAC`, `LDI1.MAC`, `STEN0.MAC`, `ZLAST.FAI`; 8 host names from `src/hosts.txt` |
| EXEC 1.54 | 17 107 | `154-exec` (Plummer, Oct 1975) |
| its changes for 1.28 (`src/exec128.diff`) | 39 places, under `T128` | ours |
| DLUSER, NETSER, TELNET changes (`src/user128.diff`) | 17 places, under `T128` | ours |
| FTP server 1.43 (five files), user FTP 1.22 | 4 666, 3 098 | `cusps` (Clements and Sussman, BBN, 1974-75) |
| their changes for 1.28 (`src/ftp128.diff`) | 25 places, under `T128` | ours |
| with `LDS1=1`: DISPLA, the LDS-1's driver ("The display") | 1 283 | `128-tenex/disp.mac` (Tomlinson, Sep 1971), unchanged |
| its configuration (`src/lds1.diff`) | 2 lines back as System B had them, 2 added | PARAMU, FSSYSU (NDP, NDC) |
| DPTEST, a program for the display (`demo/DPTEST.MAC`) | 387 | ours |

Every change says why where it is made (the comments in the `.diff`
files).  The research workspace has the full list of inputs
(`wip/tenex128/PROVENANCE.md`).

## The seed and the rebuild

`../seed/utah-10` holds what the install takes: the monitor split for
booting (`tenex.sav`, resident 20-177777, loaded by simh; `tenex.swp`,
swappable 240000-272777, read by TENDMP from the boot DECtape), POSTLD's
`bugtable.img`, `monsyms.tbl`, `rlrmon.sav`, `bugstrings.txt`, and the
programs: `exec.sav` (the EXEC), `dluser.sav`, `dumper.sav`, `netser.sav`,
`telnet.sav`, `ftpsrv.sav`, `ftp.sav` (13 files, 496 725 bytes).
`../seed/utah-10-lds1` is the variant with the display ("The display"):
only the files that differ, the monitor's six and `dptest.sav` (7 files,
284 798 bytes); the install takes the other programs from `../seed/utah-10`.

`mkseed.sh` makes all of it from source on System C (BBN 1.34, `../system-c`):
`mksrc.sh` and `mkuser.sh` put the sources and the tools on a DUMPER tape;
System C loads it into `<UTAH10>`, and RUNFIL types `MONITOR.CMD` and
`USER.CMD` at an EXEC: MACRO 53A for the monitor group (10 assemblies),
the early FAIL for the file system (one assembly) and for the 1971 DUMPER,
LOADER 55(64) for the monitor, the storage check in DDT, POSTLD, SSAVE and
two plain saves; then EXEC, DLUSER, TELNET, the FTP server and the user
FTP (MACRO 53A), NETSER (FAIL 12), loaded with LOADER 57.  About 70
seconds.  The programs are built on System C only; the rebuild on 1.28
(below) is the monitor's.

`rebuild.sh` does the monitor part on UTAH-10 itself, with the same tools
(MACRO 53A and LOADER 55 are 10/50 programs; the IMSSS PA1050 runs them on
1.28): its result is identical to the seed, all six files.  Built twice on
System C (Dec 1975 there) and once on UTAH-10 (Dec 1972 there), the monitor
came out the same: no word depends on the date of the build.

### The load

The Feb 1972 monitor manual gives the steps of LOD10X but not its
switches.  The sequence in `mksrc.sh` (MONITOR.CMD) is ours, each switch
from a public text:

    /-S /-B /200O TENDMP /30460O LDINIT /S MON SWPMON FILE /W EDDT POSTLD
    /&SWPPC&O FLIN RITH FLOUT DATIM /W /U /M /P /G

- `/-S`, `/S`, `/W`: local symbols off, on, off (LOADER's dispatch table,
  build-tenex `loader.mac`): TENDMP without, MON, SWPMON and the file system
  with, EDDT and POSTLD without, as BBN's ASSCL.CMD of 1975
  (`134-tenex/ASSCL.CMD`: `/-S /200O ... TENDMP ... /S ... /W /-H EDDT
  POSTLD`) and SUMEX's `lodx.smx` (`(W200O) ... (S)MON.SRL ...`) do;
- `/-B`: the symbol table not moved down (loader.mac DMN2), as SUMEX's
  `(-B)`: POSTLD moves it itself;
- `/200O TENDMP`: TENDMP at 200, as in both; the monitor moves it up to
  377777 before it calls it (swpmon.mac GETSWM);
- `/30460O LDINIT`: "the load address for the resident monitor exists as an
  octal number (preceding LDINIT)" (manual); 30460 is RESMON of the
  parameter file (`TTBUFS+<NTTBF+1>*TTSIZ`, "30460" in its comment);
- `/&SWPPC&O`: the utilities at SWPPC, the end of SWPMON's swappable code
  (parmac.mac RESCD), so that they are swappable and the last thing loaded:
  POSTLD takes the end of the swappable monitor from `.JBFF` (postld.mac);
- `/U /M /P /G`: undefined globals, map, no library search, end (manual:
  "a storage map and list of undefined globals"; `/P` as SUMEX's).

How it was checked: no undefined globals; the DDT check of the manual (no
negative difference); POSTLD's `272 IS LAST PAGE OF SWAPPABLE CODE`; the
system installs, boots, runs and rebuilds itself identically.

## The EXEC: EXEC 1.54 for 1.28

No EXEC of 1971 survives, and the EXEC 1.51 sources of `../ext/tenex` are
cut short (`x5cmd.mac` ends in mid-line); EXEC 1.54 is complete and the
userland already builds it.  `src/exec128.diff` makes it run on 1.28,
every change under the switch `T128` (`src/T128.MAC`, assembled before
XDEF, sets it; without it the result is EXEC 1.54 again).  1.28's JSYS list
ends at SCVEC 301; 1.54 calls 18 JSYSes it does not have:

| JSYS | 1.54 uses it for | On 1.28 |
|---|---|---|
| GETNM (3 places) | the job's subsystem name | from the GETAB tables JOBNAM and SNAMES, where 1.28's SETNM keeps it |
| STPAR (5) | page length, width, terminal flags | SFMOD, which sets them all in 1.28 |
| STTYP, GTTYP (3) | terminal types | none in 1.28: TERMINAL (TYPE) says so, a "scope" type still sets length and width, TRMSTAT leaves the type out |
| CVHST (4) | host number to name | the monitor's own host table (GETAB HOSTN and HOSTAB), else the number |
| GTDAL (2) | disk allocation | DSKSTAT without "allowed"; no over-allocation warning |
| GACTJ, GPSGN (3) | the job's account, pie slices | USESTAT without the account; the pie-slice code is not reached (no GRPDES table) |
| VACCT, GDACC (2) | account check, default account | not done: LOGIN and CACCT take the account given |
| ADVIZ (5) | advising | ADVISE, RECEIVE ADVICE: "NOT IN TENEX 1.28"; BREAK, REFUSE, RECEIVE LINKS break no advice |
| SPLFK (3) | splicing a debugger in | IDDT, BDDT: "NOT IN TENEX 1.28" |
| GFRKH, RFRKH (3) | fork handles | INFER uses RFSTS (1.54's own fallback), RESET does not release handles |
| GFRKS, CPRTF (3) | | not reached in 1.54 either |
| OPRFN (14), HSYS (1) | operator functions, halting | the ^E commands: "NOT IN TENEX 1.28"; HALT: "QUIT TO THE MINI-EXEC, THEN H" |

and four that 1.28 has with its own behaviour: STIW -5 is the terminal's
interrupt mask itself (1.54's job word of -1 made every character an
interrupt: a space or RETURN typed was lost); CRDIR returns +1 also when it
has made the directory; CNDIR cannot check a password for a job that is
logged in (so ENABLE asks for none, as in 1971); the SYSTAT table ends with
the load averages (no shutdown time).  The JSYS instructions left in the
binary for those 18 are all on paths 1.28 never takes.

Commands tried on 1.28 (`test.sh`, and by hand): LOGIN, LOGOUT, DAYTIME,
VERSION, SYSTAT, DIRECTORY, COPY (terminal, disk, DECtape), TYPE, RENAME,
DELETE, UNDELETE, EXPUNGE, CONNECT, DSKSTAT, USESTAT, TRMSTAT, WIDTH,
TERMINAL, MEMSTAT, GET, SAVE, SSAVE, START, RUN, RESET, control-C,
CONTINUE, DDT, ENABLE, DISABLE, MOUNT and UNMOUNT of a DECtape, ^E PRINT,
^E CREATE (a new user), QUIT (to the mini-exec), and over the network
LOGIN, SYSTAT, DAYTIME, LOGOUT, TELNET (out and in, with arpanet-zoo's
tests).  Not tried: LINK and TALK (they need two terminals),
ASSIGN/DEASSIGN, REENTER.

## The other programs

- DLUSER (build-tenex `dluser.mac`, 1975) makes the users at the install;
  1.28's CRDIR returns +1 also on success, so the 1974 DLUSER, which allows
  for CRDIR skipping, would call every new directory a failure:
  `src/user128.diff` looks at AC 1 instead.
- DUMPER is the 1971 tape's own (`128-tenex/dumper.mac`, Mini-Dumper of 13
  April 71, the early FAIL): it reads the tapes of `../ext/tools`'
  mini-dumper and loads the programs at the install.
- NETSER (`cusps/netser.fai`, Tomlinson, to 1975): without CVHST; its
  RESET done without the terminal when the job has none, and it starts
  the FTP server (both under "The network").
- The FTP server and the user FTP: "FTP" below.
- TELNET (`cusps/telnet.mac`, User Telnet 3.5 of 1972-74, the old Telnet
  protocol): it read the host table from the monitor's GETAB tables
  already; for 1.28 it reads HOSTN and HOSTAB (1.28's format) instead of
  HOSTN and HSTNAM, has no terminal types, SFMOD for STPAR, and its command
  mode puts back the terminal interrupt word it found instead of -1 (the
  STIW -5 of the EXEC, above).

## The display: Evans & Sutherland LDS-1

1.28 has a driver for the E&S LDS-1 (Line Drawing System 1, 1969), the
display processor that fetches its own display list from core, transforms,
clips and draws it on a calligraphic scope: DISPLA (`disp.mac`, R. S.
Tomlinson, 23 Sep 71, 1 283 lines of FAIL text), part of the file system.
BBN's System B had the display: its parameter file of 24 Nov 71
(`paramb.mac`) gives it PI channel 6, shared with the paper tape punch
(`DSPCHN==6`); System A's (`parama.mac`) has none.  The Feb 1972 monitor
manual lists DISPLA among the file system's modules and NDP and NDC (display
processes and consoles) among FPARAM's switches; SRI-AIC's 1.33 parameters
(`133-tenex/params.ai`) still have `NDP==4`, `NDC==2`, commented out.
Whether Utah's TENEX had an LDS-1 is not known: giving UTAH-10 one is a
guess.  So the default UTAH-10 has none, as before, and the display is a
**build variant**: `LDS1=1`.

    LDS1=1 ./run.sh install   the variant's monitor (../seed/utah-10-lds1), with
                              <SUBSYS>DPTEST.SAV and DPTEST.MAC; packs as the default's
    LDS1=1 ./run.sh [net]     boot with the LDS-1 (device 130) and BBN's 1 ms clock
                              (device 20) switched on in the simulator
    LDS1=1 ./run.sh demo      boot, assemble demo/DPTEST.MAC with MACRO 53A, load,
                              run it for some seconds, halt; work/demo.png
    LDS1=1 ./test.sh          the 28 checks with the display on, then the demo: 38
    LDS1=1 ./mkseed.sh        the variant's seed on System C (DPTEST.SAV too)
    LDS1=1 ./rebuild.sh       the variant's monitor rebuilt on UTAH-10

The simulator needs the two devices: arpanet-zoo's has them, and
`../setup.sh` applies the same patches (`../lib/simh-patches`, 0014 and 0015)
to `../ext/ka10-simh`; both devices are disabled unless `LDS1=1` switches
them on, so the default systems are as they were.  run.sh refuses `LDS1=1`
with a simulator that has no LDS1 device; `run.sh demo` and `LDS1=1
./test.sh` refuse packs installed without the display (the variant is
known from the monitor named in `media/installed-mon`).

**Headless or a window.**  By default there is no window
(`SDL_VIDEODRIVER=dummy`): the scope's picture goes to a file,
`media/lds1.scope` (`LDS1SCOPE=file` for another), one line of text for
each line or point the scope gets (`L x0 y0 x1 y1 z`, `P x y z`, scope
coordinates -2048..2047 with y up, z the intensity, 0 brightest) and `R` at
each 1/30 s of display time.  `demo/scope2png.py FILE OUT.png` draws the
last refreshes as a PNG (Python's standard library only); `--check` says
whether it is DPTEST's picture.  The file grows by about 5 KB a second while
a display program runs (18 MB an hour) and not at all otherwise; it is
emptied at each boot.  `LDS1WINDOW=1` opens the simulator's display window
(1024 points a side) on a desktop instead (not tried here).

**The variant** (`src/lds1.diff`, applied after `utah10.diff`; none of the
1971 text is changed): PARAMU gets System B's `DSPCHN==6` back, which fills
the JSYS slots 260-270 and assembles the display's hooks in PIDISP (the
frame count on the 1 ms clock, channel 6's DSPSV, DSPRST) and SWPMON (RELDP
and RELDC at logout, DSPKFK when a fork is killed); FSSYSU gets `?NDP__1`,
`?NDC__1` (one process, one console: the emulated LDS-1 has one scope); and
`mksrc.sh` adds `disp.mac` as `DISP.FAI` to the file system's FAIL
assembly, last before ZLAST.  Not after DSKDEV, where the manual lists it:
there the early FAIL fails on one of DISPLA's OPDEFs ("UNREC TERMINATION
CHR. -- OPDEF"), an assembler capacity fault like FSDEF's (`utah10.diff`);
at the end it assembles without a message.  The swappable monitor's layout
stays: FILE's swappable code now ends at 260642 (260141 without), below
SWPMON's at 261000 (PARAMU's SWPMPC); POSTLD still says `272 IS LAST PAGE
OF SWAPPABLE CODE`; the storage check's SPT-RESVLC goes from 353 to 234.
The variant's seed reproduces (`LDS1=1 ./mkseed.sh`: all 14 files
identical) and its monitor rebuilds itself on UTAH-10 with the display,
identical.

**The JSYSes** (the Sep 1973 JSYS manual, section 4, pages 36-42:
`../doc/manuals/TenexJSYSMan_Sep73.txt`; 1.28's numbers from its STENEX of
24 Nov 71): ASNDP 260 assigns a display process (a virtual LDS-1), RELDP
261 releases it, ASNDC 262 and RELDC 263 assign and release consoles
(scopes), STRDP 264 starts a process with a status table (map, frame count,
consoles, PSI channels for its events, the registers), STPDP 265 stops it,
STSDP 266 sets its status, RDSDP 267 reads it, WATDP 270 waits until it
stops.  DISPLA time-slices the one LDS-1 among the processes in frames of
20 ticks of the 1 ms clock: each switch saves the processor's registers
into a monitor block and restores the next one's, by LDS-1 instructions
given with DATAO and short LDS-1 programs in monitor memory.

**The page map.**  A user's display list runs *mapped*: STRDP's map word
`-n,,first` names up to 64 of the user's pages, which STRDP locks in core
and whose core page numbers it writes into the process's map, 9 bits an
entry, four to a word; the LDS-1 loads the 64 entries itself (a group-3
load, device 10) before it runs the list, CONO bit 21 turns the map on and
bit 31 off.  So a display address is the user address less `first*1000`,
and the pages must be readable, writable and executable.  The pages stay
locked while the process runs and are unlocked at every stop.  The
monitor's own LDS-1 programs run unmapped (physical addresses below
100000).  The map is BBN's, known only from this driver; the simulator's
model implements it as the driver uses it.

**BBN's 1 ms clock.**  1.28 counts its millisecond clock TODCLK (the TIME
JSYS, run times, the scheduler's quanta, dismiss times) with device 20,
"OTHER PROCESSOR, REALLY 1MS CLOCK" (`sched.mac`): PIAPR, the APR channel's
handler, tests its tick flag first, clears it and counts TODCLK; after 50
ticks it turns the clock off, and every third 60 Hz tick turns it on again,
adding what is missing if it was slow.  No description of the hardware
survives; the simulator's device (OAP) is what these five instructions
need.  Without it (the default UTAH-10, as before) TODCLK moves in steps of
50 ms: TIME and the run times have 50 ms resolution, and the quanta are
charged in lumps.  With it the time keeping is BBN's (TIME advanced 30 010
ms in 30.003 s; run times are no longer multiples of 50).  The display
needs it: without ticks no frame is ever started.  `LDS1=1` switches it on
with the display; served ten ticks at a time (`OAPBATCH`, default 10), so
that the simulator can idle between them (a tick is then up to 9 ms late;
TODCLK and the frames come out the same).

**DPTEST** (`demo/DPTEST.MAC`, ours): one-letter commands at the terminal:
A ASNDP, C ASNDC (console 0), G STRDP (a square and its diagonal, frame
after frame, about 45 frames a second), S RDSDP, P STPDP, T TIME and RUNTM,
X writes into the displayed page while it runs (the diagonal flips at the
next frame), Q releases and halts; I, M, N, U, O start it with a frame
count, a bad map word, a list that jumps into a page the user does not have,
a user stop, and a read-only page (the driver's error paths, each with its
event and PSI).  On the system:

    @RUN <SUBSYS>DPTEST.SAV
    DPTEST (LDS-1). COMMANDS: A C G I M N U O S P W T R Q X
    * A ASNDP: PROCESS 0
    * C ASNDC: CONSOLE 0
    * G STRDP: STARTED
    * T TIME 19630 RUNTM 118
    * S EVENT 0 CONI 126216 PC 100002012 P1 200000000 SR 600000300
    * P STPDP: STOPPED
    * Q RELDP, RELDC

or assembled there (as `run.sh demo` does; with the boot and the halt it takes two minutes):

    @COPY <SUBSYS>DPTEST.MAC DPTEST.MAC
    @MACRO
    *DPTEST_DPTEST
    *^C
    @LOADER
    *DPTEST/G
    @SAVE 0 3777 DPTEST.SAV
    @RUN DPTEST.SAV

The picture is a square of side 1664 scope units (2 x 1500 octal) about the
centre of the scope, with the diagonal from its lower left to its upper
right corner, drawn green on black in `work/demo.png`.

**What running it showed about the 1971 driver** (no change to it was
needed; these are as the code is, on real hardware too):

- DSPRST, at a restart, stores AC0 and not AC1 into DSPCNT (`MOVEM
  DSPCNT` without an AC); not exercised.
- STRDP's error for a page that is not read, write and execute (STRDX3)
  leaves AC1 as the caller had it instead of the error number.
- ASNDP records the fork as FORKN, DSPKFK compares FORKX: a process only
  assigned by a fork that is then killed stays with the job until RELDP or
  logout (one started by STRDP is released); harmless, RELDP checks the job.
- `.LDS0`-`.LDS7` (running `<SUBSYS>ELTDSP.SAV`) have no JSYS slots in 1.28.
- DSPSCH scans NDP+1 entries (`HRLOI A,-NDP-2`, then AOBJP): the extra one
  is the word after the last block, DSPINI's first instruction.  In the
  search every frame makes it looks stopped and is skipped; in the "any
  process" search it would look running.  Not seen in an hour of display.

A killed fork, a logout, a second job wanting the display, a fault on a
page not in the map (PSI to the user, no BUGCHK), frame counts and user
stops all behave as the code says.

**Costs** (host CPU of the simulator, one core; UTAH-10 on its own, no
net): idle without `LDS1=1`, 3.3 % with the patched simulator and the
unpatched alike (3.1-3.7 % over alternating runs); idle with `LDS1=1`, 8 %;
a display program running (about 45 frames a second), 29 %.  With the clock
served tick by tick (`OAPBATCH=1`) the simulator never idles: about half a
core, idle or not.

Credits: DISPLA is Tomlinson's (BBN, 1971); the LDS-1 model in the simulator
(`lds1.c`, `ka10_lds1.c`: the display processor, BBN's page map, the scope
file) is aap's; BBN's 1 ms clock (`ka10_bbnclk.c`) was written for this from
1.28's own use of device 20.

## The network

1.28's NCP speaks the old host-host protocol and the old Telnet (socket 1).
Its host names are assembled into the monitor: NETAC1's tables HOSTAB
(SIXBIT names) and HOSTN (numbers), 40 hosts of 1971 from UCLA to BBNTIP,
which GTJFN of `NET:host-socket`, the EXEC and TELNET use.  `mksrc.sh` adds
the names of `src/hosts.txt` (BBNC 361, UTAH20, ELF, LINUX, UCB, NCC,
MITAI, MITML; `HOSTS=file` for another list) in the 1971 form; a host not
in the table is reached by its octal number.

At boot, 1.28's job 1 starts `<SYSTEM>NETSER.SAV` detached (swpmon.mac
RUNNET, at the entry vector's second word), and NETSER serves the network's
logins from then on.  That took one change: the NETSER that survives (1975)
begins with RESET, and 1.28's RESET (jsys.mac .RESET) begins with RFMOD and
SFMOD of the primary output, 101.  In a job without a terminal 101 is the
controlling terminal, -1, and for -1 CHKJFN (io.mac CHKJF4) waits until the
job has one (a dismiss on JOBPT): job 1's NETSER stood in its first JSYS,
and an attached copy went on at once (which is what was seen before, when
NETSER ran on DC10 line 1 instead).  Without a terminal NETSER now does
what RESET does apart from the terminal: inferior forks killed, the
interrupt system off and cleared, files closed (`src/user128.diff`,
RST128).  It sets its primary files to TTY line 0 itself (NETSER's own
REENT path), so what it and the FTP server type goes to the operator's
log (`line0.log`).  NETSER then starts the FTP server ("FTP").

## FTP

UTAH-10 runs the FTP server System C runs, BBN's FTPSRV 1.43 (Clements and
Sussman, July 1974 to May 1975, `cusps/fts*.mac`), and has the user FTP
1.22 (Clements, June 1975, `cusps/ftp.mac`); their changes for 1.28 are in
`src/ftp128.diff`, 25 places under `T128`.  They are as much an anachronism
as EXEC 1.54: the FTP of late 1971 was the protocol of RFC 172 and RFC 265,
which nothing here speaks; FTPSRV and FTP speak the later one (RFC 354 and
542), as System C, SRI-AI and the Linux host's `ncp-ftp` do.  One thing
fits: FTPSRV's own table of sites (ftstop.mac SWVECT) has an entry for host
4, Utah, so UTAH-10 gets Utah's switches of 1975: anonymous users allowed,
an account wanted at login and for files, a binary log (only if
`<SYSTEM>FTPSRV.BLOG` exists), mail for unknown users to general delivery
(`<SECRETARY>MESSAGE.TXT`, ftsmal.mac UNMLT; there is no such directory).

**How it is started.**  On the later systems SYSJOB starts NETSER and
FTPSRV in job 0; 1.28 has no SYSJOB, and job 1 runs NETSER.  So NETSER
(`src/user128.diff`, FTP128) starts `<SYSTEM>FTPSRV.SAV`, if there is one,
in a fork of its own with its capabilities once the network is up, and
again when it starts over after the IMP went down.  FTPSRV listens on
socket 3 itself and makes a fork for each connection, as on System C.

**What 1.28 lacks** and what the server and the user FTP do instead:

| | FTPSRV and FTP use it for | On 1.28 |
|---|---|---|
| RESET (its behaviour) | the start of the server and of each connection's fork | waits for a terminal in a detached job ("The network"): RST128 does the rest of RESET's work (FTSTOP) |
| CVHST (6 places, 3 in FTP) | host names in the greeting, replies, mail headers | CVH128: the name from the monitor's GETAB tables HOSTN and HOSTAB, else the number |
| GETAB LHOSTN | the local host | none in 1.28: 4 assembled in (FSSYSU's LHOSTN is assembled into the monitor) |
| GETAB HSTNAM (FTP) | the host names the user may type | the table made from HOSTN and HOSTAB (names, no system types: FTP assumes 8-bit bytes until told) |
| CNDIR with bit 0 | the password check | refused for a job that is logged in (jsys.mac CNCHK), and the server's is: GTDIR, which copies a directory's password for a wheel, and a comparison as CNDIR's |
| CHFDB of FDBCTL bit 17 | the end of a paged transfer (TYPE X) | 1.34's "ephemeral" bit is not in 1.28 and CHFDB refuses it, for a wheel too: only the temporary bit is set (the user FTP's data fork died at the first paged GET) |
| VACCT, GDACC | account validation, default account | not reached: only on a monitor whose GETAB VERNUM says 1.33 or later, and 1.28 has no VERNUM; any account is taken |
| GETAB ENTFLG | refusing users | none in 1.28: users are always taken |
| SOUT before the connection is open | the greeting | 1.28 loses a byte ("Finds on the way"): the server waits until its Telnet send connection is open |

**Logins**: as on the system, GUEST/SECRET and OPERATOR/OPERATOR, with an
account (`ACCT 1`; any number is taken); ANONYMOUS with any password, as on
System C: logged in, but the directories' protection has no anonymous bit
(ftsufk.mac CHKACC), so it finds no files.

**Transfers** between UTAH-10 and BBN-TENEX (1.28 and 1.34 file systems),
both ways, checked word for word: ASCII (TYPE A), 36-bit words (TYPE I,
BYTE 36: the user FTP's TENEX command) and pages (TYPE X, BYTE 36: PAGED,
which BBN-TENEX's FTP chooses for UTAH-10 by itself, its host table calls it
a TENEX); from the Linux host ASCII and 36-bit words.  Directory listing,
DELETE.  arpanet-zoo's tests `linux-ftp-utah-10`, `ftp-utah-10-bbn-tenex`,
`ftp-bbn-tenex-utah-10`.

**Files received** survive a halt, although the server's job never logs
out (the halt's rule above): the server closes each file when its transfer
ends, and a text file and a paged one sent to UTAH-10 were there, word for
word, after `arpa down` and `arpa up`, also with the FTP connection still
open at the halt.

**Mail** into UTAH-10 works: 1.28's CRDIR makes `<user>MESSAGE.TXT;1`
(permanent, deleted, protection 770404) for every directory, which is the
mailbox the 1975 server's MAIL and MLFL append to; SNDMSG on BBN-TENEX to
`GUEST@UTAH-10` arrives there and `TYPE MESSAGE.TXT` shows it (arpanet-zoo
`mail-bbn-tenex-utah-10`).  UTAH-10 has no programs for mail of its own;
what they would need (not done):

| Program | Needs on 1.28 |
|---|---|
| SNDMSG (May 1975) | CVHST, ESOUT, GTTYP, and the host table (LHOSTN, HSTNAM): the substitutes above |
| READMAIL (Apr 1975) | ESOUT |
| MAILER (Dec 1974, the queue) | CVHST and the host table |

The user FTP, on a terminal line:

    @FTP
    UTAH FTP User process 1.22.0
    *CONNECT BBNC
     Connection opened
     Assuming 8-bit connections.
    < BBN-TENEX FTP Server 1.43.0.0 - at WED 31-DEC-75 11:06-EST
    *LOGIN GUEST  1
    < Login completed.
    *TENEX
    *SEND <SUBSYS>UDDT.SAV
     to remote-file U10DDT.SAV
    < Store of <GUEST>U10DDT.SAV;1;P777752;A1, Image type, started.
    < Transfer completed.
    5120. bytes transferred, run time = 0. MS,
     Elapsed time = 6450. MS, Rate = 28576. Baud.

1.28's GTJFN wants a second RETURN to confirm a local file name and prints
no `[Confirm]`.

## A session

The console after `./run.sh` (the date and its confirmation are typed by
restart.do), then GUEST on a terminal line, TELNET to BBN-TENEX (System C
on the emulated ARPANET of arpanet-zoo, which 1.28's table calls BBNC):

    SYSGO1$G
    TENEX RESTARTING, WAIT... NO CHECKDSK
    NO NETSER
     BBN-TENEX 1.28, UTAH-10 EXEC 1.54 FOR TENEX 1.28
     ENTER DATE AND TIME AS MM/DD/YY HH:MM -- 12/31/72 02:56
     PLEASE RECONFIRM: SUNDAY, DECEMBER 31, 1972 2:56:00
    @LOGIN GUEST  1
     JOB 2 ON TTY10 31-DEC-72 2:56
    @SYSTAT
     TENEX UP 0:13  3 JOBS
     LOAD AV 0 0 0
     JOB TTY  USER      SUBSYS
     2   10   GUEST     EXEC
     0   DET  SYSTEM    EXEC
     1   DET  SYSTEM    EXEC
    @COPY TTY: FOO.TXT [New file]
    LINE ONE OF FOO
    LINE TWO OF FOO
    ^Z
    @DIRECTORY
       <GUEST>
     FOO.TXT;1
    @TELNET
    User Telnet 3.5 14-Jun-74.  Type HELP<cr> for help.
    #CONNECTion.to BBNC is complete.#
     BBN-TENEX 1.34.0, BBN-SYSTEM-C (KA10 EMULATOR, SA-10) EXEC 1.54
    @LOGIN GUEST  1
     JOB 1 ON TTY11 30-DEC-75 21:21

## Finds on the way

- `sys.collec` and `disk.collec` of the 1971 tape are the separate files
  run together, and hold two texts found nowhere else: STENEX of 24 Nov 71
  (the separate `stenex.mac` is of 1976), used here, and the Bryant disk
  driver of 2 Dec 71 (DSKBRY, in the manual's file list).
- System A as on the tape reproduces the Feb 1972 manual's own numbers:
  `272 IS LAST PAGE OF SWAPPABLE CODE`, the symbol table ending at 123777.
- 1.28's GET takes a sharable save only from the disk (swpmon.mac SGET:
  SSAVX1), and its SSAVE gives the file the length of its page map only;
  the boot DECtape has the EXEC as a plain save file.
- A DECtape must be mounted with write access, DTA0 too, or MOUNT fails.
- The halt does not write pages still in a working set (above).
- RESET waits for a terminal in a job that has none (jsys.mac .RESET's
  RFMOD of 101; io.mac CHKJF4): why NETSER did not serve from job 1
  ("The network").
- A SOUT to a network connection that is not yet open loses a byte: the
  output routine waits for the connection's next state change and starts
  the JSYS again (netac1.mac NETSQO, FIRSTO, WATLSN), but SOUT has already
  taken the byte from the caller's string.  The FTP server's greeting came
  as `00 UTAH ...` now and then ("FTP").
- 1.28's CRDIR makes `<user>MESSAGE.TXT;1;P770404`, permanent and deleted,
  for every new directory (jsys.mac): the mailbox of the later systems is
  there in 1971, and the 1975 FTP server's MAIL delivers into it.

## Files

    run.sh, mkmedia.sh, install.do, restart.do, boot.do, simh/*.do   running it
    mksrc.sh, mkuser.sh, mkseed.sh, seed.do                         building the seed on System C
    rebuild.sh, rebuild.do, mkmon.sh, mksav.py, cmpseed.sh, getuser.sh  rebuilding, checking
    test.sh, test.do                                                the scripted session
    demo.do, demo/DPTEST.MAC, demo/scope2png.py                     the display (LDS1=1)
    src/        utah10.diff, exec128.diff, user128.diff, ftp128.diff, LDI0.MAC, LDI1.MAC, STEN0.MAC,
                ZLAST.FAI, T128.MAC, T128.FAI, hosts.txt, lds1.diff
    media/      generated: packs, boot DECtape, the DUMPER tape
    work/       generated: src/, tape/, user/, seed/, out/, monitor/, logs
