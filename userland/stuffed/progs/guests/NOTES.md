# GUESTS

"GUESTS -- TO KEEP TRACK OF OUR VISITORS" (Hedberg, 10 Jun 1975): a service for the guest login of SUMEX: records the names of guests, with ^C and ^X handlers (PSI channels), waiting-messages; works with <SYSTEM>GUESTS.LOG (see GLUP).

* Source: `tenex/cusps/guests.mac` (449 lines).
* The PSTIN stand-in (work list B1): `../../lib/pstin.mac` (the routine,
  ours, written from the JSYS's code in SUMEX's monitor) and
  `../../lib/pstdef.mac` (a one-line prefix: `DEFINE PSTIN <JSR PSTIN.##>`),
  assembled in front of the unchanged source (`*GUESTS_PSTDEF,GUESTS`) and loaded
  with it.  The JSR needs no stack and keeps every AC but 1 and 2, as the
  JSYS does; the editing is the JSYS's: ^A and RUBOUT delete a character
  (shown between `[` and `]`), ^W a word (`__ `), ^X the line (`##`), ^R
  types the line again.
* GUESTS uses `CALL` and `RET` as PUSHJ/POPJ on P without defining them:
  MACRO 53A takes CALL for the TOPS-10 UUO and says `RET UNASSIGNED` (5
  errors).  `calret.mac` (ours, two OPDEFs) goes in front with PSTDEF.  No
  edits.  Build: no errors; about 45 s.
* What it needs: the guest's name, which SUMEX's EXEC wrote at a guest login
  into `<SYSTEM>GUESTS.^C.;` (a page, 8 words per job), and
  `<SYSTEM>GUESTS.WHO` (the register).  System C's EXEC has no such login.
  The file name has a control-C in its extension, which cannot be typed to
  1.34 (^C interrupts), so the check cannot make one either.
* Check (`test.exp`): `RUN GUESTS.SAV` -> `JSYS error at PC 174, GTJFN: Old
  file required` (its own message).  PASS (for what it checks).
* Not installed.

RESULT: PARTIAL (builds with the PSTIN stand-in and two OPDEFs of ours; needs SUMEX's EXEC and its guest file)
