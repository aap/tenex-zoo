# CLEAN

"CLEAN - CLEAN UP DIRECTORY" (Michael A. Heathman, SUMEX 5/75): goes
through the connected directory file by file, shows pages and the create,
write and read dates, and takes one-letter commands for each (D delete,
U undelete, A archive, R reset archive, ^ back one, B begin, Q quit, E
exec, ? help, RETURN next).

* Source: `tenex/cusps/clean.mac` (311 lines).  (IMSSS `clean.sav.1` is a
  different program, in SAIL: `clean.sai.1`.)
* Build: MACRO 53A, LOADER 57, `SSAVE 0 777`.  No edits.  About 35 s.
* Check: the header, the first file of GUEST's directory (`CLEAN.MAC;1`
  with its page count and three dates in mm/dd/yy form), then Q.
* Not checked: D/U/A (the archive bits are 1.34's FDB backup word; 1.34
  has no archiving system to act on them).

RESULT: DONE
