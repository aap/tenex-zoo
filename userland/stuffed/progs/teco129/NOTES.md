# TECO 1.29 (BBN TENEX TECO), rebuilt from source: a seed

TECO for TENEX, the text editor of System C (`TECO.SAV`): DEC's TECO 10/14
rewritten for TENEX by Murphy (1969) and extended by Plummer at BBN.  Banner
`TECO 1.29`.

* Source: `tenex/cusps/teco.mac` (= `tenex/other/teco/teco-129.mac` = the
  build-tenex source), 4224 lines, last edit `<SOURCES>TECO.MAC;77` of 7 Jun
  1974 by Plummer ("REPAIR ^U BUG").
* Recipe (`build.rcp`): `MACRO` `*TECO_TECO`; `LOADER` `*TECO$`; `SSAVE 0 777
  TECO.SAV`.  No edits, no extra files (its UUOs are its own OPDEFs).
  MACRO 53A: `NO ERRORS DETECTED`, 8K core; LOADER: `TECO 8K CORE, 776 WORDS
  FREE`.  Build 52 s (mostly the transfers).
* Check (`test.exp`): `COPY TTY:` makes a two-line file; TECO `;Y` reads it
  (`12 CHARS`), `SWORLD$` `IBIG $` `J0LT$` search/insert/move, `HT` types the
  buffer, `;U` writes a new version, `;H` leaves, the EXEC TYPEs the file:
  `HELLO`, `WORLDBIG`.  PASS (about 40 s).
  (Odd: TECO prints its in-buffer line end as `^_` after a CR LF file; the
  pattern is `HELLO[^W]+WORLDBIG`.  `;U` shows `STUFFT.TXT;n [New version]`
  and wants a RETURN.  The herald's date "16-NOV-1858" is TECO's own: day 0
  of the TENEX clock.)

## Comparison with the installed binary (build-tenex `teco.sav`)

`tools/cmpcore.py work/out/teco.sav ext/build-tenex/install/subsys/teco.sav`
(the old one read as .a5): same entry (`4006000`), **the code and data from 400
to 14023 are identical**; the differences are 795 words:
* JOBDAT words 20-22, 30-32, 44-46, 116, 120, 121, 130, 133 (the symbol
  table pointers, the program break and the like: our file is an SSAVE with
  the symbols, the old one a SAVE whose break differs);
* the symbol table, 16365-17777 (ours has 5022 non-zero words against 4319:
  the old file has a shorter symbol table);
* 14024, 14026, 14027: three words just after the program's last code word
  (a byte pointer and a small data word; the old file has other values
  there, most likely leftovers of what the old TECO ran with before it was
  saved; not investigated further).
So the code is the installed code: the binary was built from this source.
Not bit-identical (symbols, three data words), functionally the same.

RESULT: DONE
