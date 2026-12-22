# SRCCOM

"SRCCOM": compare two text files (R. S. Tomlinson, 28 June 1970), page by
page: asks `COMPARE FILE:`, ` WITH FILE:`, `MARKED LISTING TO FILE:` (RETURN: none),
`CHANGED PAGES ONLY?` (when a listing is wanted), `DIFFERENCES TO FILE:`, and
prints `PAGES WITH CHANGES ARE: n`.

* Source: `tenex/cusps/srccom.mac` (986 lines), `<SOURCES>SRCCOM.MAC;1` 12 Apr 1974 (Clements: "converted
  to MACRO source; put CR-LFs in place of EOLs" from `SRCCOM.FAI;12`, Plummer, 26 Dec 1973), `SEARCH STENEX`.
  Its own UUO table (UUO40) and macros need no extra file.  `srccom.runfil` is binary
  garbage (see COPYM); the recipe is the plain one.
* Build (`build.rcp`): MACRO 53A, LOADER 57, `SSAVE 0 777`.  No edits.
  NO ERRORS DETECTED, no undefined.  32 s.
* Check (`test.exp`): two files differing in one line: the listing, `CHANGED PAGES ONLY? N`, a
  differences file; the check expects `PAGES WITH CHANGES ARE: 1` and TYPEs the
  differences file (header `SCA.TXT;1 & SCB.TXT;1`, the lines of both files);
  then two identical files: no `PAGES WITH CHANGES`.  PITFALL: after the name of a NEW
  output file (`SCL.TXT [New file]`) GTJFN waits for one more RETURN than
  the usual CRLF: the check sends a bare `>>^M` after each (without it the
  program sits in `IO WAIT` at the GTJFN in GETONM for ever).  Output to `TTY:` gave nothing.
  The differences file prints the lines after the first with their first
  characters eaten ("INE TWO", "NE THREE") and the whole page as changed: the installed
  binary prints the very same, so it is the program (word-aligned line buffers,
  1970), not the build.
* Which source is the installed binary?  `imsss/files/subsys/srccom.sav.1`
  prints `TENEX SRCCOM.` and `NOTE:  SOS LINE NUMBERS ARE IGNORED.` (it was run: the same
  dialog, same prompts); only the FAIL source `imsss/files/sources/srccom.fai.1` (RLS at IMSSS: "modified to
  ignore stopgap line numbers") contains these strings.  The `cusps/srccom.mac`
  (Clements 1974, BBN) has neither (it lacks the SOS line number handling): so the installed
  one is the IMSSS FAIL program, not the BBN MACRO one built here.  Its entry is `JRST 2000`
  (the FAIL source: "this program must be loaded starting at address 2000").
  The MACRO build is a different program (2042 words against 2773 non-zero).
  Building the FAIL source with FAIL 12 + LOADER at the default origin gave
  `ILLEG INST 0 AT 316` on starting (it has to be loaded at 2000; the loader
  recipe for an origin was not found in the time): not part of this build.  `cmpcore`
  of that build against the installed one: different layout (the installed code is
  at 2000-6254 and data from 140), strings in common 16 of 20.
* So: the rebuilt SRCCOM works and does what the BBN 1974 source does, but it is a
  different SRCCOM from the installed IMSSS one (no SOS line number handling).  The MANIFEST line says
  `done` (not `seed`): the lead decides whether to install it next to the IMSSS binary.

RESULT: DONE
