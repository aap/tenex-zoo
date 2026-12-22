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
* The PSTIN stand-in (work list B1): `../../lib/pstin.mac` (the routine,
  ours, written from the JSYS's code in SUMEX's monitor) and
  `../../lib/pstdef.mac` (a one-line prefix: `DEFINE PSTIN <JSR PSTIN.##>`),
  assembled in front of the unchanged source (`*MHALT_PSTDEF,MHALT`) and loaded
  with it.  The JSR needs no stack and keeps every AC but 1 and 2, as the
  JSYS does; the editing is the JSYS's: ^A and RUBOUT delete a character
  (shown between `[` and `]`), ^W a word (`__ `), ^X the line (`##`), ^R
  types the line again.
* MHALT is absolute (`LOC 140`); SHALT's code is relocatable (its data
  absolute at 10000).  LOADER puts relocatable code at 140, over MHALT (also
  SHALT's, so the old recipe `MHALT,SHALT$` could not have worked either):
  `build.rcp` loads `MHALT/20000O,SHALT,PSTIN$`, SHALT's code and PSTIN. from
  20000.  No errors, nothing undefined; about 55 s.  No edits.
* Check (`test.exp`), as the work list asks, only the refusal: as GUEST,
  `RUN MHALT.SAV` stops at once with ` Jsys error 600104 @ 163` (the GTJFN of
  `<SYSTEM>DOWNTIME.`), before its `MAKE HALTS` header: nothing written.
  PASS.  Not run as OPERATOR: SHALT would schedule a halt of the system.

RESULT: PARTIAL (builds with the PSTIN stand-in; only the refusal without privileges is checked, by design)
