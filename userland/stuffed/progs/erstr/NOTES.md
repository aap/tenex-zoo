# ERSTR

"ERSTR" (no author or date, 25 lines): asks for an error number and prints the monitor's message for it (the ERSTR JSYS), or `ERSTR: Undefined error number.`

* Source: `tenex/cusps/erstr.mac` (41 lines, no date, no author).
* The PSTIN stand-in (work list B1): `../../lib/pstin.mac` (the routine,
  ours, written from the JSYS's code in SUMEX's monitor) and
  `../../lib/pstdef.mac` (a one-line prefix: `DEFINE PSTIN <JSR PSTIN.##>`),
  assembled in front of the unchanged source (`*ERSTR_PSTDEF,ERSTR`) and loaded
  with it.  The JSR needs no stack and keeps every AC but 1 and 2, as the
  JSYS does; the editing is the JSYS's: ^A and RUBOUT delete a character
  (shown between `[` and `]`), ^W a word (`__ `), ^X the line (`##`), ^R
  types the line again.
* Build (`build.rcp`): MACRO 53A (PSTIN, then PSTDEF+ERSTR), LOADER `ERSTR,PSTIN$`,
  `SSAVE 0 777`.  No errors, nothing undefined.  About 35 s.  No edits.
* Check (`test.exp`): `60X`, ^A, `0152`: the line shows `60X[X]0152` and the
  program prints `Unassigned JFN` (the message of 600152); `777777` gives
  `ERSTR: Undefined error number.`  PASS.

**How to use it.**  `@ERSTR`, then an error number in octal and RETURN: it
prints the monitor's message for that number.

RESULT: DONE
