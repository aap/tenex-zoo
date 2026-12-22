# CRSREF

"CRSREF - produce cross referenced output file" (A. K. Olson, ILLIAC IV
project, NASA Ames; edit by Lieb, 11 Dec 1974, version 16).  A cross-reference
lister for MACRO, FAIL and similar sources: it copies the source to an output file
with line numbers, then a table of every symbol with the numbers of the lines that use
it, `#` after the line that defines it (a colon or `=`, or a doubled `##`
for externals).

**How to use it.**  `@RUN CRSREF`; it types `Version #16` and the prompt `*`;
answer `OUTPUT_/SWITCHES INPUT`, several inputs separated by `,`; an altmode
before the delimiter is ignored; control-Z/RETURN alone ends.  Switches
(each toggles a class of symbol, written before the input name): `/O` opcodes,
`/P` pseudo-ops, `/M` macro names, `/C` symbols in comments, `/S` in strings,
`/N` ordinary symbols, `/H` no page headings (`/U`, `/J` for DEC UUO and BBN JSYS
mnemonics are commented out in the source).  Pages are 55 lines
with the file name, date and page number in the header; the symbol table is
at the end on its own page, three columns of line numbers.

* Source: `tenex/cusps/crsref.mac` (1069 lines, MACRO; it does `IFNDEF GTJFN,<SEARCH STENEX>`).
* Build (`build.rcp`): MACRO, LOADER `CRSREF$`, `SSAVE 0 777 CRSREF.SAV`.
  `NO ERRORS DETECTED`, no undefined, program break 5103.  About 35 s.
* Edits: none.
* Check (`test.exp`): a ten-line MACRO file of ours (`tst.mac`: labels `START`,
  `LOOP`, `ALPHA`, `BETA`) goes through `TST.XRF_TST.MAC`; the EXEC TYPEs the
  output: the numbered listing, and the table `ALPHA 2 6 9#`, `BETA 3 5 10#`,
  `LOOP 4 5# 8`, `START 2# 7 11`.  PASS.

RESULT: DONE
