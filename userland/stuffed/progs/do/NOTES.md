# DO

"DO" (Hedberg, May-Jun 1975): adds a line to a line-itemised list file (`<login>*.LIST`; as BUG, `<OPERATOR>*.BUGS`): an entry vector with commands DO, WHAT, DONE, TODAY, SWITCH, BUG, BUGS, FIXED (a to-do list and bug list keeper); handles coded and ASCII files.

* Source: `tenex/cusps/do.mac` (563 lines, Hedberg, 3 May - 19 Jun 1975).
* The PSTIN stand-in (work list B1): `../../lib/pstin.mac` (the routine,
  ours, written from the JSYS's code in SUMEX's monitor) and
  `../../lib/pstdef.mac` (a one-line prefix: `DEFINE PSTIN <JSR PSTIN.##>`),
  assembled in front of the unchanged source (`*DO_PSTDEF,DO`) and loaded
  with it.  The JSR needs no stack and keeps every AC but 1 and 2, as the
  JSYS does; the editing is the JSYS's: ^A and RUBOUT delete a character
  (shown between `[` and `]`), ^W a word (`__ `), ^X the line (`##`), ^R
  types the line again.
* DO is absolute (`LOC 140`, all of it): LOADER would put the relocatable
  PSTIN. at 140, over DO's entry vector (seen: the first build had the routine
  at 140 and no JSR left).  `build.rcp` loads `DO/20000O,PSTIN$`: LOADER's `/O`
  sets the origin of the next relocatable program (page 20; DO uses pages
  0-4, its list file is mapped at page 3).  Build: no errors; about 45 s.  No
  edits.
* DO reads a number into AC 4 with PSTIN (`HRROI 1,4`, DONE's line number)
  and NINs it from there: the stand-in stores a string aimed at the ACs into
  its copy of the caller's ACs, which go back at the end (as the JSYS's
  XCTBU did).
* Check (`test.exp`): `RUN DO.SAV`, `TODO ` (the list file `TODO.LIST`, new),
  then `buy mXX^A^Ailk`: the line shows `TODO BUY MXX[XX]ILK` and `TYPE
  TODO.LIST` has `12/22/75 05:29  BUY MILK`.  PASS.  WHAT (entry 1) is checked
  by ALIAS's check, which makes an alias for it.

**How to use it.**  `@DO` (or `RUN DO`) then a list name and the text: adds a
dated line to `<you>NAME.LIST`.  The other commands are entries of the entry
vector, reached through aliases (ALIAS: entry 1 WHAT lists, 2 DONE deletes
lines `n` or `n-m`, 3 TODAY, 4 SWITCH coded/ASCII, 5 BUG, 6 BUGS, 7 FIXED for
`<OPERATOR>NAME.BUGS`).

RESULT: DONE
