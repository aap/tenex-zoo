# OSNDMS: SNDMSG of Durham, 18 Mar 1974 (MACRO)

Source: `tenex/cusps/osndms.mac` (`<DURHAM>SNDMSG.MAC;8`, 18 Mar 1974; also
`<SOURCES>SNDMSG.MAC;19` of 21 Mar 1973 by Johnson, Clements, Tomlinson, and
"PJ" of I4-TENEX 1973).  The historical second SNDMSG: the last version before Sussmann's
queueing work of May-Aug 1974.  Installed as `<SUBSYS>OSNDMS.SAV`, beside SNDMSG.SAV.

## What distinguishes it from the installed SNDMSG (Hedberg, 20 May 1975, from the edit histories)
Lacks: queueing of mail (default "queue" of Jul 1974, the Q/S/?/RETURN question
after the message, and the "mail queued" reassurance), the cc prompt,
`HOST NOT RESPONDING` wording, "address mail to arbitrary existing files",
the `*FILES` omission from headings, the colon after group names, bit flags in the
header line for MAILER, `^B` question looping, ADDMSG as a stand-alone entry, the
SUMEX Data Media code.  Has: `^<file-name>` to include a file in a
CTRL-B file (Mar 1974), "GRIPE" to a specific file, logging to `<OPERATOR>SNDMSG.LOG` (Jun 1973).
It prompts `Users:`, `Subject:`, `Message (? for help):` and delivers at once (`GUEST -- ok`);
the header it writes says `Re:`.

## Recipe
`MACRO` (`*OSNDMS_OSNDMS`), `LOADER`, `SSAVE 0 777 OSNDMS.SAV`; 39 s;
`NO ERRORS DETECTED`; no edits.  No `START` before SSAVE: the entry
vector comes from `END XWD EVECL,ENTVEC` (a first try with `@START`, as the
installed SNDMSG is built, hangs: the program starts and asks for users).

## Check
GUEST runs it, sends to GUEST with a subject and one line, and TYPEs `MESSAGE.TXT`: the
message, with `From: GUEST` and `Re:   OSNDMS CHECK`, and the text.

RESULT: DONE
