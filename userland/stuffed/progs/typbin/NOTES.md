# TYPBIN

"DOES AN OCTAL DUMP OF A PACKED FILE" (J. Burchfiel, June 9 1971): asks
for a file, a byte size (1-36 bits) and an output file, dumps the bytes in
octal, so many to a line.

* Source: `tenex/cusps/typbin.mac` (162 lines).  IMSSS binary
  `typbin.sav.1` exists; not compared.
* Build: MACRO 53A, LOADER 57, `SSAVE 0 777`.  No edits.  About 30 s.
* Check: its own `TYPBIN.REL` in 36-bit bytes to TTY:: the first line
  `000000 000004000000 000000000000 000006000002`, i.e. an ENTRY block
  header and the NAME block header (6,,2) of a REL file; then `EXIT.`.

RESULT: DONE
