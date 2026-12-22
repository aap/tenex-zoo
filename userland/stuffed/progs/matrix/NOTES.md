# MATRIX

"MATRIX -- matrix file alter and display program" (D. C. Allen, 2 Oct 1974, with
CRFILE, F1): the operator's editor of the user-access matrix file
`UACHK.FILE` (the file CRFILE creates: users x accounts, 2-bit entries, with
row and column hash tables, a default table and a primary-account table), which
the monitor's accounting/access check reads (`ACCTJS`).  Undocumented
otherwise.

**How to use it (from the source, not run).**  `@RUN MATRIX`; prompt `*`; commands are
typed with completion (altmode completes, `?` lists, control-A/H deletes a character,
control-R retypes, RUBOUT cancels): `BUILD.FILE`, `MAKE.USER.ENTRY`,
`MAKE.ACCT.ENTRY`, `MAKE.MATRIX.ENTRY` (user and account give a matrix byte),
`DISPLAY.MATRIX.ENTRY`, `DELETE.USER.ENTRY`, `DELETE.ACCT.ENTRY`,
`DISPLAY.USERS`, `DISPLAY.ACCOUNTS`, `DISPLAY.ALL`, `QUIT`.  It opens `UACHK.FILE`
read/write and takes the hash-table origins from its parameter page.

* Source: `tenex/cusps/matrix.mac` (MACRO, 15454 bytes).
* BLOCKED before any assembly: the file is not self-contained.  It does
  `SEARCH MATPRO,STENEX` (a universal defining the AC names `A`-`K`, `P`, `NPDL`,
  `PDL`, `FMOVE`, `EHERR1` ...) and declares `EXTERNAL ENTERH,DELETH,GBYTE,HASH,PBYTE`.
  Neither MATPRO nor those five routines exist as user-program sources in
  the collection (`tenex/cusps`, `deccusps`, `doc`, `bsys`, imsss, FOONEX).  The
  same routines are the monitor's own: `ENTERH`, `GBYTE` ... are in
  `tenex/133-tenex/jsys.mac` (lines 4630, 4743; hash entry, byte get) and `tenex/134-tenex/ACCTJS.MAC`,
  written for monitor mode (PUSHJ P, MENTR conventions).
* Smallest next step: write `MATPRO.MAC` (the AC names and `FMOVE` as OPDEF, from
  the uses in matrix.mac) and a user-mode `MATLIB.MAC` made of the five
  routines lifted from jsys.mac/ACCTJS.MAC with their monitor-only
  bits (`MENTR`, `UMOVE`) replaced by plain moves; then assemble MATRIX, CRFILE a
  file, and `MAKE.USER.ENTRY`/`DISPLAY.USERS` it.  That is more than a minimal edit,
  so it is a work item of its own; CRFILE (F1) is done and makes the file.
* Time: 10 minutes (reading and searching).

RESULT: BLOCKED (needs the universal MATPRO and the routines ENTERH, DELETH, GBYTE, HASH, PBYTE, which are not in the collection as user-mode sources)
