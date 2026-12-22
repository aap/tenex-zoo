# The System C userland

What an install (`../system-c/run.sh install`) puts into `<SYSTEM>`,
`<SUBSYS>` and `<LISP>`, where each file comes from, and how System C rebuilds the
files of its own making from source, on itself.

## What is in it, and where it comes from

`mktape.sh` writes the DUMPER tape `install.do` loads (its `.list` names the
origin of every file); `../system-c/mkmedia.sh` writes the boot DECtape.
Nothing comes from BBN's 1972 subsystems tape.  Three origins:

**1. Built on System C from source** (`../seed/userland`; `rebuild.sh`
makes them again).  Sources from `ext/tenex`; tools MACRO 53A (IMSSS), LOADER
57 (build-tenex), FAIL 12.

| File | On the system | Source |
|---|---|---|
| `exec154.sav` | `<SYSTEM>EXEC.SAV;15400` | EXEC 1.54, `154-exec` (Plummer, `XDEF.MAC;13` 6 Oct 1975) |
| `sysjob.sav` | `<SYSTEM>SYSJOB.SAV` | `cusps/sysjob.mac` (Murphy 1972, Clements 1973, SUMEX to Apr 1975); job 0 runs it, it runs what `SYSJOB.RUN` says |
| `netser.sav` | `<SYSTEM>NETSER.SAV` | `cusps/netser.fai` (Tomlinson, edits to Jun 1975) with `cusps/stallm.fai` |
| `telnet.sav` | `<SUBSYS>TELNET.SAV` | `cusps/telnet.mac`, User Telnet 3.5 14-Jun-74 |
| `ftp.sav` | `<SUBSYS>FTP.SAV` | `cusps/ftp.mac`, FTP 1.22.0 (Clements, Jun 1975) |
| `sndmsg.sav`, `readmail.sav`, `mailer.sav` | `<SUBSYS>` | `cusps/sndmsg.mac` (May 1975), `readmail.mac` (Apr 1975), `mailer.mac` (network mail daemon, Dec 1974) |
| `ftpsrv.sav` | `<SYSTEM>FTPSRV.SAV` | FTP server 1.43: `cusps/ftspar.mac`, `ftstop.mac`, `ftsufk.mac`, `ftscom.mac`, `ftsmal.mac` (Clements and Sussman, BBN, Jul 1974 to May 1975; one SUMEX edit of Jul 1975), built as `cusps/ftpsrv.runfil` says.  Serves FTP and network mail (MAIL); SYSJOB starts it |
| `pa1050.sav` | `<SUBSYS>PA1050.SAV` | PA1050 133, `cusps/pat.mac.10` (= `build-tenex/install/sources/pat.mac`, May 1975) |
| `stenex.unv`, `stenex.rel` | `<SUBSYS>` | `134-tenex/STENEX.MAC` (16 Jun 1975) as `UNIVERSAL STENEX`, for `SEARCH STENEX` |
| `lispboot.sav` | `<LISP>BOOT.SAV` | `other/lisp/unknown/boot.mac` (`<LISP>BOOT.MAC;7`, Lewis, 5 Jul 1974), INTERLISP's bootstrap (see INTERLISP below) |
| `fail12.sav` | `<SUBSYS>FAIL.SAV` | FAIL 12, `cusps/fail.fai` (REG 12/27/76).  First made on BBN TENEX 1.29 in the research workspace, from Lars Brinkhoff's FAIL 10(7) binary with one word patched, via FAIL 10; rebuilt here by itself |

Text files of our own: `hosts.txt` (a stand-in host table: the systems of
the emulated net; becomes `<SYSTEM>HOST-NAME/DESCRIPTOR-FILE.TXT`, which the
1.33 and 1.34 monitors read at start-up), `sysjob.run` (`RUN <SYSTEM>NETSER`,
`RUN <SYSTEM>FTPSRV`, `RUN <SUBSYS>MAILER`).  The host table does not try to be
one moment of the ARPANET; it gives each system the address it is remembered
by: BBN-TENEX 241 (361 octal, System C in 1975; also BBN-SYSTEM-C and BBNC),
SRI-AI 66 (102), BBN-TENEXD 114 (162), and BBN's two systems of 1972 on
IMP 5, BBN-TENEXA 69 (105) and BBN-TENEXB 133 (205), which moved to 197 and
49 in December 1974 (RFC 667).  Only System C and SRI-AI are on the emulated
net so far.
Every entry carries the NEW flag, also the two 1972 systems.  NEW is not
about Telnet: it marks a host whose NCP knows the newer control commands
(HOSTS.MAC, the NWPBT bit).  When the IMP sends an interface reset, the
monitor declares every host without the flag dead and kills its connections
(IMPDV.MAC, IMPE10 and HSTDED); with entries lacking it, connections
between System C and SRI-AI failed here (`host is disconnected`, `RFNM
OVERDUE`).  That reading of the code fits the symptom but has not been traced.

FTPSRV runs in job 0 under SYSJOB, next to NETSER: it needs WHEEL to
listen on the absolute socket 3 and does EPCAP for all its capabilities
(`ftstop.mac` GO), and SYSJOB's forks get the job's capabilities.  It is
saved without page 770 (`SSAVE 0 677`), because DDT there makes it a
debugging server on socket 1003.  Its site switches (`ftstop.mac` SWVECT)
have entries for exactly these two hosts: on System C it logs through EFACT
into the system's FACT file and would keep mail statistics in an existing
`<SYSTEM>MAIL.BLOG` (there is none), on SRI-AI it keeps the text log
`<SYSTEM>FTPSRV.LOG`.

**2. Lars Brinkhoff's build-tenex binaries** (`ext/build-tenex/install`,
built for SUMEX-AIM TENEX 1.31): `<SUBSYS>` TECO, LOADER (LOADER 57),
JOBDAT.REL, RUNFIL, CCL, MACRO50 (MACRO 50); on the boot DECtape EXEC 1.51
(the mini-exec's EXEC: 1.54 does not start from it on a fresh disk), DLUSER,
DUMPER.

**3. The IMSSS TENEX 1.31 tape** (`ext/imsss/files`), binaries that run
unchanged on 1.34: `<SUBSYS>MACRO.SAV` (MACRO 53A(1152), `xmacro.sav.1`),
LINK10, UDDT, SDDT, IDDT, SRCCOM, RUNOFF, SOS, PIP, CREF, DELVER, COPYM,
FILES, `<SUBSYS>LISP.SAV` (`lisp.sav.5`, INTERLISP-10 of 21 Jan 1976);
`<SYSTEM>ERROR.MNEMONICS` (boot DECtape).  The rebuild also uses
`fload.sav.1`, whose version word says LOADER 55(64) (see FAIL below); it is
not installed.

## More programs: `stuffed/`

`stuffed/` is the effort to make System C a full installation of its time:
more programs, each built from source on 1.34 over the simulated ARPANET
(arpanet-zoo's `tools/tenex-build`) and checked by a scripted session.
`stuffed/PLAYBOOK.md` (how one program is done), `stuffed/WORKLIST.md`
(what there is to do, in order), `stuffed/progs/` (the programs: recipe,
edits, check, notes), `stuffed/MANIFEST` (what is installed, under which
name); the inventory of the collections is `../doc/userland-inventory.md`,
what is in the stuffed system and what is not `../doc/stuffed-tenex-plan.md`.

### Installing it

    STUFFED=1 system-c/run.sh install     (from the top directory)

installs System C as above and then the stuffed userland: `mkmedia.sh`
makes the directories `<SYSSUP>`, `<EMACS>` and `<DOC>` (DLUSER's user
list) and the tape `media/stuffed.tap` (`stuffed/tools/stuffed mktape`:
every line of `MANIFEST` that names a place on the system, from
`../seed/userland-stuffed/`, plus a text per program in `<DOC>` and the
index `<DOC>STUFFED.INDEX`); `stuffed/install.do` loads it with DUMPER after
this userland's tape.  No network is needed.  A program that takes the
place of an installed binary (RUNFIL, CCL, SOS, TECO) is version 2 of its
name: the binary stays as version 1.  The stuffed system needs a simulator
with `../lib/simh-patches` (`../setup.sh` applies it; arpanet-zoo's has it):
TENEX BASIC's compiled programs and EMACS stop without it.

`../seed/userland-stuffed/PROGRAM/` holds the installed products, as
`stuffed/tools/stuffed collect` took them from the builds.  They are made
again from source, over a worker network of arpanet-zoo, by

    cd stuffed; eval $(tools/stuffed rt env N); tools/stuffed rt up N
    tools/stuffed build-all          every program of MANIFEST (progs/PROG/steps: EMACS's several steps)
    tools/stuffed verify-all         build-all, then each installed product against the seed
    tools/stuffed collect            take the new builds as the seed

and on a network whose BBN-TENEX was installed with `STUFFED=1`,
`tools/stuffed test-installed` runs each program's check against the
installed copy (`RUN <SUBSYS>NAME.SAV` for the product's name; files of the
build a check reads, a `.REL` to look at, are sent along).

### Result (22 December 2026)

* **build-all**: every program of MANIFEST (54, the 7 not installed
  included) built on two worker networks in 40 minutes (1780 s and 2388 s;
  70 minutes of builds), all ok; EMACS's steps take 433 s, TENEX BASIC's
  227 s, ITS TECO's 195 s, a small MACRO program 50-60 s (mostly the
  transfers).
* **verify-all** of the 47 installed programs on one worker: 62 minutes.
  46 of the 57 installed files came out identical to the seed; 11 differ
  in one word each: nine small programs at location 1031 (past the
  program, a word LOADER leaves that changes with the time of the load),
  SOS at 3424 (the date its START writes before the save) and EMACS.SAV
  (one word of the dump: its time).
* **The install**: `STUFFED=1 system-c/run.sh install` 70 s; through
  arpanet-zoo's cage (a scratch copy with the setting, see
  `../doc/stuffed-tenex-plan.md`) 80-90 s.  `test.sh` passes on it.
* **The checks on the installed system** (`tools/stuffed
  test-installed`, 31 minutes; a second System C installed afresh after
  the first run had shown five checks that depended on the build's
  directory, since made independent): all 47 programs pass.  EMACS's
  check needs ncp-telnet with `stuffed/progs/emacs/ncp-telnet-tenex.patch`
  (run through an `arpa` wrapper whose `telnet` is that client).

| Program | Installed as | Check on the installed system |
|---|---|---|
| typrel | `<SUBSYS>TYPREL.SAV` | test PASS |
| typbin | `<SUBSYS>TYPBIN.SAV` | test PASS |
| clean | `<SUBSYS>CLEAN.SAV` | test PASS |
| crfile | `<SUBSYS>CRFILE.SAV` | test PASS |
| crsref | `<SUBSYS>CRSREF.SAV` | test PASS |
| extr | `<SUBSYS>EXTR.SAV` | test PASS |
| ttytst | `<SUBSYS>TTYTST.SAV` | test PASS |
| subsys | `<SUBSYS>SUBSYS.SAV` | test PASS |
| alias | `<SUBSYS>ALIAS.SAV` | test PASS |
| access | `<SUBSYS>ACCESS.SAV` | test PASS |
| talk | `<SUBSYS>TALK.SAV` | test PASS |
| pcsamp | `<SUBSYS>PCSAMP.SAV` | test PASS |
| rundet | `<SUBSYS>RUNDET.SAV` | test PASS |
| erstr | `<SUBSYS>ERSTR.SAV` | test PASS |
| do | `<SUBSYS>DO.SAV` | test PASS |
| sign | `<SUBSYS>SIGN.SAV` | test PASS |
| myaccounts | `<SUBSYS>MY-ACCOUNTS.SAV` `<ACCOUNTS>NAMES.TXT` | test PASS |
| groups | `<SUBSYS>GROUPS.SAV` | test PASS |
| setmrp | `<SUBSYS>SETMRP.SAV` | test PASS |
| glup | `<SUBSYS>GLUP.SAV` | test PASS |
| settim | `<SUBSYS>SETTIM.SAV` | test PASS |
| multi | `<SUBSYS>MULTI.SAV` | test PASS |
| underscore | `<SUBSYS>SJ.SAV` | test PASS; oper PASS |
| shalt | `<SUBSYS>SHALT.SAV` | test PASS |
| mhalt | `<SUBSYS>MHALT.SAV` | test PASS |
| gwatch | `<SYSTEM>GWATCH.SAV` | test PASS; oper PASS; oper2 PASS |
| dluser | `<SYSTEM>DLUSER.SAV` | test PASS; oper PASS |
| runfil | `<SUBSYS>RUNFIL.SAV;2` | test PASS |
| ccl | `<SUBSYS>CCL.SAV;2` | test PASS |
| sos | `<SUBSYS>SOS.SAV;2` | test PASS |
| delver | `<SUBSYS>DELVER-BBN.SAV` | test PASS |
| copym | `<SUBSYS>COPYM-BBN.SAV` | test PASS |
| srccom | `<SUBSYS>SRCCOM-BBN.SAV` | test PASS |
| cref | `<SUBSYS>CREF52.SAV` | test PASS |
| pip | `<SUBSYS>PIP33A.SAV` | test PASS |
| runoff | `<SUBSYS>RUNOFF10.SAV` | test PASS |
| teco130 | `<SUBSYS>TECO.SAV;2` | test PASS |
| teco129 | `<SUBSYS>TECO129.SAV` | test PASS |
| teco130n | `<SUBSYS>STECO.SAV` | test PASS |
| teco-its | `<SUBSYS>ITECO.SAV` | test PASS |
| rd | `<SUBSYS>RD.SAV` | test PASS |
| telnet76 | `<SUBSYS>TELN76.SAV` | test PASS |
| osndms | `<SUBSYS>OSNDMS.SAV` | test PASS |
| notify75 | `<SUBSYS>NOTIFY.SAV` | test PASS |
| notify | `<SUBSYS>NOTIFY70.SAV` | test PASS |
| tbasic | `<SUBSYS>TBASIC.SAV` `<SYSSUP>BRTP.SAV` `<DOC>TBASIC.HELP` | test PASS |
| emacs | `<EMACS>TECO.SAV;886` `<EMACS>TECPUR.SAV;886` `<EMACS>EMACS.:EJ;133` `<EMACS>EINIT.:EJ;142` `<EMACS>PATCH.:EJ;1` `<EMACS>EMACS.INIT` `<EMACS>EMACS.SAV` `<SUBSYS>EMACS.SAV` | test PASS (with the patched ncp-telnet) |

* **Disk**: `<SUBSYS>` 1058 pages of its 4096 (411 without the stuffed
  userland), `<EMACS>` 186 of 4096, `<SYSTEM>` 135 (127), `<DOC>` 51 of
  512, `<SYSSUP>` 26 of 512, `<ACCOUNTS>` 4; the system: 2417 pages used,
  184828 left (DSKSTAT, after the checks).  The arpanet-zoo image of the
  stuffed System C is 1.8 MB (xz) against 1.2 MB.

## Rebuilding on System C

    ../system-c/run.sh install       (once; then halt it)
    ./rebuild.sh                     about a minute
    USERLAND=userland/work/bin system-c/run.sh install     (from the top directory)
    ./test.sh                        smoke test of the installed userland, under a minute
    SYSTEM=sri-ai ./test.sh          the same on SRI-AI (../sri-ai), which installs the same userland

`rebuild.sh`, unattended:

1. `mksrc.sh`: the originals from `ext/tenex` under their TENEX names (six
   characters for MACRO and FAIL: `READMA.MAC`, `STALLX.FAI`), the edits of
   `src/userland.diff`, our small files `src/USTHDR.MAC`, `src/HDR12.FAI`,
   `src/JOBDAT.MAC` (and `../system-c/src/STEND.MAC`), the RUNFIL command
   file `BUILD.CMD` and `FLOAD.SAV` -> `work/src/` and the DUMPER tape
   `work/media/src.tap`.  The comments in `mksrc.sh` explain every line of
   `BUILD.CMD`.
2. `../system-c/run.sh userland` (`rebuild.do`): boots from the packs,
   makes `<USERLAND>` (emptied on a later run), loads the tape, `RUNFIL
   BUILD.CMD`: one MACRO 53A with 19 assemblies, one FAIL with NETSER and
   FAIL, then for each program LOADER and SAVE/SSAVE (the EXEC, PA1050 and
   BOOT save themselves when started; SYSJOB and SNDMSG are started once first),
   and the new FAIL assembles itself again.  DUMPER dumps `<USERLAND>` to
   `work/media/out.tap`, TENEX is halted (`../lib/dumphalt.do`).  Console:
   `work/build.log`.
3. Reads the tape into `work/out/`, makes `work/bin/` with the fourteen
   files under the seed's names, checks the log (19 MACRO assemblies without
   errors, 3 FAIL assemblies without messages, nothing undefined), checks that
   FAIL13.REL = FAIL12.REL, and compares with `../seed/userland`.

By hand, after a run: `LOGIN OPERATOR OPERATOR 1`, `CONNECT USERLAND`,
`RUNFIL`, `BUILD.CMD`.

### Result

Thirteen files are identical to the seed, word for word.  `fail12.sav` has
the same core image and entry word; the seed file goes on for 449 zero words
after its entry word, to 36 whole pages, as the other plain save files made
on 1.29 and carried out by DECtape do (the 1.29 NETSER.SAV is 6 whole pages);
SAVE on System C and DUMPER give the exact length.

The rebuilt userland installs, and `test.sh` passes on it: the EXEC 1.54
herald, SNDMSG GUEST -> OPERATOR (`OPERATOR -- ok`), TELNET lists the host
table, FTP starts, INTERLISP (as GUEST) gives 5 for `(PLUS 2 3)`, defines
`SQUARE` and gives 144 for `(SQUARE 12)`, `(LOGOUT)` returns to the EXEC, READMAIL as OPERATOR reads the message, SYSJOB's STATUS
shows NETSER, FTPSRV and MAILER running.  `../net/test.sh` tests FTP and
mail between the two systems (`../net/README.md`).  A rebuild on the system installed from the
rebuilt userland gives the same files again.

### Two things the build depends on

* **EXEC 1.54 numbers itself from the system's EXEC.**  Its first START
  SSAVEs it as `EXEC.SAV;<15400 + n>`, where n is 0 unless the newest
  `<SYSTEM>EXEC.SAV` has a 154xx version already; then n is that patch number
  + 1, and n is kept in the EXEC (PATVER; the herald says `EXEC 1.54.1`)
  (`XMAIN.MAC` EXEC05-EXEC07).  The seed was made while the system EXEC was
  1.51; on an installed System C it is 1.54, and a plain START gives
  `EXEC.SAV;15401` with `1.54.1` (seen in a trial run).  So `BUILD.CMD`
  copies the system's EXEC to `<SYSTEM>EXEC.SAV;15500` for the START (155 is
  not 154) and deletes and expunges the copy afterwards; RENAME would be
  simpler but is refused while the file is in use.  If the build stops in
  between, the system EXEC is that copy of 1.54, which does no harm;
  delete it by hand.
* **FAIL is loaded by LOADER 55(64).**  The seed's FAIL 12 was loaded on 1.29
  by its LOADER 55(64).  With LOADER 57 the code and data (20-36656) are the
  same, but 258 words differ: `.JBCOR` (LOADER 57 counts the symbol table
  in), the module entries at the end of the symbol table (1.29's LOADER puts
  a nameless entry after FAIL's program name and gives JOBDAT the length
  word; LOADER 57 adds a `.COMM.` entry instead), and the unused rest of the
  last page.  IMSSS's `FLOAD.SAV` (version word 55(64)) loads it identically
  to the seed.

## INTERLISP

`LISP` at the EXEC runs `<SUBSYS>LISP.SAV`, INTERLISP-10 of 21 January 1976
from the IMSSS tape, unchanged.  It is a MAKESYS: its page 0 is a stub that
gets `<LISP>BOOT.SAV` by that absolute name and starts it; BOOT maps the
MAKESYS (and for a SYSOUT, the SYSOUT over its MAKESYS) page by page and
starts LISP.  So only BOOT is in `<LISP>`.  That is how it was set up at the
time: the file was `<SUBSYS>LISP.SAV;5` at IMSSS, its MAKEMYLISP default is
`<SUBSYS>LISP.SAV`, and BOOT.MAC names the job after the file when it is in
`<SUBSYS>` (or `<HACKS>`) and "LISP" otherwise.  `<LISP>` is made by DLUSER
(`../system-c/mkmedia.sh`, `../sri-ai/mkmedia.sh`) with directory
protection 777777: every user's LISP reads BOOT.SAV from it (with the usual
777760, GUEST gets "directory access does not permit opening files").  The
prompt is `_`; `(LOGOUT)` goes back to the EXEC.

`(SYSOUT 'X)` writes the whole LISP as `X.SAV`; `RUN X.SAV` at the EXEC or
`(SYSIN 'X.SAV)` in LISP brings it back.

## What was changed in the sources, and why

All of it is in `src/userland.diff`, with the reasons:

| File | Change | Why |
|---|---|---|
| EXEC 1.54 (all nine modules) | `.DIRECTIVE XSRCVN %Xn` and `%Xn==%Xn` commented out | BBN's MACRO feature; DEC MACRO 53A does not know it |
| `PAT.MAC` (PA1050) | `KI10==0` | was 1 for SUMEX's KI10; selects the KA10's APR bits for the simulated APRENB and `.JBCNI` |
| `SNDMSG.MAC` | `SUMEX=0` | `SUMEX=1` brings in Datamedia code that uses the SUMEX/IMSSS JSYS DELCH, not in 1.34 |
| `STALLX.FAI` (= `stallm.fai`) | three changes | FAIL 12 stops on a too long line, `SETACA` with a plain AC number, and FORWARD at the outermost level |

The FTP server is assembled and loaded unchanged.

Our own files: `src/USTHDR.MAC` (`UNIVERSAL STENEX`, put before STENEX.MAC),
`src/HDR12.FAI` (FAIL 12's switches: TENEX, KA10, no PSTIN, no IMSSS
JSYSes), `src/JOBDAT.MAC` (the `.JBxxx` symbols FAIL's EXTERNs need; loaded
first, as on 1.29).

Background: `findings/18-system-c-userland.md` and
`findings/14-fail-and-netser.md` in the research workspace.
