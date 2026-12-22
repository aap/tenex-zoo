# _ (SYSJOB COMMUNICATOR)

`tenex/cusps/_.mac` (62 lines): "SYSJOB COMMUNICATOR".  A user types
`@_ text` (or runs it): it enables WHEEL (EPCAP), reads one edited line (PSTIN, break
on carriage return, 120 bytes), appends it to `<SYSTEM>SYSJOB.COMMANDS`, and restores
its capabilities.  The system job (the job that runs the operator's
background programs) reads that file for commands.  Its name is the underscore,
which is how the EXEC starts a program named `_`.

* Status: **WAITING-B1**.  The source itself defines `OPDEF PSTIN [JSYS 611]` and
  calls it at line 19, so it assembles, but System C has no JSYS 611: at run time it
  would trap.  Also needs WHEEL-enabled capability grant it cannot get as GUEST,
  and writes into `<SYSTEM>`.  Not built, no check; no `build.rcp` (the TENEX file name `_` is
  not a legal MACRO name for the recipe: build as `UNDSCR`, install as `_.SAV`).

RESULT: BLOCKED (WAITING-B1: PSTIN)
