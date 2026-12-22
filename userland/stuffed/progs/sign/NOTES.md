# SIGN

"S I G N   P R O G R A M" (Richard B. Wales, Sept 1974; tables from the Stanford 360/67; Hedberg May 1975): prints a message in large letters on the line printer (banner pages; several signs in succession; upper and lower case, digits, punctuation).

* Source: `tenex/cusps/sign.mac` (1140 lines; the file holds the program
  three times, each with its END: the archive's doing; MACRO assembles the
  first).
* The PSTIN stand-in (work list B1): `../../lib/pstin.mac` (the routine,
  ours, written from the JSYS's code in SUMEX's monitor) and
  `../../lib/pstdef.mac` (a one-line prefix: `DEFINE PSTIN <JSR PSTIN.##>`),
  assembled in front of the unchanged source (`*SIGN_PSTDEF,SIGN`) and loaded
  with it.  The JSR needs no stack and keeps every AC but 1 and 2, as the
  JSYS does; the editing is the JSYS's: ^A and RUBOUT delete a character
  (shown between `[` and `]`), ^W a word (`__ `), ^X the line (`##`), ^R
  types the line again.
* Build (`build.rcp`): no errors; about 45 s.  No edits.
* Check (`test.exp`): output to `SIGNT.TXT` (GTJFN with confirmation: a
  second RETURN), text `HX`, ^W, `HI`: the line shows `HX__ HI`, `OK, all
  done.`; `TYPE SIGNT.TXT` shows the letters H and I sideways in rows of
  `H`s, lines ended by DC3 (^S: the program's "write over page edges"), and
  no X.  PASS.

**How to use it.**  `@SIGN`, an output file (`LPT:` for the printer, or a
file), the text (up to 149 characters, RETURN): a banner in letters ten
lines high, running down the page.

RESULT: DONE
