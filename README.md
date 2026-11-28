# TENEX zoo (working name)

TENEX monitors of the 1970s running on an emulated KA10 with BBN pager,
built from public sources only.

State: System C and SRI-AI install and run from the monitors in
`seed/`, and rebuild them from source on themselves, identical to the seed
(`system-c/README.md`, `sri-ai/README.md`); System C also rebuilds the
userland both use.  On the emulated ARPANET (`net/`) the two log in on
each other with TELNET, transfer files with FTP and exchange mail; both run
BBN's FTP server of 1975.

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

| Directory | |
|---|---|
| `system-c/` | BBN TENEX 1.34.0, BBN-SYSTEM-C (ARPANET host 241, Dec 1975): SA-10 with five 3330-1 packs, DC10 lines, real-time clock.  `src/` has the edits to BBN's sources (`sysc.diff`, with the parameter file), the assembly and link lists; `rebuild.sh` rebuilds the monitor on the system. |
| `sri-ai/` | SRI-AIC TENEX 1.33.23, SRI-AI (ARPANET host 66, May 1975): RP10 with eight RP02 packs, DC10 lines, no clock with the date (the do-files type it), no drum, PDP-15 or TV.  `src/` has the edits to SRI's sources (`sri.diff`, with the parameter file), the new files, the assembly and link lists; `rebuild.sh` rebuilds the monitor on the system. |
| `userland/` | what goes into `<SYSTEM>`, `<SUBSYS>` and `<LISP>` (`mktape.sh` lists every file and its origin), host table; `rebuild.sh` rebuilds the seed's userland files on System C (`README.md`); `USERLAND=userland/work/bin system-c/run.sh install` installs with the result |
| `seed/` | binaries this project produced on TENEX from the sources in `ext/tenex`; the build starts from them: the System C and SRI-AI monitors, EXEC 1.54, SYSJOB, NETSER, the FTP server, TELNET, FTP, mail programs, PA1050, FAIL 12, INTERLISP's BOOT |
| `net/` | the network: two IMPs (original IMP program, simulated H316) and the line between them, `arpanet.sh`, the network test (`README.md`) |
| `lib/` | host-side helpers (`ssave2sav.py`, `cmp36.py`), patches to the host tools, do-files both systems use (`dumphalt.do`, `halted.do`) |
| `ext/tenex` | PDP-10/tenex: monitor sources 1.33 (SRI-AIC), 1.34, EXEC, utilities |
| `ext/imsss` | PDP-10/imsss: the IMSSS TENEX 1.31 tape (MACRO 53A, DDT, PIP ...) |
| `ext/build-tenex` | larsbrinkhoff/build-tenex: DECtape bootstrap, EXEC 1.51, DLUSER, DUMPER, LOADER, TECO |
| `ext/ka10-simh` | aap/ka10-simh, branch `fable/imp`: the simulator |
| `ext/tools` | larsbrinkhoff/pdp10-its-disassembler: tendmp, mini-dumper, cat36 |

Users after an install: OPERATOR/OPERATOR, GUEST/SECRET, account 1.  The
console is the operator's terminal; control-C gets the EXEC.  More terminals:
`telnet localhost 12347` (SRI-AI: 12348).  SRI-AI asks for the date at every
start; the do-files answer with today in 1975.  `LISP` at the EXEC is
INTERLISP-10 of January 1976.  Shut down as OPERATOR:
`ENABLE OPERATOR`, `QUIT`, `H`, `.`; then control-\ and `q` in the simulator.

`doc/GUIDE.md` is a first session on the systems, every step shown as keys to
type and what the screen then shows; `doc/notes/` has the reports written
while they were brought up.
