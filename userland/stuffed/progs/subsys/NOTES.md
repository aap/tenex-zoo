# SUBSYS

"INDIRECT SUBSYS MAKER FOR PROPRIETARY PROGRAMS" (E. A. Taft, 28 June 1974).
It makes a one-page "alias" program for a subsystem, so that the real program
can sit in a directory ordinary users cannot read, while the alias in
`<SUBSYS>` can be run by everybody.

**What it is and how to use it.**  `@RUN SUBSYS`.  It asks `Subsystem to be
installed (including directory):` (a GTJFN for an existing file, default
extension SAV, confirm with RETURN) and then `Alias on <SUBSYS>:` (a GTJFN
for the new file: the default is `<SUBSYS>` and the name of the real program;
type another directory to put the alias elsewhere, confirm with RETURN).  The
program then writes the alias: a one-page runtime (page 10) whose entry
vector points at code that RESETs, GTJFNs the real file by its full name, sets up
the pseudo-interrupt system (an instruction trap catches a failing GET),
BLTs 14 words of "GET, release the JFN, clear the interrupt system, start" into
the accumulators and jumps to them, so the real program is read into the
fork and started at its entry vector (a 10/50 style program at the start
address in location 120).  When the real file cannot be found or read the
alias prints `Subsystem not available`, `Proprietary subsystem` (no access to
the directory, or no read/execute access to the file) or the usual error
string.  The alias carries only the name of the real file: replacing the real
program replaces what the alias runs.

* Source: `tenex/cusps/subsys.mac` (188 lines, MACRO, `SEARCH STENEX`).
* Build (`build.rcp`): MACRO; LOADER; `SSAVE 0 777 SUBSYS.SAV`.  No errors, no
  undefined; 31 s.  No edits.
* Check (`test.exp`): `RUN SUBSYS`; the real program is `<SUBSYS>PIP.SAV`; the
  alias is `<GUEST>ALIASX.SAV`; DIRECTORY lists it; `RUN ALIASX.SAV` starts
  PIP, whose `*` prompt appears.  PASS.  Not tried: the two error messages.
* Check quirk: both GTJFNs ask for a RETURN after the name (the confirm bit);
  `>` supplies only one.

RESULT: DONE
