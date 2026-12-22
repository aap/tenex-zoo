# TECO 1.30 (26 Jan 1976)

BBN's later TECO: banner `TECO 1.30`.

* Source: `tenex/other/teco/teco-130.mac`, 4388 lines; last edit
  `<SOURCES>TECO.MAC;100` of 26 Jan 1976 (Plummer: "ADD ERROR 56. FILE NAME
  TOO LONG FOR ER, EA, EW").  Same recipe as `../teco129` (MACRO, LOADER,
  `SSAVE 0 777 TECO.SAV`), no edits; MACRO 53A `NO ERRORS DETECTED`; build
  52 s.
* Check: the same as 1.29 (`test.exp`): `;Y`, search, insert, `;U`, the EXEC
  types the new file.  PASS.

## What 1.30 has that 1.29 (edit 77, 7 Jun 1974) lacks (from the edit histories)

Plummer's edits 78..100 (Aug 1974 - Jan 1976):
* new keys: `^W` deletes a word; the line delete moves to `^X` and the column-set
  command from `^W` to `^\` (history: "SWITCH LINE DELETE TO ^X, COLUMN SET
  FROM ^W TO ^\"; so the key a 1.29 user knows as line delete is different), `^Q`
  backspaces only on scopes (the old `^H` handling for mechanical-backspace
  terminals), `^T` and the wakeup set send all controls (more control
  characters reach TECO as they are typed);
* case-independent search (CISEQ/CISNE UUOs) and repairs of the searcher
  (overlapped `-S` finds, `-S` passing Z, `0R..$..$`);
* `;Y` pmaps whole files, a new "null flusher" for pmapped input, fix of
  error 10; `;Y`/`;U` clear ABORTF after GTJFN; `^E` setting bug; EOL
  converter checks CR before LF; `.LO` and a HEADBCP extension in the
  extension table (for PRJ); terminal type guessed only when output is not
  redirected; error 56 (file name too long for ER, EA, EW).

## Recommendation

`<SUBSYS>TECO.SAV` should be **1.30** (this one): BBN's own latest, the
fixes of two years (searcher, `;Y`/`;U`, case-independent search, word
delete), no SUMEX/ECL additions, the same recipe and check as 1.29.  Install
1.29 as `TECO129.SAV` (the historical one, the installed binary's source;
what RD's instructions mean by "a TECO") and the SUMEX variant as `STECO.SAV`.
Caveat: users of 1.29 find the line-delete key changed.

RESULT: DONE
