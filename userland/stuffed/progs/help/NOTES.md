# HELP

"HELP" (Cower, May-Jul 1975): the documentation finder: scans the <DOC> directory using the index <SYSSUP>DOC.INDEX, <SYSSUP>EXCLDE.LST and <SYSSUP>EQUAL.TXT (built by <OPERATOR>BUILD.SAV) for a subject (up to six characters, escape recognition), lists the files and types them; writes the keywords found and not found to <SYSSUP> lists.

* Source: `tenex/cusps/help.mac`.
* Status: **WAITING-B1**.  The program uses the JSYS PSTIN (611), which System C
  (1.34) lacks, at line(s) 165 of the source; STENEX 1.34 does not define it, so MACRO
  reports `PSTIN UNASSIGNED, DEFINED AS IF EXTERNAL` and LOADER stops with
  `?CANNOT FIND FILE FORLIB` (seen on MHALT, same pattern).  No substitute is invented here
  (work list item B1).  Everything else the program needs: the files above under <SYSSUP> and <DOC> would have to exist.
* Not built, no check.  The `build.rcp` is the intended recipe (as the siblings).

RESULT: BLOCKED (WAITING-B1: PSTIN)
