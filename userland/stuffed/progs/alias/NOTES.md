# ALIAS

"ALIAS" (Hedberg, Apr-May 1975): makes an alias for a file: `@RUN ALIAS` asks for the alias file name (new file) and "(to)" the original (old file), and builds a small program that, when run, gets and starts the original (like SUBSYS), optionally with subcommands after a comma and a changed entry-vector index.

* Source: `tenex/cusps/alias.mac`.
* Status: **WAITING-B1**.  The program uses the JSYS PSTIN (611), which System C
  (1.34) lacks, at line(s) 91 of the source; STENEX 1.34 does not define it, so MACRO
  reports `PSTIN UNASSIGNED, DEFINED AS IF EXTERNAL` and LOADER stops with
  `?CANNOT FIND FILE FORLIB` (seen on MHALT, same pattern).  No substitute is invented here
  (work list item B1).  Everything else the program needs: the usual JSYSes of 1.34.
* Not built, no check.  The `build.rcp` is the intended recipe (as the siblings).

RESULT: BLOCKED (WAITING-B1: PSTIN)
