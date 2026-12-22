# GROUPS

"GROUPS" (edit by Hedberg, 1975; SUMEX): lists the TENEX user and directory
*group* memberships of all directories: who belongs to which group.

**How to use it.**  `@RUN GROUPS` (as WHEEL or OPERATOR: `@ENABLE` first).  It asks `Where do
you want the output to go ?` (a GTJFN for an output file, RETURN twice or `TTY:`
for the terminal), enables all capabilities it may have, and walks directory
numbers 1 upward with DIRST (up to 600), calling GTDIR for each
to read two words of its parameter block: the user-group word and the
directory-group word (36 bits, one per group number 0-35).  It sorts them
into the groups and prints two columns, `User groups by name` and
`Directory groups by name`, each a list of `directory --- group numbers`, then
the members of each group, group by group.  GTDIR of another user's directory
is privileged: for others the program ends with the monitor's message.

* Source: `tenex/cusps/groups.mac` (200+ lines, `SEARCH STENEX`; it keeps its lists after the
  symbol table, so the saved file needs the symbols: location 116 is used).
* Build (`build.rcp`): MACRO; LOADER; `SSAVE 0 777 GROUPS.SAV`: no errors, no
  undefined, 28 s.  No edits.
* Check (`test.exp`), as GUEST: the question, `TTY:`, `Gathering the existing directory
  names and their group information.` and then the refusal
  `ILLEG INST ... - JSYS ERROR: GTDIR: WHEEL or OPER spec cap not enabled` (the
  program has no error handling: the failed JSYS is an illegal instruction).  PASS.
* Privileged run (OPERATOR, `@ENABLE OPERATOR`, private network, not in `test.exp`):
  `Gathering ...`, `Now sorting the groups.`, the two headings
  (`Directory groups by name`, `User groups by name`) and the two headings of the member lists;
  the lists themselves are empty: no directory of System C is in a group.
  The output is cut at the column where the second heading wraps (the
  program assumes a wide terminal).

RESULT: DONE
