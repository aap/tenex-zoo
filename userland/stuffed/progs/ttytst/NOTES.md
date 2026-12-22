# TTYTST

"TTYTST" (R. S. Tomlinson; no date in the source): a terminal test program, to
look at a new display or a teletype for faults.  Undocumented otherwise.

**How to use it.**  `@RUN TTYTST` on the terminal to be tested; no prompt.  It runs
nine tests one after the other, each about three pages (58 lines of 72 columns): Character
test (grid of letters, digits and punctuation in three-character groups, then
long lines), Linefeed test (a backslash on each line), Carriage return test
(lines of growing length), Space test, Carriage/space test, Text Output Test
(the whole ASCII range shifting by one per line; upper case only unless
the terminal's mode says lower case), Carriage Return Test (runs of
characters of different lengths), Normal Text Output (nursery rhymes), and
Input-Output Test: type text (control-Q deletes a line, control-A a character,
control-R retypes), end with control-D; the program then prints the text
over and over.  Control-backslash (ATI character 28, channel 1) is the interrupt: it
flushes the terminal and skips to the next test (in the input-output test it
should print `Input:` and start again; seen not to work there on 1.34: the
character is taken as text, since that test changes the echo table with SFCOC).
Control-C leaves; after the endless echo it takes minutes to be
noticed because of the output backlog.

* Source: `tenex/cusps/ttytst.fai` (FAIL, 6444 bytes).
* Build (`build.rcp`): FAIL 12, LOADER `TTYTST$`, `SSAVE 0 777 TTYTST.SAV`.
  No errors, program break 1265, absolute break 120010 (its variables are at
  100000).  About 30 s.
* Edits: none.
* Check (`test.exp`): the program runs through all nine tests by itself;
  the check sees the nine headings in order and some of the patterns (`ABCABC...`, the
  Normal Text rhyme), then the input-output prompt, and control-C.  The echo of
  typed text (`HELLO TENEX` repeated) was seen in a trial run but is not in the
  check, because of the flood it makes.  PASS (about 2 minutes: the tests are long
  at the terminal's speed).

RESULT: DONE
