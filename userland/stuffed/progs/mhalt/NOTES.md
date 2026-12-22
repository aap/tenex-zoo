# MHALT

"MAKES UP THE HALT FILE" (Hedberg, 25 Jun 1975): the operator's program that writes
the system-halt schedule file `<SYSTEM>DOWNTIME.` (a table of 3-word entries: down time,
up time, flags/reason code, in a page); SHALT reads it and schedules the halt
(HSYS).  The two are loaded together (`MHALT` then `SHALT`: MHALT is the
command front end and jumps to SHALT's `STAR`).

**How to use it.**  `@RUN MHALT` as WHEEL/OPERATOR (not here: **it schedules a
system halt**; the work list says to check only that it builds and refuses
without privileges, and to describe it).  The program has a command table
(`CHOICE`, `TABLE`, `T` macros: keyword recognition) and reads strings and numbers
with PSTIN: day and time of the halt, the time up, the reason.

* Sources: `tenex/cusps/mhalt.mac` and `shalt.mac` (see `progs/shalt`).
* Build attempt (`build.rcp`: MACRO of both, LOADER `MHALT,SHALT$`, `SSAVE 0 777`):
  MACRO says `?2 ERRORS DETECTED`: `U 000441 PSTIN` at GETSTR+3 (source line 302) and
  `U 000667 PSTIN` at GHNUM+5 (line 461/464), `PSTIN UNASSIGNED, DEFINED AS IF EXTERNAL`;
  LOADER: `?CANNOT FIND FILE FORLIB`.  PSTIN (611) is missing from 1.34 (work list B1).
  SHALT alone builds (`progs/shalt`).
* No check (nothing to run).  After B1 the check is the refusal: GUEST must
  be stopped before anything is written (the file is in `<SYSTEM>`).

RESULT: BLOCKED (WAITING-B1: PSTIN)
