# TYPREL

"TYPREL ANALYZES THE CONTENTS OF A REL FILE" (J. Burchfiel, Aug 29 1970):
lists the blocks of a LOADER (.REL) file, type, length, running total, and
names (ENTRY, NAME, PROG, SYM, START, LAST ...).

* Source: `tenex/cusps/typrel.mac` (447 lines), `SEARCH STENEX`.  An IMSSS
  binary exists (`imsss/files/subsys/typrel.sav.1`); not compared.
* Build (`build.rcp`): MACRO 53A, LOADER 57, `SSAVE 0 777`.  No edits.
  About 30 s over the network (most of it the transfers).
* Check (`test.exp`): TYPREL on its own `TYPREL.REL`, output to TTY:: the
  block table, `TOTAL FILE LENGTH (DECIMAL WORDS)  = 757` (the size the
  build fetched), `DONE.`.  Both GTJFNs want a confirming RETURN.
* Note: the REL has a type-16 block (LDPRG): `.REQUIRE SYS:STENEX`, which
  `IFDEF .REQUIRE` adds; LOADER 57 is content with it.

RESULT: DONE
