# EXTR

"EXTRACTOR" (header: "processes MACRO and FAIL source files and produces a
listing of labels defined"; no author or date in the source; it has patches for
lower case and for SOS-numbered files).  Undocumented otherwise.

**How to use it.**  `@RUN EXTR`.  It prompts `OUTPUT:` (a new file, GTJFN on the
terminal) and `INPUT:` (an existing *file of file names*, one name per line:
`TST.MAC`, `DSK:<X>FOO.FAI;2` ...; a control-Z or the end of that file ends the list).  For
each named source it types the file name back and reads it line by line (text, or
SOS line-numbered text: it knows the page-mark and bit-35 line numbers), skips
comments, `;`, blank lines and leading spaces/tabs, treats the first word
of a line ended by `:` , `=` or `_` as a label (the TENEX macros `GS`,
`TS`, `LS`, `JS` count too, and `ASCII/ASCIZ/ASCII` strings are passed over so that their
text is not taken for labels), counts form feeds as page numbers, and at the end sorts the
table and writes `LABEL CROSS REFERENCE LIST`: label (10 chars), file, and page,
two entries per line.  Labels are shortened to 10 characters; the table is
limited (the program's `TABLE` runs to the end of core).

* Source: `tenex/cusps/extr.fai` (467 lines, FAIL).
* Build (`build.rcp`): FAIL 12, LOADER `EXTR$`, `SSAVE 0 777 EXTR.SAV`; no
  errors, program break 2006.  About 30 s.  No JOBDAT, no entry vector to set
  (it ends `END ENTRY`).
* Edits: none (`p__17` and lower-case mnemonics in the source are accepted by FAIL 12).
* Check (`test.exp`): our `TST.MAC` (labels START, LOOP, ALPHA, BETA) and a file
  list `FILES.LST` are sent by FTP; EXTR is answered `LABELS.LST` and
  `FILES.LST`; TYPE of `LABELS.LST` shows the four labels, sorted, file and
  page 1.  PASS.

RESULT: DONE
