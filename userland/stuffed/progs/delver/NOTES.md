# DELVER

"DELVER": delete old versions of files (R. S. Tomlinson, 5 April 1971).  It asks
`DELETE OLDEST?` and `DELETE 2ND NEWEST?` (Y/N), then `FILE GROUP =` (GTJFN
names, a wildcard group; end with RETURN or ESC for more), and deletes every
version except the newest (and except the oldest / 2nd newest when N was
answered).  For a WHEEL it skips directories whose backup default is not 2.

* Source: `tenex/cusps/delver.mac` (256 lines), `<SOURCES>DELVER.MAC;2` of 12 Sep 1974
  (Mann; before that Durham 10 Oct 1973, Tomlinson 1973).  `SEARCH STENEX`.
  The IMSSS copy `imsss/files/sources/delver.mac.1` is the 10 Oct 1973 edit: it
  differs from the cusps one only in the missing first header line, in
  `JRST LP3` after `TLNE C,770000` (the 1974 edit has it commented out: SUMEX
  uses those bits for versions to retain), and trailing blanks.  Not built.
* Build (`build.rcp`): MACRO 53A, LOADER 57, `SSAVE 0 777`.  No edits.  MACRO:
  NO ERRORS DETECTED; LOADER: no undefined.  29 s over the network.
* Check (`test.exp`): four versions of DLVT.TXT made with COPY TTY:, DELVER run with
  Y,Y and `DLVT.TXT`: it lists `;3 ;2 ;1` as deleted, and DIRECTORY then shows only
  `DLVT.TXT;4`.  The answers are typed without RETURN (`>>Y`): a RETURN after Y is
  read by the next question as a wrong answer ("TYPE Y OR N ONLY").
* Comparison with the installed binary (`tools/cmpcore.py`, new vs
  `imsss/files/subsys/delver.sav.2`): NOT the same program.  The installed one has
  entry `JRST 400010` (code in the high segment), 589 non-zero words against
  443, and mixed-case dialog ("Delete oldest? ", "File(s): ", "[File list full]",
  "Perpetual file", "Archive pending", "Write-protected", "Undefined JSYS error",
  "An impossible error has occurred at"): a later IMSSS/Stanford DELVER, built from a
  source we do not have.  876 words differ, nothing in common but the first words.
  Neither collection source is that binary; the rebuilt DELVER is the 1974 BBN one.
  The installed .sav.2 uses archive/perpetual attributes that 1.34 BBN's DELVER
  does not know about, so the rebuild replaces it with less function; the manifest
  line says seed, the lead decides whether to install it.

RESULT: DONE
