# DO

"DO" (Hedberg, May-Jun 1975): adds a line to a line-itemised list file (`<login>*.LIST`; as BUG, `<OPERATOR>*.BUGS`): an entry vector with commands DO, WHAT, DONE, TODAY, SWITCH, BUG, BUGS, FIXED (a to-do list and bug list keeper); handles coded and ASCII files.

* Source: `tenex/cusps/do.mac`.
* Status: **WAITING-B1**.  The program uses the JSYS PSTIN (611), which System C
  (1.34) lacks, at line(s) 81, 218, 237 of the source; STENEX 1.34 does not define it, so MACRO
  reports `PSTIN UNASSIGNED, DEFINED AS IF EXTERNAL` and LOADER stops with
  `?CANNOT FIND FILE FORLIB` (seen on MHALT, same pattern).  No substitute is invented here
  (work list item B1).  Everything else the program needs: none other known.
* Not built, no check.  The `build.rcp` is the intended recipe (as the siblings).

RESULT: BLOCKED (WAITING-B1: PSTIN)
