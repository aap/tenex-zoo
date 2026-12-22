# BUILD

The index builder for the documentation search of HELP (`cusps/help.mac`),
"<DOC> DIRECTORY SCANNER": Cower, 24 May - 9 Jul 1975 (NASA Ames TENEX).  No other
documentation; from the source: it takes every file name in `<DOC>*.*`, cuts it
into keywords at the non-alphanumerics, drops the words listed in
`<SYSSUP>EXCLDE.LST` (one word per line, ended by a line `0`), adds the
equivalences of `<SYSSUP>EQUAL.TXT` (`WORD_SYNONYM` lines, ended by `0`),
builds the hash/keyword/entry tables (4 tables, `OFFSET` header) and PMAPs
them into the existing file `<SYSSUP>DOC.INDEX`, prints `DONE` (or `ERROR`
for any failed JSYS).  HELP reads `<SYSSUP>DOC.INDEX`.  Usage: `@RUN BUILD`
as a wheel, after `<SYSSUP>DOC.INDEX`, `EXCLDE.LST`, `EQUAL.TXT` exist.
Neither `<DOC>` nor `<SYSSUP>` exists on System C (and GUEST cannot make them).

* Source: `tenex/cusps/build.mac` (381 lines, MACRO, `SEARCH STENEX`, 9 Jul 1975).
* Build (`build.rcp`): two programs from the one source, `BUILD.SAV` (as is,
  the product to install) and `BUILDG.SAV` (the same, but with GUEST's
  directory in the place of `<DOC>*.*` -> `<GUEST>*.DOC` and `<SYSSUP>` ->
  `<GUEST>`, so that it can be tried without a system directory).  Both
  assemble with `NO ERRORS DETECTED`, no undefined.  About 55 s.
* Edit (`edits.diff`): one, in both copies: `PAGE=<<.+141>/1000>+1` /
  `LOC PAGE*1000` (the tables start on the page after the code) become
  `PAGEN==2` / `LOC PAGEN*1000` (also the one use in the PMAP loop).  Reason:
  MACRO 53A flags every statement after the LOC with `P` (6 errors) and the
  tables land at 0: the relocatable `.` divided by 1000 is not evaluated as
  with the 1975 MACRO, and PAGE is a MACRO 53A pseudo-op name.  The code and
  literals end at 1042-1200 octal, so page 2 is where the original arithmetic
  put it.
* Check: NOT PASSING.  `RUN BUILD.SAV` prints `ERROR` (no `<SYSSUP>` files), as
  it should.  `BUILDG.SAV` with `EXCLDE.LST` (`THE`,`OF`,`0`), `EQUAL.TXT`,
  a one-line `DOC.INDEX` and two `.DOC` files (all sent by FTP with proper
  line ends, `test.exp.wip`) neither prints `DONE` nor `ERROR` in 4 minutes
  (the program loops).  With the same files made by COPY TTY: it stops
  with `ILLEG INST` at 735 (the opcode field of the word at the top of the
  exclusion-list loop was zero: the loop `EXCL1` never sees its terminating
  `0` line: `SIN` of the second line stores nothing, `COUNT` grows without end
  and the string writes run on; in DDT the loop breakpointed at `EXCL1`:
  `COUNT` 0, 1, 2, 3 ... with `INVLID+2` zero after the second round).  With
  an exclusion file of just `0` it gets past the loop and then does not
  come back either.  Cause not found (candidates: `SIN` with count 50 and
  terminator LF into `-1,,INVLID+1(5)`: an indexed string pointer, which the
  1.34 SIN source says is not handled on some paths; the `BIN` with a string
  pointer in AC1 for the `0` test; `CLOSF`/`RLJFN` skip returns).  Next
  step: single-step the first `SIN` in DDT with `$1B` at `EXCL1+3` and look
  at AC2/AC3 after it; then the same for the loop after `EXCL`.
* Time: about 1.5 hours spent.

RESULT: BLOCKED (builds clean with one edit; hangs in its own table building on 1.34, cause not found)
