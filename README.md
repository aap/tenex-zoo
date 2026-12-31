# TENEX zoo (working name)

TENEX monitors of the 1970s running on an emulated KA10 with BBN pager,
built from public sources only.

State: System C and SRI-AI install and run from the monitors in
`seed/`, and rebuild them from source on themselves, identical to the seed
(`system-c/README.md`, `sri-ai/README.md`); so does SUMEX, a KI10 system
without network (`sumex/README.md`); System C also rebuilds the
userland both use.  On the emulated ARPANET (`net/`) the two log in on
each other with TELNET, transfer files with FTP and exchange mail; both run
BBN's FTP server of 1975.  TENEX 1.28 of 1971 (`utah-10/`, configured as UTAH-10) installs and runs
with an EXEC made for it, is on the ARPANET with the old Telnet and the
same FTP server (and user FTP) made for it, and rebuilds its monitor on
itself, identical to the seed built on System C.

    ./setup.sh                 submodules, simulator, host tools
    system-c/run.sh install    fresh packs, about a minute; ends at ! as OPERATOR
    system-c/run.sh            boot the installed system
    system-c/rebuild.sh        on the installed (halted) system: rebuild the monitor, about a minute
    userland/rebuild.sh        the same for the userland built here (EXEC 1.54, TELNET, FAIL ...), about a minute
    userland/test.sh           smoke test of the installed userland
    sri-ai/run.sh install      SRI-AI: fresh packs, about a minute; ends at ! as OPERATOR
    sri-ai/run.sh              boot the installed SRI-AI
    sri-ai/rebuild.sh          on the installed (halted) SRI-AI: rebuild its monitor, about a minute
    SYSTEM=sri-ai userland/test.sh   the smoke test on SRI-AI
    net/test.sh                both installed and halted: FTP and mail between them, about 5 minutes
    sumex/run.sh install       SUMEX (KI10): fresh packs, about 75 seconds; ends at ! as OPERATOR
    sumex/run.sh               boot the installed SUMEX
    sumex/rebuild.sh           on the installed (halted) SUMEX: rebuild its monitor, under two minutes
    sumex/test.sh              install SUMEX afresh and smoke-test it, about 2 minutes
    utah-10/run.sh install     TENEX 1.28 of 1971 as UTAH-10: fresh packs, about 90 seconds
    utah-10/run.sh             boot the installed UTAH-10
    utah-10/rebuild.sh         on the installed (halted) UTAH-10: rebuild its monitor, about 3 minutes
    utah-10/test.sh            on the installed (halted) UTAH-10: the EXEC's commands, about 3 minutes

## The stuffed System C

    STUFFED=1 system-c/run.sh install    System C with the stuffed userland, about 70 seconds

adds 47 programs, each built from source on System C itself and checked
there by a scripted session (`userland/stuffed/`, `doc/stuffed-tenex-plan.md`):
TENEX BASIC, EMACS 133 on ITS TECO 886, TECO 1.30, SOS from source, the
SUMEX operator's tools (with stand-ins of ours for two SUMEX JSYSes), mail
and network programs of 1974-76, and a text for each in `<DOC>` (`TYPE
<DOC>STUFFED.INDEX` on the system).  It needs a simulator with
`lib/simh-patches` (`./setup.sh` applies it).  The programs are rebuilt
from source over a simulated ARPANET of arpanet-zoo (`userland/README.md`).

| Directory | |
|---|---|
| `system-c/` | BBN TENEX 1.34.0, BBN-SYSTEM-C (ARPANET host 241, Dec 1975): SA-10 with five 3330-1 packs, DC10 lines, real-time clock.  `src/` has the edits to BBN's sources (`sysc.diff`, with the parameter file), the assembly and link lists; `rebuild.sh` rebuilds the monitor on the system. |
| `sri-ai/` | SRI-AIC TENEX 1.33.23, SRI-AI (ARPANET host 66, May 1975): RP10 with eight RP02 packs, DC10 lines, no clock with the date (the do-files type it), no drum, PDP-15 or TV.  `src/` has the edits to SRI's sources (`sri.diff`, with the parameter file), the new files, the assembly and link lists; `rebuild.sh` rebuilds the monitor on the system. |
| `sumex/` | SUMEX-AIM TENEX 1.31.82, SUMEX-AIM (ARPANET host 56, 1977) on the KI10 (`pdp10-ki`): 512K, RP10 with seven RP03 packs, two RES-10 drums, DK10 clock, DC10 lines; no network.  `src/` has the one edit to SUMEX's sources (`sumex.diff`: SUMEX's own DDMP fix of 1978); `rebuild.sh` rebuilds the monitor on the system; its userland is Lars Brinkhoff's and IMSSS's 1.31 binaries with EXEC 1.51 (`README.md`). |
| `utah-10/` | TENEX 1.28 (BBN, Nov-Dec 1971), the earliest surviving TENEX, from the 1971 sources (`ext/tenex/128-tenex`), configured as UTAH-10 (ARPANET host 4; the configuration is chosen): RP10 with two RP02 packs, no drum, DC10 lines, no clock.  EXEC 1.54 made to run on 1.28 (`src/exec128.diff`, under a switch T128), the 1971 DUMPER, DLUSER, NETSER, TELNET, the FTP server and the user FTP for 1.28 (`src/user128.diff`, `src/ftp128.diff`); `mkseed.sh` builds the seed on System C, `rebuild.sh` rebuilds the monitor on UTAH-10 itself, identical (`README.md`). |
| `userland/` | what goes into `<SYSTEM>`, `<SUBSYS>` and `<LISP>` (`mktape.sh` lists every file and its origin), host table; `rebuild.sh` rebuilds the seed's userland files on System C (`README.md`); `USERLAND=userland/work/bin system-c/run.sh install` installs with the result ; `stuffed/`: the stuffed userland (`STUFFED=1`) |
| `seed/` | binaries this project produced on TENEX from the sources in `ext/tenex` (SUMEX's: `ext/build-tenex`); the build starts from them: the System C, SRI-AI and SUMEX monitors, EXEC 1.54, SYSJOB, NETSER, the FTP server, TELNET, FTP, mail programs, PA1050, FAIL 12, INTERLISP's BOOT ; `userland-stuffed/`: the stuffed userland's programs, each built on System C over the simulated network (`userland/stuffed/MANIFEST`) |
| `net/` | the network: two IMPs (original IMP program, simulated H316) and the line between them, `arpanet.sh`, the network test (`README.md`) |
| `lib/` | host-side helpers (`ssave2sav.py`, `cmp36.py`), patches to the host tools, do-files both systems use (`dumphalt.do`, `halted.do`) |
| `ext/tenex` | PDP-10/tenex: monitor sources 1.33 (SRI-AIC), 1.34, EXEC, utilities |
| `ext/imsss` | PDP-10/imsss: the IMSSS TENEX 1.31 tape (MACRO 53A, DDT, PIP ...) |
| `ext/build-tenex` | larsbrinkhoff/build-tenex: the SUMEX-AIM monitor sources, DECtape bootstrap, EXEC 1.51, DLUSER, DUMPER, LOADER, TECO |
| `ext/ka10-simh` | aap/ka10-simh, branch `fable/imp`: the simulator (`pdp10-ka`; `pdp10-ki` for SUMEX), with `lib/simh-patches` applied by `setup.sh` |
| `ext/tools` | larsbrinkhoff/pdp10-its-disassembler: tendmp, mini-dumper, cat36 |

Users after an install: OPERATOR/OPERATOR, GUEST/SECRET, account 1.  The
console is the operator's terminal; control-C gets the EXEC.  More terminals:
`telnet localhost 12347` (SRI-AI: 12348, SUMEX: 12349, UTAH-10: 12350).  SRI-AI and SUMEX
ask for the date at every start; the do-files answer with today in 1975
(SUMEX: 1977).  `LISP` at the EXEC is
INTERLISP-10 of January 1976.  Shut down as OPERATOR:
`ENABLE OPERATOR` (SUMEX: `ENABLE`), `QUIT`, `H`, `.`; then control-\ and
`q` in the simulator.

`doc/GUIDE.md` is a first session on the systems, every step shown as keys to
type and what the screen then shows; `doc/notes/` has the reports written
while they were brought up.
