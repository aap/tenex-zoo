# ALIAS

"ALIAS" (Hedberg, Apr-May 1975): makes an alias for a file: `@RUN ALIAS` asks for the alias file name (new file) and "(to)" the original (old file), and builds a small program that, when run, gets and starts the original (like SUBSYS), optionally with subcommands after a comma and a changed entry-vector index.

* Source: `tenex/cusps/alias.mac` (286 lines, Hedberg, Apr-May 1975).
* The PSTIN stand-in (work list B1): `../../lib/pstin.mac` (the routine,
  ours, written from the JSYS's code in SUMEX's monitor) and
  `../../lib/pstdef.mac` (a one-line prefix: `DEFINE PSTIN <JSR PSTIN.##>`),
  assembled in front of the unchanged source (`*ALIAS_PSTDEF,ALIAS`) and loaded
  with it.  The JSR needs no stack and keeps every AC but 1 and 2, as the
  JSYS does; the editing is the JSYS's: ^A and RUBOUT delete a character
  (shown between `[` and `]`), ^W a word (`__ `), ^X the line (`##`), ^R
  types the line again.
* ALIAS is absolute (`LOC 140`) and saves itself: "RUN ONCE TO MAKE ALIAS SAVE
  ITSELF" (it maps its alias code to pages 771-772 and SAVEs 140-771777 as
  `ALIAS.SAV`).  So the build is a session (`build.exp`): MACRO, LOADER
  `ALIAS/20000O,PSTIN$` (PSTIN. at 20000, as for DO, above ALIAS's pages and
  inside what it saves), `START` -> `Ok, I'm saved as ALIAS.SAV on this
  directory.`  No errors; about 45 s.  No edits.
* Check (`test.exp`): DO's build (`progs/do`) writes a list; `RUN ALIAS.SAV`,
  `WHAT.SAV DO.SAV,` RETURN, subcommands `A 1` (the account, read with
  PSTIN, `X` typed and deleted with ^A: `A X[X]1`) and `E 1` (entry 1), RETURN:
  `<GUEST>WHAT.SAV;1 is now an alias of <GUEST>DO.SAV, with an entry vector
  index of 1`; `RUN WHAT.SAV`, `TODO`: DO's WHAT lists ` 1) 12/22/75 05:34  FIRST
  ITEM`.  PASS.

**How to use it.**  `@ALIAS NEW.SAV OLD.SAV` (a comma after the old name
for subcommands: `A` an account to run under, `E` an entry vector index;
RETURN ends): NEW.SAV, when run, gets OLD.SAV and starts it at that entry.

RESULT: DONE
