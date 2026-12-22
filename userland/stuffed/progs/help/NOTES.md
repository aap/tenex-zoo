# HELP

"HELP" (Cower, May-Jul 1975): the documentation finder: scans the <DOC> directory using the index <SYSSUP>DOC.INDEX, <SYSSUP>EXCLDE.LST and <SYSSUP>EQUAL.TXT (built by <OPERATOR>BUILD.SAV) for a subject (up to six characters, escape recognition), lists the files and types them; writes the keywords found and not found to <SYSSUP> lists.

* Source: `tenex/cusps/help.mac` (804 lines).
* The PSTIN stand-in (work list B1): `../../lib/pstin.mac` (the routine,
  ours, written from the JSYS's code in SUMEX's monitor) and
  `../../lib/pstdef.mac` (a one-line prefix: `DEFINE PSTIN <JSR PSTIN.##>`),
  assembled in front of the unchanged source (`*HELP_PSTDEF,HELP`) and loaded
  with it.  The JSR needs no stack and keeps every AC but 1 and 2, as the
  JSYS does; the editing is the JSYS's: ^A and RUBOUT delete a character
  (shown between `[` and `]`), ^W a word (`__ `), ^X the line (`##`), ^R
  types the line again.
* Build (`build.rcp`): no errors; about 45 s.  No edits.
* What it needs: `<SYSSUP>DOC.INDEX` (and `EXCLDE.LST`, `EQUAL.TXT`), made by
  BUILD (`progs/build`), which builds but loops on 1.34.
* Check (`test.exp`): without the index the GTJFN fails and the error path
  calls `EOL` before the stack pointer is set (P is still 0 there: a slip
  of the original that the index hid): `ILLEG INST 0 AT 40`.  PASS (for what
  it checks).  The question (read with PSTIN) is never reached.
* Not installed.

RESULT: PARTIAL (builds with the PSTIN stand-in; needs <SYSSUP>DOC.INDEX from BUILD, which is blocked)
