# UTAH-10: TENEX 1.28 of 1971, configured as UTAH-10 (the configuration is chosen, see below)

TENEX 1.28 is the earliest TENEX monitor whose sources survive: BBN's
monitor of November and December 1971 (Tomlinson and Murphy), from a tape
of MIT's (`../ext/tenex/128-tenex`).  Here it is assembled and loaded from
those sources, runs on the emulated KA10 with BBN pager, has an EXEC, keeps
users and files, is on the ARPANET with the old Telnet protocol, and
rebuilds its own monitor, identical to the seed.  The herald:

     BBN-TENEX 1.28, UTAH-10 EXEC 1.54 FOR TENEX 1.28

Nothing here comes from BBN's private 1972 tape: the 1971 sources, the
later public TENEX sources of `../ext/tenex` (EXEC 1.54, NETSER, TELNET),
the IMSSS tape (`../ext/imsss`: TENDMP's source, MACRO 53A, the early FAIL,
LOADER 55(64), PA1050, UDDT), build-tenex (DLUSER's source, RUNFIL) and
files of our own, each marked as such.

## Running it

    ./run.sh install    fresh packs: refresh, bit table, users, EXEC, the programs (about 90 s);
                        ends logged in as OPERATOR at !
    ./run.sh            boot the installed packs (SYSGO1: the resident monitor loaded by simh,
                        the swappable one from the boot DECtape); the date is typed for you
    ./run.sh ... net    the same with the IMP interface (IMP 4, host 0); NETSER then runs on
                        DC10 line 1 (see "The network")
    ./run.sh eddt       fresh packs, the monitor loaded, stops in EDDT (SYSLOD$G is next)
    ./rebuild.sh        on the installed, halted UTAH-10: the monitor rebuilt on itself (3 min)
    ./test.sh           on the installed, halted UTAH-10: a scripted session of the EXEC's
                        commands, PASS/FAIL for each (3 min)
    ./mkseed.sh         on an installed, halted System C (../system-c): the seed built there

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
| DLUSER, NETSER, TELNET changes (`src/user128.diff`) | 14 places, under `T128` | ours |

Every change says why where it is made (the comments in the `.diff`
files).  The research workspace has the full list of inputs
(`wip/tenex128/PROVENANCE.md`).

## The seed and the rebuild

`../seed/utah-10` holds what the install takes: the monitor split for
booting (`tenex.sav`, resident 20-177777, loaded by simh; `tenex.swp`,
swappable 240000-272777, read by TENDMP from the boot DECtape), POSTLD's
`bugtable.img`, `monsyms.tbl`, `rlrmon.sav`, `bugstrings.txt`, and the
programs: `exec.sav` (the EXEC), `dluser.sav`, `dumper.sav`, `netser.sav`,
`telnet.sav` (438 442 bytes).

`mkseed.sh` makes all of it from source on System C (BBN 1.34, `../system-c`):
`mksrc.sh` and `mkuser.sh` put the sources and the tools on a DUMPER tape;
System C loads it into `<UTAH10>`, and RUNFIL types `MONITOR.CMD` and
`USER.CMD` at an EXEC: MACRO 53A for the monitor group (10 assemblies),
the early FAIL for the file system (one assembly) and for the 1971 DUMPER,
LOADER 55(64) for the monitor, the storage check in DDT, POSTLD, SSAVE and
two plain saves; then EXEC, DLUSER (MACRO 53A), NETSER (FAIL 12), TELNET,
loaded with LOADER 57.  About 70 seconds.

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
- NETSER (`cusps/netser.fai`, Tomlinson, to 1975): without CVHST.
- TELNET (`cusps/telnet.mac`, User Telnet 3.5 of 1972-74, the old Telnet
  protocol): it read the host table from the monitor's GETAB tables
  already; for 1.28 it reads HOSTN and HOSTAB (1.28's format) instead of
  HOSTN and HSTNAM, has no terminal types, SFMOD for STPAR, and its command
  mode puts back the terminal interrupt word it found instead of -1 (the
  STIW -5 of the EXEC, above).

## The network

1.28's NCP speaks the old host-host protocol and the old Telnet (socket 1).
Its host names are assembled into the monitor: NETAC1's tables HOSTAB
(SIXBIT names) and HOSTN (numbers), 40 hosts of 1971 from UCLA to BBNTIP,
which GTJFN of `NET:host-socket`, the EXEC and TELNET use.  `mksrc.sh` adds
the names of `src/hosts.txt` (BBNC 361, UTAH20, ELF, LINUX, UCB, NCC,
MITAI, MITML; `HOSTS=file` for another list) in the 1971 form; a host not
in the table is reached by its octal number.

At boot, 1.28's job 1 starts `<SYSTEM>NETSER.SAV` detached (swpmon.mac
RUNNET).  The NETSER that survives (1975) does not open its listening
sockets in a job without a terminal (found here: the same NETSER, attached
to a terminal with ATTACH, serves at once; started detached by hand it does
not); why was not found.  So NETSER is installed as `<SUBSYS>NETSER.SAV`
(job 1 says `NO NETSER`), and `run.sh ... net` logs in as OPERATOR on DC10
line 1 once the EXEC has the date and runs it there (`netser.log`).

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

## Files

    run.sh, mkmedia.sh, install.do, restart.do, boot.do, simh/*.do   running it
    mksrc.sh, mkuser.sh, mkseed.sh, seed.do                         building the seed on System C
    rebuild.sh, rebuild.do, mkmon.sh, mksav.py, cmpseed.sh, getuser.sh  rebuilding, checking
    test.sh, test.do                                                the scripted session
    src/        utah10.diff, exec128.diff, user128.diff, LDI0.MAC, LDI1.MAC, STEN0.MAC,
                ZLAST.FAI, T128.MAC, T128.FAI, hosts.txt
    media/      generated: packs, boot DECtape, the DUMPER tape
    work/       generated: src/, tape/, user/, seed/, out/, monitor/, logs
