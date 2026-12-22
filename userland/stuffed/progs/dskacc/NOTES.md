# DSKACC

"DSKACC - totals storage by default account" (Michael A. Heathman, SUMEX, May 1975): asks for an account name (terminal in raise mode, ends at a space) and an output file, then lists every directory whose default account is that, with allocation, number of files and pages, and totals.

* Source: `tenex/cusps/dskacc.mac` (314 lines).
* The PSTIN stand-in (work list B1): `../../lib/pstin.mac` (the routine,
  ours, written from the JSYS's code in SUMEX's monitor) and
  `../../lib/pstdef.mac` (a one-line prefix: `DEFINE PSTIN <JSR PSTIN.##>`),
  assembled in front of the unchanged source (`*DSKACC_PSTDEF,DSKACC`) and loaded
  with it.  The JSR needs no stack and keeps every AC but 1 and 2, as the
  JSYS does; the editing is the JSYS's: ^A and RUBOUT delete a character
  (shown between `[` and `]`), ^W a word (`__ `), ^X the line (`##`), ^R
  types the line again.
* Build (`build.rcp`): no errors; about 45 s.  No edits.
* Check (`test.exp`): the account name read with PSTIN (`1X`, ^A: `1X[X]`),
  `output to file:` follows; then the program stops with `ILLEG INST 0`
  after its GTJFN of `<SYSTEM>UACHK.SAV`, SUMEX's program that gives a
  directory's default account (DSKACC runs it in a fork for every
  directory).  It is in no collection; 1.34 keeps the default account in
  the directory itself (GDACC), so a stand-in would be small, but it would
  be a program of ours, not a build.  PASS (for what it checks).
* Not installed.

RESULT: PARTIAL (builds, reads its input with the PSTIN stand-in; needs SUMEX's <SYSTEM>UACHK.SAV, which no collection has)
