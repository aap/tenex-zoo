# Stuffing System C: the playbook for one program

The goal: BBN TENEX 1.34 (System C) as a full, mature installation of its
time, every program **built from source on 1.34 with the tools on the
system** and **seen working**.  This file is what a worker needs to take one
program from the work list (`WORKLIST.md`) to done.  The inventory of
everything there is: `../../doc/userland-inventory.md`; the plan:
`../../doc/stuffed-tenex-plan.md`.

## What "done" means

A program is done when all of this is true and committed in
`progs/NAME/`:

1. **It builds from source on System C**, over the network, with the tools
   installed there (MACRO 53A as `MACRO`, MACRO 50 as `MACRO50`, FAIL 12,
   LOADER 57, LINK-10, PA1050; MIDAS 419 and the SAIL segment only where the
   work list says so): `tools/stuffed build NAME` ends with `build of NAME:
   ok`, and the assembler and loader said nothing wrong (`NO ERRORS
   DETECTED`, no `UNDEFINED`, no `?` lines; MIDAS and FAIL: no error lines).
2. **It passes its functional check**: `tools/stuffed test NAME` prints
   `PASS`.  The check makes the program do its job (edit a file, list a
   directory, compile a program and run the result, dump a file and find a
   known word in it), not merely print its banner, and it says what it
   expects with `?` lines.
3. **Every source edit is minimal and has a reason** (`edits.diff`, and a
   line per hunk in `NOTES.md`).  The sources are historical documents: no
   modernising, no tidying, no fixing of what does not stop the build or the
   check.  Prefer, in this order: the program's own assembly switch (as
   `SUMEX=0` for SNDMSG) > a small file of ours next to it (as `JOBDAT.MAC`)
   > an edit in the source.
4. **`NOTES.md`** says: what the program is (from its own header), which
   source (path, date, version, authors), the recipe in words, each edit and
   why, the check and what it shows, the time the build took, and anything
   odd.  The last line is one of `RESULT: DONE`, `RESULT: PARTIAL (...)`,
   `RESULT: BLOCKED (...)`.
5. **Its install line is in `MANIFEST`** (product -> name on System C):
   `tools/stuffed collect` takes the product into `../../seed/userland-stuffed`,
   `STUFFED=1 system-c/run.sh install` installs it, and `tools/stuffed
   test-installed NAME` runs the check against the installed copy (the
   check's `RUN PRODUCT.SAV` becomes `RUN <SUBSYS>NAME.SAV`): write checks
   that do not depend on what else is in GUEST's directory.

A program that is a **seed** today (installed from a binary, see WORKLIST
section A) is done when, in addition, its rebuilt binary is **compared** with
the installed one (`tools/cmpcore.py NEW OLD`: same code and data? only
the symbol table and JOBDAT words differ? say which) and the result is in
`NOTES.md`.  Identity is a bonus, not a requirement: what counts is that it
builds and works.

## The tools

Everything runs from `userland/stuffed/`:

    export ARPANET_ZOO=/path/to/arpanet-zoo   # a checkout with `arpa build` done
    export TENEX_EXT=/path/to/tenex-zoo/ext   # only if this checkout has no ext/ (setup.sh)
    eval $(tools/stuffed rt env N)            # your network: worker N's runtime
    tools/stuffed rt up N                     # start IMP 49, LINUX, BBN-TENEX; waits for "net on"
    tools/stuffed build NAME                  # prep + build: progs/NAME/work/{src,out,build.log}
    tools/stuffed test NAME                   # the check: progs/NAME/work/test.log, PASS/FAIL
    tools/stuffed all NAME                    # both
    tools/stuffed session SCRIPT              # any check script, for exploring
    tools/stuffed session tools/clean.exp     # empty GUEST's directory (quota: 1024 pages)
    tools/stuffed rt down N                   # halt TENEX properly, stop the network

`tools/stuffed` (one Python file) wraps arpanet-zoo's `tools/tenex-build`
(`doc/tenex-build.md` there: read it once).  A build: the sources go to
GUEST's directory on BBN-TENEX by FTP, the recipe is typed in a TELNET
session from the Linux NCP host, the products come back by FTP into
`work/out/` (in the evacuate form, and `.a5` for squoze/run10 and mini-dumper).

### The files of `progs/NAME/`

| File | |
|---|---|
| `sources` | one line per file: `TENEX-NAME  PATH  # comment`; PATH relative to `ext/` (`tenex/cusps/sos.fai`), `zoo/...` for a file of tenex-zoo, `./FILE` for a file of ours in this directory.  The TENEX name: six characters before the dot for MACRO and FAIL sources (`READMA.MAC`) |
| `edits.diff` | `patch -p1` against `work/src` (made by `tools/stuffed prep NAME`); write it as `diff -u a/file b/file` with the files in LF form |
| `build.rcp` | a tenex-build recipe: lines as typed, `@` to the EXEC, `*` to the program (MACRO, FAIL, LOADER, LINK10, TECO), `$` altmode, `#` comments.  tenex-build works out what to send and to fetch |
| `build.exp` | instead of `build.rcp`, for programs that ask questions (MIDAS's PRINTX, RUNFIL's `COMMANDS FROM FILE:`, DUMPER): a check script (below) with `put NAME` and `get NAME.EXT` lines |
| `test.exp` | the functional check, as GUEST |
| `oper*.exp` | checks that need OPERATOR (run as OPERATOR, after test.exp, by `tools/stuffed test-installed`; by hand: `STUFFED_USER=OPERATOR STUFFED_PASSWORD=OPERATOR tools/stuffed session progs/NAME/oper.exp`) |
| `steps` | (rare) how `tools/stuffed build-all` makes the program when one `build` is not enough: `build`, `session X.exp`, `operator X.exp`, `run COMMAND`, `try STEP` (EMACS) |
| `expected` | (rare) build messages NOTES.md explains, a regex a line (PIP's `Q` warning): with these alone the build counts as ok |
| `NOTES.md` | as above |

### Check scripts (`test.exp`, `build.exp`)

    put PATH [NAME [a5]]   send a file before the session (bare NAME: the prepared source)
    get NAME.EXT           build.exp: fetch after the session
    @TEXT                  at the EXEC's prompt: type TEXT, RETURN; fails if the EXEC says ?
    @?TEXT                 the same, a ? is all right (DELETE of what may not be there)
    >TEXT                  type TEXT, RETURN (a [Confirm] after it gets a RETURN)
    >>TEXT                 type TEXT as is ($ altmode, ^X control characters)
    ?REGEX                 expect REGEX (60 s; ?[300]REGEX: 300 s)
    !REGEX                 fail if REGEX came since the last ?/!
    ^C                     control-C, wait for the EXEC
    quiet N                wait until TENEX is silent for N seconds
    %TTY%                  (in a line typed) the session's terminal number

Explore with `quiet` lines first (`>TEXT` then `quiet 3`, read
`work/test.log`), then replace them with `?` expectations.

### Worked examples (all in `progs/`)

* `typrel/`, `typbin/`, `clean/`: a MACRO program, `SEARCH STENEX`, MACRO,
  LOADER, `SSAVE 0 777`; checks that answer GTJFN prompts.
* `sos/`: a FAIL program (FAIL 12), one edit (FAIL 12 knows `SEARCH` as a
  pseudo-op, SOS uses it as a label), a library of ours from the
  collections (BBN's 1973 JOBDAT for the old `JOBxxx` names), START before
  SSAVE (the program sets its entry vector), a check that edits a file and
  has the EXEC type it.
* `teco-its/`: a MIDAS program built with `build.exp` (MIDAS asks questions
  during the assembly), a source edit that restores a lost bare CR.

## Conventions and pitfalls on 1.34 (learned the hard way)

* **`SEARCH STENEX`** finds `SYS:STENEX.UNV` (1.34's, `134-tenex/STENEX.MAC`
  of 16 Jun 1975).  Older programs may use JSYS names that it lacks or that
  changed number; `tools/scansrc.py` lists what a source names that 1.34
  does not have.  `SEARCH MONSYM` is TOPS-20: such a program is a port.
  FAIL 12 has the JSYS names built in; `SEARCH STENEX` in FAIL says `NO
  SUCH UNIVERSAL TABLE`, harmless.
* **JSYSes 1.34 lacks** (inventory, "The JSYS question"): PSTIN (611),
  GTBLT (634), DELCH (625), RAND (612), the PTY group.  First look for the
  program's own switch (`IFN SUMEX`, `IFN IMSSS`, `PSTINF`...).  A PSTIN
  substitute or GETAB-for-GTBLT edit goes on the work list as its own item;
  do not invent one inside a program.
* **10/50 (TOPS-10) programs** run under PA1050 with no work; their sources
  assemble with MACRO 50 or 53A; `.REQUEST REL:HELPER` stops LOADER: use
  LINK-10 (`examples/tenex-build/macro` in arpanet-zoo).
* **JOBDAT**: programs of 1970-72 use `JOBSA`, `JOBFF`, `JOBREL`...; load
  `imsss/files/sources/jobdat.mac.1` (BBN, 1973) first.  LOADER's
  `?CANNOT FIND FILE FORLIB` means undefined globals remained, not FORTRAN.
* **Programs that set their entry vector** (`SEVEC` at a GO/START label,
  "RUN ONCE BEFORE SAVING"): `@START` before `@SSAVE`.
* **SSAVE takes pages, SAVE addresses**: `SSAVE 0 777 X.SAV`, `SAVE 20
  677777 X.SAV` (below PA1050 at 700000).
* **The EXEC acts on each field as typed**; a `?` makes the rest of the line
  new commands.  `@?` in checks; in recipes tenex-build stops at the first `?`.
* **Bare CRs and control characters** in a source (TECO, MIDAS): the tools
  keep them; an archive conversion may have turned a bare CR into CR LF
  (`teco-its`).
* **GUEST's quota** is 1024 pages: `tools/stuffed session tools/clean.exp`
  between programs (`OPENF: NO ROOM`, `OVER ALLOCATION`).
* **Dates**: System C runs in December 1975; files and banners show 1975.
* **Never change** the monitor, `<SYSTEM>`, `<SUBSYS>` of your TENEX for a
  program's sake without saying so in NOTES (some experiments need OPERATOR:
  `STUFFED_USER=OPERATOR STUFFED_PASSWORD=OPERATOR tools/stuffed session
  ...`; a `test.exp` never does).

## Workers and their networks

Each worker has a network of its own: IMP 49, the Linux NCP host and
BBN-TENEX, in the runtime `/var/tmp/arpanet-zoo-stuffed-wN` at port offset
`8600 + 1300*N` (N from 0 to 18; closer offsets collide) (`tools/stuffed rt env N`).  `tools/stuffed rt make N`
creates it once (the simulators and tools hard-linked from the lead's
runtime `/var/tmp/arpanet-zoo-stuffed`, BBN-TENEX's disks fresh from the
release image), `rt up N` / `rt down N` start and stop it, `rt remove N`
deletes it.  A fresh image is a fresh System C: if a worker breaks its
TENEX, `rt remove N` and `rt make N` cost a minute.

Measured (22 Dec 2026, this laptop): `rt make` 1 s (hard links and the 1.2
MB image), `rt up` 32 s to "net on"; a network idles at about 2 % of one
core and 108 MB resident (the KA10 simulator 18 MB, the IMP 6 MB, ncpd 2
MB, four Python helpers of arpa about 75 MB of it); while it builds, the
simulator takes most of one core.  Builds: a small MACRO program 27-35 s
(mostly the transfers), SOS 85-110 s, ITS TECO about 4 minutes; a check
20-60 s.  Three or four workers at a time are comfortable.  The other
scheme, one TENEX with a directory per worker, would save the memory but
the workers would share one simulated CPU, one quota table and one crash.

Rules for the machine (a laptop): only your own network; `rt down N` when
you stop; never kill processes by name (`pkill`, `killall`): only your own
PIDs after `readlink /proc/PID/cwd`; scratch in `/var/tmp`, not `/tmp`;
`command grep -a` for archive files.

## When you are stuck

Stop after about two hours of wall time on one program, or when the fix
would be more than a minimal edit.  Write `RESULT: BLOCKED (reason)` or
`PARTIAL`, with what you tried and what you saw (log excerpts), and the
smallest next step you would take.  A precise "blocked because X" is a good
result.
