# System C: a userland of its own vintage, without the 1972 BBN tape

Task: give BBN TENEX 1.34 "System C" (findings/16) a userland that does not
depend on BBN's June 1972 subsystems tape (`bbn-tenex/files/subsys`), from the
other collections: Lars Brinkhoff's builds (`build-tenex`), the IMSSS 1.31
binaries (`imsss/files`), and sources (`tenex/154-exec`, `tenex/cusps`).
State 26 Nov 2026.  **E** = done and seen on System C, **I** = inference.
All runs in the sandbox copy `/var/tmp/tenex-pub/sysc` (PORTOFFSET 40);
scratch, tapes and logs in `/var/tmp/tenex-ausr/`.  Results, scripts and
exact commands: `fable-run/sysc/userland/` (README there).

## Result

* **Runs as is (E):** EXEC 1.51, TECO, MACRO 50, LOADER 57, CCL, RUNFIL,
  DUMPER, DLUSER (build-tenex); MACRO 53A, MACRO 50, LOADER 13, LINK-10,
  UDDT, SDDT, IDDT, SRCCOM, RUNOFF V7, SOS, PIP, CREF, TECO 1.29.03, SNDMSG,
  READMAIL, DELVER, COPYM, FILES (IMSSS); our FAIL 12.  IMSSS PA1050 20
  runs the 10/50 programs but dies at the first rubout (IMSSS-only JSYS
  DELCH).  Not usable: IMSSS TNXFAIL (PSTIN), EDIR (SAIL segment missing),
  IMSSS CHECKDSK (not tried, see below).
* **Built on System C from source (E):** EXEC 1.54, PA1050 133, SYSJOB,
  NETSER, TELNET, FTP, SNDMSG, READMAIL, MAILER, STENEX.UNV; all with
  MACRO 53A (IMSSS `xmacro.sav.1`) + LOADER 57 (build-tenex), NETSER with
  FAIL 12.  Every JSYS they use is in the 1.34 monitor, except CSYNO and
  GFRKS in EXEC 1.54, which EXEC 1.51 has too.
* **Tape-free install (E):** `run-c2.sh full2` installs from scratch in
  under 2 minutes, unattended, ending at `!`: EXEC 1.54 as the system EXEC,
  37 files in `<SYSTEM>`/`<SUBSYS>`, none from the 1972 tape.  After
  `restart`, job 0's SYSJOB runs NETSER and MAILER; `test-c2.sh` exercises
  every program (results in section 5).
* **Missing:** CHECKDSK for this disk, a SAIL runtime, a line printer for
  DUMPER's listing, a real host table, and the network itself (no IMP).

## 1. The 1.34 JSYS set

Read from the dispatch table at 1000–1777 of the resident monitor
`boot-c/tenex.sav` (`LJD` in `PROLOG.MAC:1275`; entries different from the
UJSYS default; script `/var/tmp/tenex-ausr/js134.py`, list `impl134.txt`):
**205 JSYSes** (1.29 B: 171).  New against 1.29: 164 GFRKH, 165 RFRKH, 246
STO, 305 GTDAL, 306 WAIT, 307 HSYS, 310 USRIO, 311 PEEK, 312 MSFRK, **313
ESOUT**, 314 SPLFK, 315 ADVIZ, **316 JOBTM**, 317 DELNF, **320 SWTCH**,
321–323 TFORK RTFRK UTFRK, 324 SCTTY, 325–335 (CFGRP OPRFN CGRP VACCT GDACC
ATGRP GACTJ GPSGN GFACC), 336 SETER, 750–753 SNDIM RCVIM ASNSQ RELSQ, 757
RELIQ, 766 DBGIM, 774 DSKCV.  Gone: 72 CSYNO, 75 PSIN.  Still absent: 33
CPRTF, 166 GFRKS, and the whole SUMEX/IMSSS 600–677 group (**611 PSTIN**,
612 RAND, 614 PTINF, 615 GTINF, **625 DELCH**, 630 IIT, 634 GTBLT ...).
The scan of findings/09 redone against this set: `/var/tmp/tenex-ausr/later134.txt`
(every save file of imsss, build-tenex, foonex; "notC" = JSYSes not in 1.34).

## 2. Binaries tried as they are

Tested on the installed System C as GUEST (unprivileged) unless noted,
after loading them by DUMPER magtape; 10/50 programs with PA1050 from
`<SUBSYS>`.  "Task" is what was done.

| Program | Binary (collection) | Runs? | Evidence (E) |
|---|---|---|---|
| EXEC 1.51 | `build-tenex/install/system/exec.sav` | yes | findings/16; the install still uses it for the mini-exec start |
| TECO 1.29 | `build-tenex/install/subsys/teco.sav` | yes | `;Y A.TXT`, search, insert, `;U`, `;H`: file changed. Banner says `TECO 1.29 16-NOV-1858` (its date word is 0: cosmetic) |
| TECO 1.29.03 | `imsss/files/subsys/teco.sav.2` | starts | `TECO 1.29.03  3-MAY-74`, `*` |
| MACRO 53A(1152) | `imsss/files/subsys/xmacro.sav.1` | yes | `HELLO,HELLO_HELLO` NO ERRORS; listing; `/C` for CREF; the monitor-build assembler |
| MACRO 50 | `build-tenex/install/subsys/macro.sav`; `imsss/files/subsys/macro.sav.2` | yes | both `NO ERRORS DETECTED` on HELLO |
| LOADER 57 | `build-tenex/install/subsys/loader.sav` | yes | `HELLO$` → EXIT, `START` prints; loaded EXEC 1.54, PA1050, all of section 3.  Its PTINF/GTINF (SUMEX) are only on the CCL entry (`loader.mac:418-428`), not reached from the EXEC |
| LOADER (IMSSS) | `imsss/files/subsys/loader.sav.13` | yes | HELLO loads and runs (GTINF on the same CCL path) |
| LINK-10 | `imsss/files/subsys/link10.sav.4` | yes, small | `HELLO/G`, `START`.  Big programs not tried (findings/13: the KA LINK lost its place on the monitor) |
| PA1050 20 (IMSSS, 1979) | `imsss/files/subsys/pa1050.sav.20` | partly | runs MACRO, LOADER, PIP, RUNOFF; **a rubout typed to any 10/50 program: `? ILLEGAL INSTRUCTION 104000000625 AT USER 705220`** (DELCH, IMSSS display JSYS, `IFN DELCHJ` in `imsss pat.mac.10:277`).  Replaced by our PA1050 133 |
| UDDT | `imsss/files/subsys/uddt.sav.8` | yes | `MERGE UDDT.SAV`, `DDT`, `142$B 140$G` → `$1B>>142/ AOS 145`, `$P`; through EXEC 1.54's DDT command with symbols: `$1B>>HELLO&START+2/` |
| SDDT, IDDT | `imsss sddt.sav.7`, `iddt.sav.1` | start | no further test |
| SRCCOM | `imsss/files/subsys/srccom.sav.1` | yes | `TENEX SRCCOM.`, dialogue (COMPARE FILE / WITH FILE / MARKED LISTING TO FILE / CHANGED PAGES ONLY? / DIFFERENCES TO FILE): `PAGES WITH CHANGES ARE: 1`, marked lines |
| RUNOFF V 7 | `imsss/files/subsys/runoff.sav.2` (10/50) | yes | `.RNO` → justified `.DOC` (an old RUNOFF: lower case, no `.TITLE`) |
| SOS | `imsss/files/subsys/sos.sav.5` | yes | `TENEX SOS 7-JUN-74`; `P`, `I250`, `E`: line-numbered file written |
| PIP 33B | `imsss/files/subsys/pip.sav.1` (10/50) | yes | `TTY:_A.TXT`, `C.TXT_B.TXT`, `TTY:_DSK:*.TXT/L` (directory listing) |
| CREF | `imsss/files/subsys/cref.sav.2` | yes | `TTY:_HELLO` from MACRO 53A's `.CRF`: listing + cross reference |
| FAIL 12 | `fable-run/fail/fail12.sav` (findings/14) | yes | HELLOF assembles (FAIL has the JSYS names built in; `SEARCH STENEX` → `NO SUCH UNIVERSAL TABLE`, harmless), LOADER, prints; NETSER (section 3) |
| FAIL 10(5) | `imsss/files/subsys/tnxfail.sav.7` | **no** | `ILLEG INST 104000000611 AT 12360 - JSYS ERROR: Unassigned JSYS executed` (PSTIN, command line; findings/14: the RPG entry avoids it) |
| SNDMSG (IMSSS) | `imsss/files/subsys/sndmsg.sav.8` | yes, local | To/cc/Subject/Message, ^Z, `OPERATOR -- ok`; its PSTIN/DELCH were not reached |
| READMAIL | `imsss/files/subsys/readmail.sav.3` | yes | prints the message in `<OPERATOR>MESSAGE.TXT` |
| MAILBOX | `imsss/files/subsys/mailbox.sav.3` | starts | a NIC-ident matcher, not a mail program |
| DELVER, COPYM, FILES | `imsss delver.sav.2`, `copym.sav.1`, `files.sav.2` | start | `Delete oldest?`, `FILE NAMES FROM FILE:`, `FILES version 4, Feb 8,77` with its command list |
| EDIR | `imsss/files/subsys/edir.sav.2` | **no** | `SAIL segment loading error on segment: <SAIL>T-7-HGHSG8.SAV` (no SAIL runtime segment in the archive) |
| DUMPER (MINI-DUMPER 13 APRIL 71) | `build-tenex/install/subsys/dumper.sav` | yes | LOAD from a 7-track `mktape.sh` tape (all installs and source transfers here); DUMP to 7- and 9-track (read back with `mini-dumper -t`); then hangs at `[LPT: Busy-` (^C) |
| DUMPER (IMSSS 13 APR 79) | `imsss/files/subsys/dumper.sav.3` | starts | uses PSTIN; not exercised |
| CCL, RUNFIL | `build-tenex/install/subsys/ccl.sav`, `runfil.sav` | start | `.` and `COMMANDS FROM FILE:` |
| CHECKDSK | `imsss/files/system/checkdsk.sav.11` | not run | PSTIN, GTBLT; and it checks a disk by its own geometry constants: on the 5-pack Telefile layout with swap bands inside every pack (findings/16 §3.2) it could damage the bit table.  Job 0 would run it at every start as `<SYSTEM>CHECKDISK.SAV` |
| EXEC (IMSSS), SEXEC, BATCON ... | `imsss/files/system` | – | ≥ 7 absent JSYSes each (later134.txt) |

No TELNET, FTP, NETSER, NETSTAT or MAILER binary exists outside the 1972 tape
(none in imsss, build-tenex), so the network programs had to be built.

## 3. Built from source on System C

All transfers by DUMPER magtape (`mktape.sh`; sources CR LF), all
assemblies as GUEST under EXEC 1.51 and then 1.54, all results carried out
by `DUMPER` D (section 6 of the README).  Programs that print "RUN ONCE
BEFORE SAVING" were `START`ed (they SEVEC) before `SSAVE`.

| Program | Source | Tools | Result (E) |
|---|---|---|---|
| STENEX.UNV/.REL | `tenex/134-tenex/STENEX.MAC` (`<SUBSYS>STENEX.MAC;55` 16-Jun-75) between `UNIVERSAL STENEX` and `END` | MACRO 53A | NO ERRORS; put in `<SUBSYS>` so `SEARCH STENEX` finds `SYS:STENEX.UNV` (E: GUEST's MACRO found it) |
| **EXEC 1.54** | `tenex/154-exec` (Plummer, `XDEF.MAC;13` 6-Oct-75) | MACRO 53A, LOADER 57 | see 3.1 |
| PA1050 133 | `build-tenex/install/sources/pat.mac` (= `cusps/pat.mac.10`, SUMEX/PARC/BBN merge, Crossland 9-May-75), `KI10==0` | MACRO 53A, LOADER 57 | `PAT_PAT` NO ERRORS; `/S/B/1H/700000H`, `PAT$`, `START`, `MAKEPF$G` → `SAVED VERSION 133`; 75 JSYSes, all in 1.34 (it uses JOBTM and SWTCH, new in 1.34).  MACRO 53A, LOADER, LINK-10, PIP, RUNOFF run under it; **rubout works** (`HELXX\X\XLO_HELLO` → NO ERRORS) |
| SYSJOB | `tenex/cusps/sysjob.mac` (Murphy 19 Apr 72, Clements 1973, SUMEX Dec 74–Apr 75) | MACRO 53A, LOADER 57 | started by job 0 as `<SYSTEM>SYSJOB.SAV`: line 0 says `SYSJOB STARTED AT ...`, `RUN <SYSTEM>NETSER`, `RUN <SUBSYS>MAILER`; `STATUS` (through `<SYSTEM>SYSJOB.COMMANDS`): `0 NETSER IO WAIT AT 3736`, `1 MAILER IO WAIT AT 2214`; SYSTAT: `0 DET SYSTEM SYSJOB` |
| NETSER | `tenex/cusps/netser.fai` + `fable-run/fail/stallmx.fai` | FAIL 12, LOADER 57 | `PROGRAM BREAK 016103'`, no errors (as on 1.29), `NETSER 10K CORE`; `SAVE 20 17777`.  Waits in its IMP-dead loop (PC 3735 = DISMS 10 s, after label IMPDED) |
| TELNET | `tenex/cusps/telnet.mac` (`User Telnet 3.5 14-Jun-74`, Dodds) | MACRO 53A, LOADER 57 | starts, command parser and `?` list; `connection.to ?` lists the host table; `connection.to BBN-TENEXB` → `is incomplete, because host is rejecting.` (no IMP) |
| FTP | `tenex/cusps/ftp.mac` (1.22.0, Clements 24-Jun-75) | MACRO 53A, LOADER 57 | `BBN-TENEX FTP User process 1.22.0`, HELP; `CO BBN-TENEXB` → `Can't connect to server because  host is disconnected` |
| SNDMSG | `tenex/cusps/sndmsg.mac` (Hedberg 20-May-75), `SUMEX=0` | MACRO 53A, LOADER 57 | with SUMEX=1 (as found): `DELCH UNASSIGNED` (Datamedia code); with 0: NO ERRORS; GUEST → OPERATOR `OPERATOR -- ok` |
| READMAIL | `tenex/cusps/readmail.mac` (Cower 12-Apr-75) | MACRO 53A, LOADER 57 | OPERATOR reads GUEST's message |
| MAILER | `tenex/cusps/mailer.mac` (Sussman 23-Dec-74) | MACRO 53A, LOADER 57 | runs under SYSJOB, sleeping (PC 2213 DISMS); nothing to deliver without a network |
| CHECKD | `tenex/cusps/checkd.mac` (Murphy/Wallace 1972, Lieb 30-May-75) | MACRO 53A | **not built**: 201 errors, it needs the disk constants `HITRK LOTRK NPACKS NPGTK NSECPG NSECTK NTKUN` from the monitor's parameters, and its track loop (`checkd.mac:486-497`) knows nothing of 1.34's swap band in each pack (`DSKPAK.MAC:245-280`) |

JSYS check of the built images (same scan): EXEC 1.54 137 JSYSes, not in
1.34: 72 CSYNO, 166 GFRKS (as 1.51); TELNET 70, FTP 55, NETSER 59, SYSJOB
53, PA1050 75, MAILER 61, READMAIL 41: none missing.

### 3.1 EXEC 1.54

`tenex/154-exec` has no build file.  Order from `XMAIN.MAC:230` ("LOADING:
/S XPRIV (MUST BE FIRST), XEC, XSUBRS") and the `END EXEC` in `X5CMD.MAC:178`;
1.54 has no XLIST module (1.51's `makeexec.old` had one).  Only change:
every module starts with `.DIRECTIVE XSRCVN %Xn` / `%Xn==%Xn`, which MACRO
53A does not know (findings/13); both lines commented out
(`userland/patches/exec154-macro53.diff`, `src/patch154.py`).  Sources also
needed CR LF (they are LF only in the archive).

    *STENEX_USTHDR.MAC,STENEX.MAC,STEND.MAC     NO ERRORS
    *XDEF_XDEF                                  NO ERRORS
    *XEC_XMAIN,X1CMD,X2CMD,X3CMD,X4CMD,X5CMD    NO ERRORS DETECTED, PROGRAM BREAK IS 027443, 21K CORE
    *XSUBRS_XSUBRS                              NO ERRORS, 005267
    *XPRIV_XPRIV                                NO ERRORS, 002640, ABSOLUTE BREAK IS 003000
    LOADER */SXPRIV,XEC,XSUBRS  */U (none)  *$  EXEC 20K CORE, 282 WORDS FREE
    @START
     BBN-TENEX 1.34.0, BBN-SYSTEM-C (KA10 EMULATOR) EXEC 1.54

The first START saves the EXEC itself as `EXEC.SAV;15400` in the connected
directory (`XMAIN.MAC:470-512`: moves the symbol pointer into a code page,
SSAVE pages 3–77, version = 100 × 154).  Seen working, as inferior EXEC and
then as `<SYSTEM>EXEC.SAV` for every login: LOGIN (`PREVIOUS LOGIN:`),
VERSION, SYSTAT, DSKSTAT, DAYTIME, DIR, DELETE/EXPUNGE, TYPE, COPY, RENAME,
GET/MERGE/START/SSAVE/SAVE, RUN, DDT, the `<SUBSYS>` program names,
`[YOU HAVE NEW MAIL]`.  Differences from 1.51 to know: `ENABLE` needs the
password on the line (`ENABLE OPERATOR`; plain ENABLE says `PASSWORD
REQUIRED`); in an inferior EXEC LOGOUT says `[INFERIOR EXEC]` (QUIT).

Two problems, not looked into:

* Started by the mini-exec on a fresh disk (no `<SYSTEM>EXEC.SAV` yet, no
  one logged in), 1.54 prints `@` and stops at once: `INTERRUPT AT 35421`
  (the `CIS` in ILIPSI, `XSUBRS.MAC:2964`, so an illegal-instruction trap
  during start-up) (E).  Hence the install starts EXEC 1.51 from the boot
  DECtape and makes 1.54 the system EXEC by RENAME afterwards.  After that,
  1.54 started by ^C before login works (E).
* Once, a long typed-ahead `DELETE a,b,c,...` line (wrapping at 72
  columns) went wrong at the third name (`:EDIRSAV`, then `ILLEG
  INSTRUCTION TRAP IN EXEC PC 7701 ... STDEV: No such device`); the same
  command with two names worked (E, cause I: type-ahead of the wrapped line).

## 4. Network programs

1.34's conventions (E, from the source and on the system):

* Job 0 (`JOBZRO.MAC` RUNDD) runs `<SYSTEM>CHECKDISK.SAV` (waits for it),
  then `<SYSTEM>SYSJOB.SAV` for ever (`NO SYSJOB` on line 0 if missing).
  SYSJOB reads `<SYSTEM>SYSJOB.RUN` (commands RUN KILL RESUME FREEZE STATUS
  ATTIME FILSTAT RESTART RELOAD), later commands from
  `<SYSTEM>SYSJOB.COMMANDS` (polled every 15 s, deleted after use).
  `tenex/example-system-files/sysjob.run` has `RUN <SYSTEM>NETSER` and
  `RUN <SUBSYS>MAILER` among others; ours has just these two.
* `SYSINI.MAC:169-262` (SPECJB): `<SYSTEM>AUTOJOBS.RUN` lists programs that
  each get a job of their own on the CTY line, started at EXEC entry +2
  (EXEC 1.54's AUTOST); the boot says `NO AUTOJOBS FILE`.  Not used.
* Host names: the monitor reads `HOST-NAME/DESCRIPTOR-FILE.TXT` at start-up
  (`HOSTS.MAC:49-260`, HSTINI; also OPRFN HSTINI), lines `octal-host,NAME,flags`
  (SERVER USER NICKNAME TENEX ITS DEC TIP MTIP ELF ANTS MULTICS NEW).  No
  such file exists in the archive; without it TELNET and FTP know no names.
  Stand-in `userland/src/hosts.txt`: 361 BBN-TENEX (this system, host 241 =
  IMP 49 host 3, `LHOSTN 361`), nicknames BBN-SYSTEM-C and BBNC, 105
  BBN-TENEXA and 205 BBN-TENEXB (the 1.29 systems' addresses in the
  emulated net).  Installed as `<SYSTEM>HOST-NAME/DESCRIPTOR-FILE.TXT`
  (RENAME with `^V/`; E: TELNET's `connection.to ?` lists exactly these).

What runs now (E): SYSJOB → NETSER (sleeping in its "IMP dead" loop, 10 s
DISMS, waiting for SYSGT NETRDY < 0) and MAILER (sleeping); TELNET and FTP
start, parse, find hosts, and report the connection failure.

To try once an IMP exists (I): System C must be host 3 on IMP 49 (or change
`LHOSTN`); `run-c2.sh restart net` writes `simh/net-c.do` (UDP link to
localhost 23051/23052+PORTOFFSET), but `imp.sh` runs IMP 5 for the 1.29
systems, so an IMP 49 image (or a C with the address of a free IMP 5 port)
is needed.  Put the real addresses into the host file (and `OPRFN` HSTINI
or reboot).  Then: line 0 should log `NETWORK ON`; SYSJOB STATUS should show
NETSER no longer in DISMS at 3735; from another host `telnet` to 361 (old
TELNET socket 1, new TELNET socket 23: check NLOGER's `ATPTY` with B2 of
the JFN set, the "new style NVT", on 1.34); from C, `TELNET` `connection.to
BBN-TENEXB`, `FTP` `CO BBN-TENEXB`, `LOGIN`, `GET`; `SNDMSG user@host`
(queues for MAILER) and watch MAILER deliver; BBN's IMPDV patch of 20 Apr 76
(findings/16 §3.5) is not applied.

## 5. The tape-free install set and its test

Source → name on the system (`subsys-c2.list`; boot DECtape
`media/sysc2-syslod.dta` + DUMPER magtape `media/subsys-c2.tap`, both made by
`mksubsys-c.sh`).  Nothing comes from `bbn-tenex/files/subsys`.

| On the system | From |
|---|---|
| `<SYSTEM>EXEC.SAV;15400` | built: EXEC 1.54 (`userland/bin/exec154.sav`) |
| `<SYSTEM>EXEC.SAV;1`, `DLUSER.SAV`, `<SUBSYS>DUMPER.SAV` | build-tenex (Lars Brinkhoff's builds; boot DECtape) |
| `<SYSTEM>ERROR.MNEMONICS` | `imsss/files/system/error.mnemonics.1` |
| `<SYSTEM>BUGTABLE.BBN-SYSTEM-C;13400` | the monitor build (`sysc/monitor`) |
| `<SYSTEM>SYSJOB.SAV`, `NETSER.SAV`; `SYSJOB.RUN`, `HOST-NAME/DESCRIPTOR-FILE.TXT` | built; text files of `userland/src` |
| `<SUBSYS>PA1050 TELNET FTP SNDMSG READMAIL MAILER .SAV`, `STENEX.UNV/.REL` | built on System C |
| `<SUBSYS>FAIL.SAV` | FAIL 12, built on 1.29 (findings/14) |
| `<SUBSYS>TECO LOADER RUNFIL CCL .SAV`, `MACRO50.SAV`, `JOBDAT.REL` | build-tenex |
| `<SUBSYS>MACRO.SAV` (53A), `LINK10 UDDT SDDT IDDT SRCCOM RUNOFF SOS PIP CREF DELVER COPYM FILES .SAV` | imsss/files/subsys |

Files: `fable-run/sysc/userland/mksubsys-c.sh` (works with `../install` or
`../bbn-tenex/install`; collections from `..` or `$TENEX`), `run-c2.sh`
(copy of `run-c.sh`: mode `full2`, boot tape `media/sysc2-syslod.dta`),
`install-c2-full.do` (= `install-c-full.do` with `simh/subsys-c2.do`, which
mksubsys-c.sh writes, in place of `subsys-c.do`), `test-c2.sh`.  The existing
files are unchanged; the old install still works.

**Test (E):** in the sandbox, `./mksubsys-c.sh; PORTOFFSET=40 ./run-c2.sh
full2` from empty disks: refresh, DLUSER, EXEC 1.51, setup-c.do, DUMPER load
of 33 files, the two RENAMEs, DAYTIME, `!` — unattended, under 2 minutes
(log `/var/tmp/tenex-ausr/full2-install.log`).  `HALT TENEX`, then
`test-c2.sh` (boot with `restart`, all as GUEST except READMAIL and SYSJOB):

    PASS TECO            (writes HELLO.MAC)
    PASS MACRO           (MACRO 53A, SEARCH STENEX from SYS:, /C)
    PASS LOADER+START    (LOADER 57; SSAVE; CREF listing made)
    PASS UDDT            (EXEC DDT command, $B/$G/$P with symbols)
    PASS FAIL            (FAIL 12 source made with TECO, loaded, run)
    PASS LINK10          (HELLO/G, START)
    PASS SOS             (after PIP copy; insert line 350)
    PASS SRCCOM          (PAGES WITH CHANGES ARE: 1)
    PASS RUNOFF
    PASS SNDMSG          (GUEST -> OPERATOR)
    PASS TELNET+HOSTS    (host table from HOST-NAME/DESCRIPTOR-FILE.TXT)
    PASS FTP             (host is disconnected: no IMP)
    PASS READMAIL        (as OPERATOR)
    PASS SYSJOB+NETSER+MAILER   (SYSJOB STATUS on line 0)
    PASS EXEC-1.54
    PASS HALT            (QUIT, H, .: HALT TENEX)

Logs: `/var/tmp/tenex-ausr/test-c2c-console.log`, `test-c2c-line0.log`.
(The first two runs of the test failed on the test script itself: RUNOFF
wants its answers as lines, TELNET's `con` is ambiguous; fixed.)

Install pitfall met: simh arms all `expect` strings of all do-files at
once; a rule `"[New fil"` (meant for a wrapped `[New file]`) fired on
setup-c.do's first COPY and the RENAME later waited for ever; every expect
string must be unique over the whole install.

## 6. What is missing

* **CHECKDSK**: no binary that knows this disk; `cusps/checkd.mac` needs
  parameters and swap-band handling (section 3).  The system runs without it
  (`NO CHECKDISK`), as before.
* **SAIL runtime** (`<SAIL>T-7-HGHSG8.SAV` and friends) and so EDIR, and
  the SUMEX SAIL 29 compiler (PTINF/GTINF) were not tried; no BCPL runtime.
* LPT: DUMPER's listing still hangs on the spooled printer.
* A host table of 1975 (the stand-in has only our own systems).
* BBN's own 1.34-era binaries of SYSJOB, NETSER, TELNET, FTP (we have the
  1974-75 SUMEX/BBN sources, assembled with DEC MACRO 53A instead of BBN's
  MACRO with XSRCVN).
* Not tried: IMSSS LISP/BASIC/F40/SNOBOL, MDDT (`imsss system/mddt62.sav`),
  `cusps/ddt10x.mac` (an own DDT build; IMSSS UDDT serves), the IMSSS
  DUMPER's tape side, LINK-10 on large programs, EXEC 1.54's
  mini-exec start problem (3.1).
* The network itself (section 4).
