# DLUSER, rebuilt from source: a seed

"DUMP/LOAD USER INFORMATION - D. MURPHY" (4 Nov 71), edited through
`<SOURCES>DLUSER.MAC;7` 15-APR-75 by Clements (hashed passwords; mailbox flag;
DECtape BKJFN workaround).  Asks `DUMP OR LOAD?` and `FILE:`, writes (D) or
reads back (L) the directory list as text: name, password (hashed `$a,b` or
old ASCII), disk limit, capabilities, directory number, protections ...
Used with the boot DECtape (build-tenex ships a `dluser.sav`).

* Source: `tenex/cusps/dluser.mac` (= `build-tenex/install/sources/dluser.mac`),
  447 lines, `SEARCH STENEX`, `END START`.  No edits.
* Recipe (`build.rcp`): MACRO 53A `DLUSER_DLUSER`; LOADER `DLUSER$`
  (`1K CORE, 181 WORDS FREE`); `SSAVE 0 777 DLUSER.SAV`.  28 s.
* Check (`test.exp`) **needs OPERATOR**: run `STUFFED_USER=OPERATOR
  STUFFED_PASSWORD=OPERATOR tools/stuffed test dluser` after `tools/stuffed
  build dluser` (the build leaves the program in `<GUEST>`; the check runs
  `<GUEST>DLUSER.SAV` from OPERATOR's directory, after `ENABLE OPERATOR`, which
  turns the EXEC's prompt into `!`: without it the program dies with
  `GTDIR: WHEEL or OPER spec cap not enabled`).  The program's `FILE:` asks
  for a RETURN after GTJFN's `[New file]`; without it it waits forever
  (silent, 0 CPU).  It dumps to `DLUSER.TXT` (about 20 s) and ends `DONE.`;
  TYPE shows the format header and the seven users of System C: `!SYSTEM`,
  `!PMFDIR0`, `!SUBSYS`, `!OPERATOR`, `!ACCOUNTS`, `!GUEST`, `!LISP` with `$a,b`
  password hashes and `#6=n,#7=A` fields; the check expects those.  PASS.
  A load (L) was not run (it would CRDIR into the live directory list).
  The EXEC `COPY`... left DLUSER.TXT in OPERATOR's directory.
* Comparison with `build-tenex/install/subsys/dluser.sav` (as .a5): same entry
  (245); **code and data identical** from 140 to 1230 (the whole program);
  92 words differ: JOBDAT words 20-22, 30-32, 45-46, 116, 120-121, 130, 133
  (a SAVE against our SSAVE, symbol pointers), and 1231-1624 (what lies
  past the program break: symbol table, loader leftovers).  The installed
  DLUSER is this source.

RESULT: DONE
