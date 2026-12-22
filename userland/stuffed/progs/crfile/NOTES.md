# CRFILE

"CREATE FILE" (D. C. Allen, 16 Sep 1974, SUMEX/SRI): a one-shot program that
creates the empty data file of the user-access matrix: the file MATRIX (F3) alters and
displays and that the monitor's access-check code reads (`UACHK.FILE`).  It
has no documentation; what the source says:

**What it is and how to use it.**  `@RUN CRFILE`; it prints `ENTER FILENAME:`
(a GTJFN on the terminal, a new file; the name is up to you, MATRIX looks for
`UACHK.FILE`), opens the file for writing and maps into it, page by page, the
data area the program itself carries at `LOC 10000`: a fixed parameter page (local site
number, origin and byte size of the matrix, origins and lengths of the row hash
table (1289 words) and column hash table (809), of the default table and the
primary-account table, the free-storage origin and 5 pages of free storage), the
tables initialised to -1, the hash tables, the matrix itself (2-bit bytes,
1289 x 809) and the free-storage page headers.  Only pages that are not all
zero are mapped, so the file is sparse; CHFDB then sets the file's length to the
whole area, CLOSF, HALTF.  Errors are printed with ERSTR.  The file parameters
(`RLEN`, `BSIZE`, `CLEN`, `NF`) are assembly constants at the end of the source.

* Source: `tenex/cusps/crfile.mac` (120 lines, MACRO, `SEARCH STENEX`, edits to 16 Sep 1974).
* Build (`build.rcp`): MACRO; LOADER `CRFILE$`; `SSAVE 0 777 CRFILE.SAV`.  Clean:
  `NO ERRORS DETECTED`, no undefined.  About 115 s.
* Edit (`edits.diff`), one: two instructions at `MAPIT:` (`MOVE 10,@5` /
  `MOVEM 10,@5`) write each page back to itself before it is PMAPped.  Reason:
  on 1.34 PMAP to a file wants the *source* page private or empty (DEVJS.MAC,
  `PMAP`: "better be private" / `PMAPX2`); a page of a program started by RUN
  is a copy-on-write mapping of the .SAV file until it is written, and the
  unedited program stops at its first PMAP with `PMAP: Illeg case` at 165.  AC 10 is
  free in the program.  Tried and not the cause: OPENF mode 300000 for 100000.
* Check (`test.exp`): `RUN CRFILE.SAV`, name `UACHK.FILE`, `[New file]` and no
  illegal instruction; DIRECTORY lists `<GUEST> UACHK.FILE;1`; DIRECTORY with the `SIZE`
  switch shows it 10 pages long.  PASS.
* Not seen: MATRIX running on the file (MATRIX is not buildable, see its notes).

RESULT: DONE
