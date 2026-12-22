# ACCESS

Untitled, no date, 30 lines: lists the programs on `<SUBSYS>` that guests
may use.  It prints `The following programs are accessable to guests:` and
then, for each file of `<SUBSYS>*.*` whose "user setable word" (FDB word 24,
read with GTFDB) has bit 0 on, the file name with extension and version
(JFNS), one per line; then HALTF.  So the bit is the site's flag for "open
to guests"; the program only reports it.

**How to use it.**  `@RUN ACCESS`.

* Source: `tenex/cusps/access.mac` (`SEARCH STENEX`).  Build (`build.rcp`):
  MACRO, LOADER, `SSAVE 0 777 ACCESS.SAV`; no errors, no undefined; 26 s.  No
  edits.
* Check (`test.exp`): the banner line, no `?`, the EXEC prompt.  PASS.  On this System C no
  file of `<SUBSYS>` has the bit on, so the list is empty (the program walks
  the whole directory with GNJFN in between); the listing itself was not
  seen.  There is no EXEC command to set the bit; not tried: a program of
  ours using CHFDB.

RESULT: DONE
