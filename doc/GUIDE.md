# Getting started with TENEX in the zoo

A first session on the two systems of this repository: boot, log in, look
around, manage users, edit, assemble, load, debug, move files in and out,
send mail, use the network, rebuild, shut down.

* **System C** (`system-c/`): BBN TENEX 1.34.0, BBN-SYSTEM-C, December 1975.
* **SRI-AI** (`sri-ai/`): SRI-AIC TENEX 1.33.23, May 1975.

A third system, SUMEX-AIM TENEX 1.31.82 of 1977 on a KI10 (`sumex/`), has
an older EXEC and a smaller userland; section 12 says what differs there.

Both have the same userland: EXEC 1.54, TECO, SOS, MACRO 53A, FAIL 12,
LOADER 57, DDT, DUMPER, TELNET, FTP, SNDMSG, READMAIL and a few more
(`userland/README.md` lists every program and where it comes from).
Everything below was typed on System C unless it says SRI-AI; section 11
lists where SRI-AI differs.

## How to read the examples

Every example has two parts.  **Type** is exactly what you press, key by
key; **Screen** is what the terminal shows afterwards, your typing and the
system's answers together.

| Symbol | Key |
|--------|-----|
| `⏎` | RETURN (Enter) |
| `␛` | ESC, which TENEX calls altmode.  The EXEC uses it to finish a word; programs echo it as `$` |
| `⇥` | TAB |
| `^C`, `^E`, `^Z` ... | hold Ctrl and press the letter |
| `␣` | a space, shown only where it matters |

Things that hold everywhere:

* You may type in lower case.  The terminals are in upper-case mode, so the
  EXEC and the programs echo upper case, and text you type into a file is
  stored in upper case (see section 5 to turn this off).
* Passwords are not echoed (except in `CREATE`, section 4).  Where a
  password was typed, the screen shows a gap.
* A space between the parts of a command is always enough.  ESC instead of
  the space makes the EXEC complete the word and print a hint in
  parentheses, for example `(PASSWORD)`; nice, never needed.  If ESC cannot
  complete a word because it is ambiguous, the terminal beeps and nothing
  else happens: type more letters.
* `?` at any point in a command lists what may come next.
* If the EXEC answers ` ?` at the end of a line, it did not understand and
  the command is gone; type it again from the start.
* Correcting typing mistakes:

  | Key | Does | Echoes |
  |-----|------|--------|
  | `^A` | deletes the last character | `\` and the character |
  | `^W` | deletes the last word | `_` |
  | `^X` | deletes the whole line, new prompt | `^X` |
  | `^R` | retypes the line | the line again |
  | DELETE (rubout) | cancels the command | `XXX` |

  Backspace (`^H`) is not a correction key: the EXEC answers `^H ?`.
  Control-U is not either; it is best avoided in the EXEC.
* `^C` gets you back to the EXEC from any program (sometimes twice).

## 1. Setting up, installing, booting, shutting down

### Setting up and installing

    ./setup.sh                  once: submodules, simulator, host tools
    system-c/run.sh install     fresh packs for System C, about a minute and a half
    sri-ai/run.sh install       the same for SRI-AI

`install` writes new disk packs (everything on the old ones is lost),
refreshes the file system, makes the users and loads the userland from a
magtape, all by itself.  It ends with OPERATOR logged in and enabled, at
the prompt `!`; the last thing on the screen is

    !DAYTIME
     THURSDAY, NOVEMBER 27, 1975 17:55:48-EST
    !

Users after an install: OPERATOR with password OPERATOR, GUEST with
password SECRET; the account is always `1`.  Shut the system down (below)
before you leave it.

To check an installation, halt it and run `userland/test.sh` (or
`SYSTEM=sri-ai userland/test.sh`): it boots the system, sends and reads
mail, starts TELNET and FTP, and prints a `PASS` line for each.  With both
systems installed and halted, `net/test.sh` tests FTP and mail between them
(section 9).

Only one simulator may use a system's packs at a time.  `PORTOFFSET=n` in
front of any of the commands in this guide moves all TCP and UDP ports by
n, so that two copies of the repository can run on one machine.

### Booting

    system-c/run.sh             boot from the installed packs

It takes about twenty seconds:

    EDDT
    SYSGO1$G

    TENEX RESTARTING, WAIT...
     NO CHECKDISK
    NO AUTOJOBS FILE

    TENEX IN OPERATION

(`SYSGO1$G` is typed to the monitor's debugger by the start-up script: a
start that keeps the file system.)  System C reads the date from its
clock, so nobody is asked for it and no EXEC is running on the console
yet.

Type: `^C`

Screen (the `^C` itself is not echoed):

     BBN-TENEX 1.34.0, BBN-SYSTEM-C (KA10 EMULATOR, SA-10) EXEC 1.54
    @

`@` is the EXEC's prompt.  The date is the host's date 51 years back,
in Eastern time: a session on 27 November 2026 is on 27 November 1975.

### The console and the simulator

The window in which you started `run.sh` is the system's console, the
operator's terminal (TTY10).  It is also the simulator's console:
**Ctrl-\\** stops the simulation and gives simh's prompt `sim>`, where you
attach tapes; `cont⏎` goes back to TENEX.

Right after a boot the first Ctrl-\\ only ends a step of the start-up
script, and the system runs on:

    Simulation stopped, PC: 067551

Press Ctrl-\\ again; then `sim>` comes.  Once you have typed `cont`
yourself, one Ctrl-\\ is enough.  Never press Ctrl-\\ at the `sim>` prompt
itself: simh then dumps core (delete the `core.*` file it leaves).

### Shutting down

Always do this before you leave the simulator, or the last changes may not
be on the disk.  You must be OPERATOR.

Type: `enable operator⏎` `quit⏎` `h` `.`  (no RETURN after `h` and `.`)

Screen:

    @ENABLE 
    !QUIT
    .HALT TENEX.
    .

`ENABLE` wants OPERATOR's password on the line (it is not echoed).
`QUIT` drops into the monitor's "mini-exec", whose prompt is a period;
`h` prints `HALT TENEX` and the `.` confirms.  Then leave the simulator:

Type: Ctrl-\\ (a second time if no `sim>` comes) `q⏎`

Screen:

    Simulation stopped, PC: 067551

    Simulation stopped, PC: 066661
    sim> q
    Goodbye

### More terminals

The DC10 terminal scanner has 8 lines on a TCP port of the host: 12347 for
System C, 12348 for SRI-AI.  In another window:

    telnet localhost 12347

The simulator answers `Connected to the KA-10 simulator DC device, line 1`.

Type: `^C`, wait, then log in as on the console

Screen:

     BBN-TENEX 1.34.0, BBN-SYSTEM-C (KA10 EMULATOR, SA-10) EXEC 1.54
    @LOGIN GUEST  1
     JOB 2 ON TTY1 27-NOV-75 17:12

    @

Each further connection gets the next line (TTY2, ...).  Output comes at
2400 baud, which you will notice with long listings.  Line 0 is taken by
`run.sh` itself: what the monitor prints for the operator there (system
messages, network status, BUGCHKs) goes to `line0.log` in the system's
directory:

    $ tr -d '\r\0\177' < system-c/line0.log | tail -3
    ***** NETWORK ON, IMP ON 204130 27-NOV-75 17:41:39

## 2. Logging in and out; the EXEC

The form is `LOGIN name password account`.

Type: `login operator operator 1⏎`

Screen (the password does not show, so there are two spaces):

    @LOGIN OPERATOR  1
     JOB 1 ON TTY10 27-NOV-75 17:01
     PREVIOUS LOGIN: 27-NOV-75 15:52
    @

The same with ESC instead of the spaces, to see the hints:

Type: `login alice␛wonder␛1⏎`

Screen:

    @LOGIN ALICE (PASSWORD)  (ACCOUNT #) 1
     JOB 1 ON TTY10 27-NOV-75 17:05

    @

What can go wrong:

| You see | Reason |
|---------|--------|
| `@LOGIN ALICE   ?` right after the password, then `@1 ?` | wrong name or password; the rest of the line is taken as a new command.  Type the whole line again |
| ` LOGIN PLEASE` | you typed a command while not logged in |
| ` YOU ARE ALREADY LOGGED IN` | what it says |
| ` [YOU HAVE NEW MAIL]` | not an error: see section 8 |

Logging out:

Type: `logout⏎`

Screen:

    @LOGOUT

    KILLED JOB 1, USER ALICE, ACCT 1, TTY 10, AT 11/27/75 1721
      USED 0:0:4 IN 0:15:17

The terminal now belongs to nobody, and what you type is answered with a
beep.  **Type `^C` and wait for the herald and the `@`** before you log in
again.

### Help and completion

`?` alone lists all commands:

Type: `?`

Screen (shortened):

    @? 
    COMMANDS ARE:
     ACCESS
     ACCOUNT
     ADVISE
     ...
     WHERE
     WIDTH

     SUBSYSTEM NAME
     SAVE FILE NAME
     NUMBER/
     NUMBER\ NUMBER
     ; COMMENT

    @

`?` after a word lists what may follow:

Type: `change ?`

Screen:

    @CHANGE ? ONE OF THE FOLLOWING:
     ACCOUNT
     PASSWORD

     CHANGE

The EXEC then waits for the rest of the command on the reprinted line.
Commands may be abbreviated as long as they stay unique (`dir` for
`DIRECTORY`).  `DSKSTAT`, `DISCUSE` and some others take no argument and
run as soon as you type the space or ESC after them.

### Commands to look around

Type: `systat⏎` `daytime⏎` `version⏎`

Screen:

    @SYSTAT
     TENEX UP 10:53  2 JOBS
     LOAD AV  0.01  0.01  0.01

     JOB TTY  USER      SUBSYS
     1   10   ALICE     EXEC
     0   DET  SYSTEM    SYSJOB

    @DAYTIME
     THURSDAY, NOVEMBER 27, 1975 17:11:50-EST
    @VERSION
     BBN-TENEX 1.34.0, BBN-SYSTEM-C (KA10 EMULATOR, SA-10) EXEC 1.54
    @

Job 0 is the system job; it runs SYSJOB, which runs the network server
NETSER and the mail daemon MAILER.  A program in `<SUBSYS>` is run by
typing its name (`teco`, `macro`, `dumper`, `telnet` ...); so is a save
file in your own directory (`hello` for `HELLO.SAV`); `run file` runs any
save file.  `dskstat` shows your disk use.

`connect name` moves you into another directory without logging out; for
someone else's directory you give its password.  `CONNECT` back to your
own needs none.

Type: `connect alice␛rabbit⏎` `dir⏎`

Screen:

    @CONNECT ALICE (PASSWORD) 
    @DIR

       <ALICE>
     HELLO.TXT;3
     OLD.TXT;1

    @

## 3. Files

File names are `<DIRECTORY>NAME.EXT;VERSION`.  Writing a file makes a new
version; without a version number you get the newest when you read.  A
user and a directory are the same thing.

The examples below start from a file `HELLO.TXT` with the two lines
`HELLO, WORLD.` and `SECOND LINE.`, typed with TECO as in section 5, and
use these commands:

    dir                       your directory;  dir <subsys>  another one;  dir <*>  all
    type file                 print a file (with a page heading)
    copy from to              copy; to TTY: prints a file plainly
    delete file               mark as deleted ...
    undelete file             ... bring it back ...
    expunge                   ... or make it final
    rename from to
    protection file number

`COPY`, `RENAME` and `SSAVE` print `[New file]`, `[New version]` or
`[Old version]` and **wait for a RETURN** to confirm.  Anything else typed
there is answered with ` ?` for each character, and the next RETURN still
confirms.

Type: `copy hello.txt hello.bak⏎` `⏎` `copy hello.bak hello.txt⏎` `⏎` `dir⏎`

Screen:

    @COPY HELLO.TXT HELLO.BAK [New file]
    @COPY HELLO.BAK HELLO.TXT [New version]
    @DIR

       <ALICE>
     HELLO.TXT;2,1
        .BAK;1

    @

`HELLO.TXT;2,1` means versions 2 and 1 of `HELLO.TXT`; `.BAK` below it is
`HELLO.BAK`.  `dir,⏎` (with a comma) takes subcommands, one per line, an
empty line ends them; `?` lists them (`VERBOSE`, `PROTECTION`, `DELETED`,
`SIZE`, `TIMES` ...):

Type: `dir,⏎` `verbose⏎` `⏎`

Screen:

    @DIR,
    @@VERBOSE
    @@

       <ALICE>
                                    PGS  WRITE     READ      AUTHOR

     HELLO.TXT;2;P775200;A1           1  27-NOV-75  NOT READ ALICE
            ;1;P775200;A1             1  27-NOV-75 27-NOV-75 ALICE
        .BAK;1;P775200;A1             1  27-NOV-75 27-NOV-75 ALICE

    @

**Printing a file.**  `TYPE` formats a listing for the terminal: a heading
line with name, date and page number, then the text, then empty lines to
the end of a 66-line page.  For just the text, copy the file to the
terminal:

Type: `copy hello.txt tty:⏎` `⏎`

Screen:

    @COPY HELLO.TXT TTY: [OK]
    HELLO, WORLD.
    SECOND LINE.
    @

**Deleting.**  `DELETE` without a version number deletes the **oldest**
version, and `UNDELETE` without one tries the newest:

Type: `delete hello.txt⏎` `dir⏎` `undelete hello.txt⏎` `delete hello.bak⏎` `expunge⏎` `dir⏎`

Screen:

    @DELETE HELLO.TXT
    @DIR

       <ALICE>
     HELLO.TXT;2
        .BAK;1

    @UNDELETE HELLO.TXT
     NOT DELETED
    @DELETE HELLO.BAK
    @EXPUNGE
    @DIR

       <ALICE>
     HELLO.TXT;2

    @

Deleted files still use disk space and come back with `UNDELETE` until
`EXPUNGE` removes them for good; here version 1 and `HELLO.BAK` are gone.
ESC shows which version the EXEC picks before you press RETURN.  After
`copy hello.txt hello.txt⏎` `⏎` (which makes version 3):

Type: `delete hello.txt␛⏎` `undelete hello.txt␛⏎` `undelete hello.txt;2⏎` `rename hello.txt;2 old.txt⏎` `⏎` `dir⏎`

Screen:

    @DELETE HELLO.TXT;2 
    @UNDELETE HELLO.TXT;3 
     NOT DELETED
    @UNDELETE HELLO.TXT;2
    @RENAME HELLO.TXT;2 OLD.TXT [New file]
    @DIR

       <ALICE>
     HELLO.TXT;3
     OLD.TXT;1

    @

**Protection.**  A file's protection is six octal digits: two each for the
owner, the owner's group and everybody else.  Within the two digits, 40
allows reading, 20 writing, 10 executing.  New files get 775200: all for
you, read and execute for your group, nothing for others.
`protection old.txt 775252⏎` makes `OLD.TXT` readable by everybody;
`dir,⏎ protection⏎ ⏎` shows it as `OLD.TXT;1;P775252`.

A directory has a protection of its own, and here it is 776000 for every
user: others may not even look up a file in it, whatever the file's
protection says.  GUEST reading ALICE's files then gets

    @COPY <ALICE>OLD. ?  TTY:
     ?

OPERATOR can change it (section 4: `^E CREATE ALICE,` and the subcommand
`PROTECTION 777760`, where 40 is "look up files" and 20 "open files").
Afterwards:

    @COPY <ALICE>OLD.TXT TTY: [OK]
    HELLO, WORLD.
    SECOND LINE.
    @COPY <ALICE>HELLO.TXT TTY: [OK]
     READ PROTECT VIOLATION FOR FILE <ALICE>HELLO.TXT;3
    @

With 777740 (look up, but not open) the EXEC prints
`JSYS ERROR RETURN IN EXEC` and `MESSAGE NOT FOUND FOR ERROR 600146`
instead; 600146 is OPNX23, "directory access does not permit opening
files", which the error message file on the system does not know.

## 4. Administration

OPERATOR is a "wheel": a user who may use privileges.  They are off until
you enable them, and the prompt then changes from `@` to `!`.

Type: `enable␛operator⏎`

Screen:

    @ENABLE (PASSWORD) 
    !

`ENABLE` is not in the `?` list, and in EXEC 1.54 it wants the user's
password.

### Adding a user

The privileged commands are typed after a **Ctrl-E**, which shows nothing.
`^E` followed by `?` lists them: CREATE, CYCLE, DISK, EDDT, INITIALIZE, K,
LIMIT, LOAD, NETWORK, OFFLINE, ONLINE, PAUSE, PERMIT, PRINT, PROCEED,
PROHIBIT, SET, SYSTEM, TRAPS, UNLOAD.  (After the list the EXEC goes on
with the same command, on a line without a prompt.)

A user is a directory, made with `CREATE name password`.  The EXEC then
asks for the "superpassword", which is `GUESS` (not echoed).

Type: `^E` `create alice wonder⏎` `guess⏎`

Screen:

    !CREATE ALICE [NEW] WONDER
     [SUPERPASSWORD:] 
     [DON'T FORGET TO UPDATE USER-ACCOUNT DATA]
    !

The new password (`WONDER`) is echoed here; `[NEW]` says the name did not
exist yet.  A plain `!` at the end means it worked.  The new user has a
disk limit of 250 pages.  What can go wrong:

| You see | Reason |
|---------|--------|
| `PASSWORD REQUIRED FOR NEW NAME UNLESS FILES-ONLY` | RETURN straight after the name: the password belongs on the same line |
| ` ?` as you type the space after `CREATE` | no Ctrl-E in front, or not enabled (prompt `@`, not `!`) |

**Changing a user's settings.**  A comma after the name gives subcommands
(prompt `!!`, `?` lists them: `DISK`, `PROTECTION`, `DEFAULT`, `WHEEL`,
`OPERATOR`, `LIST`, `KILL` ...).  An empty line ends them, and a RETURN to
`[CONFIRM]` makes the change.

Type: `^E` `create alice,⏎` `guess⏎` `list⏎` `disk 1000⏎` `⏎` `⏎`

Screen:

    !CREATE ALICE,[OLD] 
     [SUPERPASSWORD:] 
    !!LIST
     DISK LIMIT 250
     DIRECTORY NUMBER 7
     DEFAULT FILE PROTECTION: 500000775200
     DIRECTORY PROTECTION: 500000776000
     OTHER FILE RETENTION SPECIFICATIONS 0

    !!DISK 1000
    !!
     [CONFIRM] 
    !

The directory protection of section 3 is changed the same way, with
`protection 777760⏎` instead of `disk 1000⏎`.

### Changing a password

Every user changes his own with `CHANGE PASSWORD`: the directory, the old
password, the new one twice.

Type: `change password alice␛wonder␛rabbit␛rabbit␛⏎`

Screen:

    @CHANGE PASSWORD ALICE (FROM PASSWORD)  (PASSWORD)  (PASSWORD)  
    @

(Logging in with the new password, and `CONNECT ALICE` with it from
another job, were tried afterwards.  Setting the password of another user
as OPERATOR, without knowing the old one, was not tried.)

### Listing all users and directories

There is no ULIST here.  `dir <*>` lists every directory with its files:

    !DIR <*>

       <SYSTEM>
     BUGTABLE.BBN-SYSTEM-C;13400
     DIRECTORY.;1
     ...
       <PMFDIR0>

       <SUBSYS>
     CCL.SAV;1
     ...
       <OPERATOR>

       <ACCOUNTS>
     FACT.  ;1

       <GUEST>

       <ALICE>

    !

`<SYSTEM>DLUSER` writes all users with their parameters (encrypted
passwords, disk limits, capabilities, protections) into a text file; the
install made the users from such a file, `<SYSTEM>USERS.TXT`.

Type: `run <system>dluser⏎` `d` `users.txt⏎` `⏎`

Screen:

    !RUN <SYSTEM>DLUSER

    DUMP OR LOAD? D
    FILE: USERS.TXT [New file]


    DONE.
    !

### Disk usage

Type: `dskstat` (it runs as soon as you type the space or RETURN)

Screen:

    !DSKSTAT 
     2 TOTAL PAGES IN USE - 4096 ALLOWED, 2 UNDELETED, 0 DELETED
     SYSTEM TOTAL: 186540 PAGES LEFT, 705 USED
    !

The numbers are for the connected directory (`CONNECT` to look at
another) and for the whole disk: System C's five 3330 packs hold about
187,000 pages.

### Shutting down

See section 1: `enable operator`, `quit`, `h`, `.`.

## 5. Editing

### TECO

TECO's prompt is `*`.  Commands are letters; text follows the command and
is ended by ESC.  **In this TECO one ESC ends the command line and
executes it at once** (other TECOs want two); inside a command line,
Ctrl-D ends a text argument where other TECOs use one ESC.  Both are
echoed as `$`.

Creating a file: `i` inserts everything up to the ESC, RETURNs included.
The program used in section 6 (`⇥` is TAB):

Type: `teco⏎`, then `i⇥TITLE HELLO⏎` and the other lines, each ended by
`⏎`, then `␛`

Screen:

    @TECO
    TECO 1.29 16-NOV-1858

    *I      TITLE HELLO
            SEARCH STENEX
    START:  RESET
            HRROI 1,MSG
            PSOUT
            AOS COUNT
            HALTF
            JRST START
    COUNT:  0
    MSG:    ASCIZ /HELLO FROM TENEX
    /
            END START
    $
    *

(The date in TECO's herald is wrong; it does not matter.)  Writing it out:
`;u` is "write to file", `;h` leaves TECO.

Type: `;u␛` `hello.mac⏎` `⏎` `;h␛`

Screen:

    *;U$

    OUTPUT FILE: HELLO.MAC [New file]
    *;H$
    @

(The first RETURN ends the name and TECO prints `[New file]`; the second
confirms.)

Changing a file: `;y` reads one in.  Here line 2 is removed and a word
added, and the result is written to a new file:

Type: `teco⏎` `;y␛` `hello.mac⏎` `⏎` `j2t␛` `lkht␛` `jsTENEX^Di AGAIN^D0tt␛` `;u␛` `hello.fai⏎` `⏎` `;h␛`

Screen:

    *;Y$

    INPUT FILE: HELLO.MAC [Confirm]
    154 CHARS
    *J2T$
            TITLE HELLO
            SEARCH STENEX
    *LKHT$
            TITLE HELLO
    START:  RESET
            HRROI 1,MSG
            PSOUT
            AOS COUNT
            HALTF
            JRST START
    COUNT:  0
    MSG:    ASCIZ /HELLO FROM TENEX
    /
            END START
    *JSTENEX$I AGAIN$0TT$
    MSG:    ASCIZ /HELLO FROM TENEX AGAIN
    *;U$

    OUTPUT FILE: HELLO.FAI [New file]
    *;H$
    @

`j` goes to the top, `nt` types n lines, `l` moves down a line, `k` kills
a line, `ht` types the whole buffer, `s` searches, `i` inserts, `0tt`
types the current line around the pointer, `d` deletes a character.

**Lower case.**  To keep lower case in what you type, say `no raise⏎` at
the EXEC first (for the rest of the session).  Then `iMixed Case⏎␛` `ht␛`
in TECO shows `Mixed Case`.

### SOS

SOS works too.  It asks for the file at its `#`, keeps line numbers (MACRO
accepts the numbered file), and has no help file (`H` answers `I CAN'T HELP
YOU`).

Type: `sos⏎` `hello.mac⏎` `⏎` `p300:400⏎` `i350⏎` `⇥JFCL⇥⇥;DOES NOTHING⏎` `p300:400⏎` `e⏎`

Screen:

    @SOS
    TENEX SOS  7-JUN-74
    TYPE /H FOR OPTIONS

    #HELLO.MAC [Confirm]

    TYPE H FOR HELP
    *P300:400
    00300   START:  RESET
    00400           HRROI 1,MSG
    *I350
    00350           JFCL            ;DOES NOTHING
    *P300:400
    00300   START:  RESET
    00350           JFCL            ;DOES NOTHING
    00400           HRROI 1,MSG
    *E
    @

`p` alone prints a screenful, `pn:m` lines n to m; `in` inserts lines from
number n on until ESC, or, as here, until there is no number left before
the next line; `e` writes the file as a new version and ends.

## 6. Writing, assembling, loading, running, debugging

The program `HELLO.MAC` of section 5 prints a line with the JSYS PSOUT
(string pointer in AC 1), counts its runs in `COUNT` and stops with
HALTF.  `SEARCH STENEX` gives MACRO the JSYS names (`<SUBSYS>STENEX.UNV`).

**Assemble.**  MACRO's prompt is `*`; a command is `output_input` (`_` is
the underscore, an old left arrow).  It stays in MACRO for the next
command; leave with `^C`.

Type: `macro⏎` `hello_hello⏎` `^C`

Screen:

    @MACRO

    *HELLO_HELLO

    NO ERRORS DETECTED

    PROGRAM BREAK IS 000013
    CPU TIME USED 00:00.000

    6K CORE USED

    *^C
    @

That made `HELLO.REL`.

**Load.**  ESC after the file name ends the list and makes the loader
finish.

Type: `loader⏎` `hello␛`

Screen:

    @LOADER
    *HELLO$

    HELLO 1K CORE, 833 WORDS FREE 
    LOADER USED 4+5K CORE

    EXIT.
    ^C
    @

(The `^C` is printed by the system.)  The program is now in memory.

**Run and save.**  `SSAVE` wants the first and last page (this program
fits in page 0) and a name; `.SAV` is added.

Type: `start⏎` `ssave 0 0 hello⏎` `⏎` `hello⏎`

Screen:

    @START
    HELLO FROM TENEX
    @SSAVE 0 0 HELLO [New file]
    @HELLO
    HELLO FROM TENEX
    @

`run hello` does the same as `hello`; `get hello.sav` loads without
starting.  `SAVE` writes the older kind of save file, by addresses:
`save 20 777 hello2.sav⏎` `⏎`.  (Give the extension yourself: ESC on a new
file name without one is answered with ` ?`.)

**Debug.**  The EXEC command `ddt` puts the debugger (UDDT) into the
address space of the program you have loaded, with the symbols from the
loader.  DDT prints no prompt and reacts to single keys, mostly without
RETURN.

Type: `get hello.sav⏎` `ddt⏎` `start+2␛b` `start␛g` `count/` `⏎` `␛p`

Screen:

    @GET HELLO.SAV
    @DDT

    START+[_HELLO$:START]2$B   START$G[_HELLO$:START]
    $1B>>HELLO&START+2/   PSOUT
       COUNT/[_HELLO$:COUNT]   1   
    $P
    HELLO FROM TENEX
    @

`start+2␛b` sets breakpoint 1 on the third instruction, `start␛g` starts
the program, which stops at the breakpoint before executing PSOUT
(`$1B>>`).  `count/` shows a cell (1, because the file was saved after one
run), `⏎` closes it, `␛p` proceeds; the program prints its line and halts
back to the EXEC.  While you type a symbol DDT shows the module it found
it in, like `[_HELLO$:START]`.

**The same with FAIL.**  FAIL knows the JSYS names without a `SEARCH`;
`HELLO.FAI` from section 5 is the program without that line.

Type: `fail⏎` `hello_hello⏎` `^C` `loader⏎` `hello␛` `start⏎`

Screen:

    @FAIL

    *HELLO_HELLO
    <ALICE>HELLO.FAI;1
    PROGRAM BREAK   000014' 
    ELAPSED CPU TIME 0:00.050 

    *^C
    @LOADER
    *HELLO$

    HELLO 1K CORE, 356 WORDS FREE 
    LOADER USED 4+5K CORE

    EXIT.
    ^C
    @START
    HELLO FROM TENEX AGAIN
    @

(FAIL wrote `HELLO.REL;2`; the loader takes the newest.)

## 7. Getting files in and out

Three ways, all usable by an ordinary user: DUMPER magtapes, DECtapes, and
(SRI-AI only) the line printer.  The host tools are in `ext/tools`
(built by `setup.sh`).  The examples use a directory `/var/tmp/x` on the
host; tape images may be anywhere.

### Magtape with DUMPER

DUMPER is BBN's "MINI-DUMPER" of April 1971; the drive is a 7-track TM10,
unit 0.

**Out.**  At `sim>` (Ctrl-\\, section 1): `attach mta0 /var/tmp/x/out.tap⏎`
(a new file) `cont⏎`.  Then, as ALICE:

Type: `dumper⏎` `d` `alice files⏎` `0`

Screen:

    @DUMPER

    MINI-DUMPER  13 APRIL 71

    DUMP, LOAD, CHECK, OR SINGLE? D
    TYPE IDENTIFICATION INFO: ALICE FILES

    TYPE MAG TAPE UNIT NUMBER: 0


    MINI-DUMP TAPE # 1      ALICE FILES     THURSDAY, 27-NOV-75 1726


    ALICE                 11 PAGES

    TOTAL FILES DUMPED = 9
    TOTAL PAGES DUMPED = 11[LPT: Busy-

DUMPER now wants to print its listing, and System C has no line printer:
it waits at `[LPT: Busy-` for ever.  Type `^C` (twice if the first does
not bring the `@`); the tape is complete, and the listing is left in your
directory as `MINI-DUMP.LISTING`.  An enabled OPERATOR is asked more
questions (a whole-disk dump).

At `sim>`: `detach mta0⏎` `cont⏎`.  On the host, convert the 7-track image
to the 9-track form the tools read, list it, extract it:

    $ T=$PWD/ext/tools          (in the top directory of the repository)
    $ $T/cat36 -Wtape7 -Xtape /var/tmp/x/out.tap > /var/tmp/x/out9.tap < /dev/null
    $ $T/mini-dumper -t -f /var/tmp/x/out9.tap
    006: 064241505232 format
    DUMPER tape #1, 

    MINI-DUMP TAPE # 1	ALICE FILES	THURSDAY, 27-NOV-75 1726
     <ALICE>HELLO.TXT;3                      1975-11-27 22:07:03    1 29(7)
     <ALICE>HELLO.MAC;1                      1975-11-27 22:13:47    1 154(7)
     ...
    $ $T/mini-dumper -x -Wascii -C /var/tmp/x -f /var/tmp/x/out9.tap

Files land in `/var/tmp/x/alice/hello.mac.1` and so on.  Text files come
out as text with CR LF line ends; others as 36-bit words, five bytes each.

**In.**  On the host, put the files under a directory named like the
TENEX directory (lower case), text files with CR LF line ends, and write
the tape:

    $ mkdir -p /var/tmp/x/in/alice
    $ printf 'NOTES FROM THE HOST.\nSECOND LINE.\n' | sed 's/$/\r/' > /var/tmp/x/in/alice/NOTES.TXT
    $ ( cd /var/tmp/x/in && $T/mini-dumper -c0f ../in.dmp alice/* )
    $ $T/cat36 -Wtape -Xtape7 /var/tmp/x/in.dmp > /var/tmp/x/in.tap < /dev/null

(`userland/mktape.sh` and `system-c/mksrc.sh` do the same for the
install and rebuild tapes.)  At `sim>`: `attach -r mta0 /var/tmp/x/in.tap⏎`
`cont⏎`.  Then:

Type: `dumper⏎` `l` `n` `y` `0` `n`

Screen:

    @DUMPER

    MINI-DUMPER  13 APRIL 71

    DUMP, LOAD, CHECK, OR SINGLE? L
    SPECIFIC USERS? N
    INTO SAME DIRECTORY(S)? Y
    TYPE MAG TAPE UNIT NUMBER: 0

    Saveset name

    MOUNT NEXT TAPE IF ANY, TYPE C WHEN READY. TYPE N IF NO MORE: N

    DONE.
    @

(`Saveset name` is the label mini-dumper wrote.)  `NOTES.TXT` is now in
`<ALICE>`.  Files loaded this way carry the host's date, in 2026.

### DECtape

At `sim>`: `attach dt1 /var/tmp/x/in.dta⏎` `cont⏎`, where the image is made
on the host with `tendmp` (names at most 6.3 characters; any one file
will do to get an image that can then be written):

    $ ( cd /var/tmp/x/in/alice && $T/tendmp -T -L IN -c /var/tmp/x/in.dta NOTES.TXT )

Type: `mount dta1:⏎` `dir dta1:⏎` `copy dta1:notes.txt notes2.txt⏎` `⏎` `copy hello.mac dta1:⏎` `⏎` `dir dta1:⏎` `unmount dta1:⏎`

Screen:

    @MOUNT DTA1:
    @DIR DTA1:

       DTA1:
     573 FREE BLOCKS
     NOTES.TXT

    @COPY DTA1:NOTES.TXT NOTES2.TXT [New file]
    @COPY HELLO.MAC DTA1: [New file]
    @DIR DTA1:

       DTA1:
     572 FREE BLOCKS
     HELLO.MAC
     NOTES.TXT

    @UNMOUNT DTA1:
    @

Wait for the `@` after `UNMOUNT` before `detach dt1` at `sim>` (simh says
`DT1: writing buffer to file`), then on the host

    $ mkdir /var/tmp/x/dt && cd /var/tmp/x/dt && $T/tendmp -x ../in.dta

gives `hello.mac` and `notes.txt` (text, CR LF).

### The line printer

System C has none: `list file⏎` stops at `[LPT: Busy-`, and `^C` ends it.
SRI-AI has one, and its output goes to `sri-ai/printer.txt`: `list
<system>sysjob.run⏎` appends a banner (lines of the user name between
form feeds and NULs) and the file with a heading:

    ;  <SYSTEM>SYSJOB.RUN;1   FRI 27-NOV-2026 10:45AM     PAGE 1
    RUN <SYSTEM>NETSER
    RUN <SUBSYS>MAILER

`printer.txt` keeps growing until the next install (DUMPER listings of
rebuilds land there too).

## 8. Mail on one system

SNDMSG sends, READMAIL reads; mail goes to the receiver's
`MESSAGE.TXT`.  SNDMSG asks for receivers (`To`, `cc`, each ended by
RETURN, empty for none), a subject, and the text, which ends with `^Z`; a
RETURN to the last question sends it.

Type: `sndmsg⏎` `guest⏎` `⏎` `lunch⏎` `meet me at noon.⏎` `^Z` `⏎`

Screen:

    @SNDMSG

    To (? for help): GUEST

    cc (? for help): 

    Subject: LUNCH

    Message (? for help):
    MEET ME AT NOON.
    ^Z

    Q,S,?,carriage-return: 

    GUEST -- ok
    @

The receiver sees ` [YOU HAVE NEW MAIL]` at his next login, and the EXEC
repeats it now and then while the mail is unread.  As GUEST:

Type: `readmail⏎` `⏎`

Screen:

    @READMAIL
    READMAIL 
    TYPE ? FOR HELP
    *
    Date: 27 NOV 1975 1719-EST
    From: ALICE
    Subject: LUNCH
    To:   GUEST

    MEET ME AT NOON.
    -------
    @

A RETURN prints the mail that came since you last read; `?` at the `*`
explains `D` (from another date), `F`, `O` and `R`.  With nothing new it
says `No recent messages.`

## 9. The network

Each system has BBN's IMP interface.  `net/` runs two IMPs, with the
original IMP program on a simulated Honeywell 316, joined by a modem line:
System C is host 3 on IMP 49 (BBN-TENEX, host 241), SRI-AI host 1 on
IMP 2 (SRI-AI, host 66).  Both systems must be installed.

Everything at once, in a tmux session `arpanet` (windows `imp49`,
`system-c`, `imp2`, `sri-ai`; Ctrl-B n goes to the next window, Ctrl-B d
detaches, `net/arpanet.sh` again attaches):

    net/arpanet.sh
    net/arpanet.sh stop       halts both systems properly and stops the IMPs, about 1.5 minutes

`stop` types into the consoles: it logs in as OPERATOR where nobody is
logged in, does `ENABLE OPERATOR`, `QUIT`, `H`, `.` and leaves each
simulator.  A console that is inside TELNET must be brought back to its
EXEC first.

By hand, each in a terminal of its own, in any order:

    net/imp.sh 49
    net/imp.sh 2
    system-c/run.sh net
    sri-ai/run.sh net

Stop an IMP with Ctrl-E and `q⏎`.  Nothing needs to be typed to start the
network: about half a minute after the boot each monitor logs to
`line0.log`

    ***** NETWORK ON, IMP ON 204130 27-NOV-75 17:41:39

(System C also logs a BUGNOTE `CAN'T FIND LT ENTRY FOR OUTPUT MESSAGE`
then; it did no harm.)  A system that is stopped and started again
rejoins by itself.

Be patient.  When all four were started within a minute (as
`arpanet.sh` does), the first TELNET connection came at once.  When one
IMP and its system had been running alone for a while before the other
two were started, TELNET answered `... is incomplete, because host is
disconnected.` for several minutes, and later connections took up to two
minutes to complete.  Start one attempt and wait for its answer: attempts
typed ahead while one is pending made the monitors log `IMPBUG ... RECD
CTL MSG FOR UNKNOWN LINK` and `RECD NCP ERR` and fail with `host is
rejecting`.  A system cannot TELNET to itself (`host is disconnected`).

### TELNET

On System C, logged in:

Type: `telnet⏎` `sri-ai⏎`, then log in as usual

Screen:

    @TELNET

    User Telnet 3.5 14-Jun-74.  Type HELP<cr> for help.
    #SRI-AI is complete.#

     SRI-AIC Tenex 1.33.23, SRI-AI (KA10 EMULATOR) EXEC 1.54
    @LOGIN GUEST  1
     JOB 1 ON TTY20 27-NOV-75 23:43
     PREVIOUS LOGIN: 27-NOV-75 21:49
    @SYSTAT
     TENEX UP 1:36  2 JOBS
     LOAD AV  0.07  0.02  0.01

     JOB TTY  USER      SUBSYS
     1   20   GUEST     EXEC
     2   10   NOT LOGGED IN   EXEC
     0   DET  SYSTEM    SYSJOB

    @

You are now on SRI-AI, on network terminal TTY20.  The host names are
those of `userland/hosts.txt`: from SRI-AI, System C is `bbn-tenex` (or
`bbnc`, `bbn-system-c`); BBN's other TENEXes, `bbn-tenexa`,
`bbn-tenexb` and `bbn-tenexd`, are in the table too, but not part of this
repository.

Leaving: log out on the far side and **wait for its logout message**,
then `^Z` (TELNET's escape character) gives TELNET's `#`; `disconnect`
closes the connection, `quit` leaves TELNET.  `?` at `#` lists all
commands and the known hosts.

Type: `logout⏎` (wait) `^Z` `disc␛⏎` `quit⏎`

Screen:

    @LOGOUT

    LOGOUT JOB 1, USER GUEST, ACCT 1, TTY 20, AT 11/27/75 2343
      USED 0:0:0 IN 0:0:16

    #DISConnect 1 
    #QUIT 
    @

TELNET completes `disc` to `DISConnect` and adds the number of the
connection.  `^C` at TELNET's `#` also leaves it, even while a connection
attempt is pending.  (SRI-AI says `LOGOUT JOB`, System C `KILLED JOB`.)  A `^Z` typed before
the far side has finished logging out leaves the remote job behind for a
while; it went away by itself after a minute or two.  The other direction
works the same: on SRI-AI `telnet⏎` `bbn-tenex⏎` gives
`#BBN-TENEX is complete.#` and System C's herald.

### FTP

Each system runs BBN's FTP server, FTPSRV 1.43 of May 1975, built here
from its source (`userland/README.md`); SYSJOB starts it at every boot.
FTP is the user side.  On System C, logged in as GUEST, with a file
`HELLO.TXT` (made with `COPY TTY: HELLO.TXT`, section 3): connect by typing
the host name at FTP's `*`, log in on the other side, send the file there,
get it back under another name, list the directory there, and leave.  The
password is not echoed; `SEND` and `DIR` want a RETURN for `[Confirm]`,
`GET` one for `[New file]`.

Type: `ftp⏎` `sri-ai⏎` `login guest secret 1⏎` `send hello.txt⏎` `⏎`
`hello.txt⏎` `get hello.txt⏎` `back.txt⏎` `⏎` `dir⏎` `tty:⏎` `⏎` `bye⏎`
`quit⏎`

Screen (from a system where GUEST had made `HELLO.TXT` twice before):

    @FTP
    BBN-TENEX FTP User process 1.22.0
    *SRI-AI
     Connection opened
     Assuming 36-bit connections, Paged transfers.

    *< SRI-AI FTP Server 1.43.0.0 - at FRI 28-NOV-75 04:15-PST
    *LOGIN GUEST  1
    *< Login completed.
    *SEND HELLO.TXT [Confirm]

     to remote-file HELLO.TXT
    < Store of <GUEST>HELLO.TXT;3;P777752;A1 started.
    < Transfer completed.

    512. bytes transferred, run time = 0. MS,
     Elapsed time = 1750. MS, Rate = 10532. Baud.

    *GET HELLO.TXT
     to local-file BACK.TXT [New version]
    < Retrieve of <GUEST>HELLO.TXT;3 started.
    < Transfer completed.

    512. bytes transferred, run time = 0. MS,
     Elapsed time = 1700. MS, Rate = 10842. Baud.
    *DIR

    to local-file: TTY: [Confirm]
    < List started.
    <GUEST>
    HELLO.TXT;3,2,1
    < Transfer completed.
    *BYE
    *QUIT
    @

Lines with `<` are the server's replies.  Between two TENEXes FTP assumes
paged transfers of 36-bit words, whole pages (512 bytes counted for a
one-page file); `ascii⏎` at `*` would switch to 8-bit text (not tried for
this guide), `help⏎` and then `c` lists all commands.  `type back.txt⏎`
at the EXEC shows what came back.  (On System C, `copy back.txt tty:` after
this session did not finish, before and after `reset`; `^C` ended it, and
`type` worked.)  The other direction works the same: on SRI-AI `ftp⏎`
`bbn-tenex⏎` gives `< BBN-TENEX FTP Server 1.43.0.0 - at THU 27-NOV-75
22:15-EST`, and SRI-AI's EXEC wants a RETURN for the `[Confirm]` of `copy
back.txt tty:`.

If FTP answers `Can't connect to server because  host is disconnected`,
the network is not up yet (after a start of everything together it took up
to three minutes): type the host name again a little later.  Right after
`bye`, a new connection from the same job once failed with `... because
Can't open TELNET send connection`; the next attempt, half a minute later,
worked.

### Mail between the systems

`SNDMSG` takes `user@host` as a receiver and hands the message to the
other system's FTP server at once:

Type: `sndmsg⏎` `guest@sri-ai⏎` `⏎` `network mail⏎` `mail from system c to sri-ai.⏎` `^Z` `⏎`

Screen:

    @SNDMSG

    To (? for help): GUEST@SRI-AI

    cc (? for help): 

    Subject: NETWORK MAIL

    Message (? for help):
    MAIL FROM SYSTEM C TO SRI-AI.
    ^Z

    Q,S,?,carriage-return: 

    GUEST at SRI-AI -- ok
    @

GUEST on SRI-AI then gets ` [YOU HAVE NEW MAIL]` at the next login.  There
READMAIL answers a RETURN with `? Need a date` (section 11); `d` and a date
first, then a RETURN, show the mail since that date.

Type (on SRI-AI, as GUEST): `readmail⏎` `d` `1/1/75⏎` `⏎`

Screen, after a run of `net/test.sh` (the first of its two messages; the
second looked the same):

    @READMAIL
    READMAIL 
    TYPE ? FOR HELP
    *Date: 1/1/75
    *
    Mail from BBN-TENEX rcvd at 28-NOV-75 0435-PST
    Date: 27 NOV 1975 2233-EST
    From: GUEST at BBN-TENEX
    Subject: NETTEST
    To:   GUEST at SRI-AI

    NETWORK MAIL FROM BBN-TENEX.
    -------
    @

The first line is the server's.  Mail from SRI-AI to `guest@bbn-tenex`
arrives the same way; on System C a RETURN at READMAIL's `*` shows it
(`Mail from SRI-AI rcvd at ...`, `From: GUEST at SRI-AI`).  A user the
other system does not have is refused at once:

    To (? for help): NOBODY@SRI-AI
    ...
    NOBODY at SRI-AI -- can't -- No such mailbox at this site.
    @

SNDMSG keeps a refused message in your directory, as
`/UNDELIVERABLE-MAIL/.NOBODY@host` (a directory listing shows the `@` as
`^V@`).

When the other system cannot be reached, SNDMSG tries for about two
minutes, then says `GUEST at SRI-AI -- queued --timed-out` and leaves the
message in your directory as `[--UNSENT-MAIL--].GUEST@SRI-AI`; MAILER,
which SYSJOB starts on both systems, sends such files through the same
server later (not tried for this guide).

`net/test.sh` does all of this on both systems at once and checks the
result (`net/README.md`).

## 10. Rebuilding

Both systems rebuild their own monitor from source on themselves, and
System C rebuilds the userland, unattended, about a minute each, on an
installed and halted system:

    system-c/rebuild.sh          System C's monitor (system-c/README.md)
    sri-ai/rebuild.sh            SRI-AI's monitor (sri-ai/README.md)
    userland/rebuild.sh          the userland, on System C (userland/README.md)

Each ends by comparing the result with `seed/`:

    tenex.sav                identical
    tenex.swp                identical
    ...
    the rebuilt monitor is identical to the seed

`MON=system-c/work/monitor system-c/run.sh install` installs a system with
the monitor you built, `USERLAND=userland/work/bin system-c/run.sh install`
with the userland (see the READMEs; neither was tried for this guide).

### The monitor build by hand

After one `rebuild.sh`, the directory `<MON>` (password `MON`) holds the
sources, the objects and the command file `REBUILD.CMD`.  RUNFIL types a
file's lines at an EXEC of its own and at the programs it starts, as BBN
did; here it runs MACRO 53A with the 52 assemblies, LOADER 57, `SSAVE`,
the post-loader POSTLD and the final `SSAVE`.  About half a minute.

Type: `login operator operator 1⏎` `connect mon␛mon⏎` `runfil⏎` `rebuild.cmd⏎`

Screen, shortened:

    @CONNECT MON (PASSWORD) 
    @RUNFIL

    COMMANDS FROM FILE: REBUILD.CMD
     BBN-TENEX 1.34.0, BBN-SYSTEM-C (KA10 EMULATOR, SA-10) EXEC 1.54
    @MACRO
    *STENEX_STHDR,STENEX,STEND
    NO ERRORS DETECTED
    ...
    *PROLOG.CRL_PARAMS.S,PROLOG
    !562 WORDS WASTED IN DX STORAGE!
    NO ERRORS DETECTED
    ...
    *^C
    @RESET
    @LOADER
    */-S
    */200O
    *STENEX.REL
    ...
    */G
    POSTLD 61+21K CORE, 825+347 WORDS FREE 
    LOADER USED 85+5K CORE
    EXIT.
    ^C
    @SSAVE 0 677 CMON.SAV [New version]
    @START
    LOADER MAP NOT RENAMED.
    451 IS LAST PAGE OF SWAPPABLE CODE.
    ...
    SYMBOL TABLE WRITTEN ON FILE MONSYMS.BBN-SYSTEM-C;13400
    REMOVE SYMBOLS FOR:
    ...
    SWPCOR= 160
    @SSAVE 0 677 CMON.SAV [New version]
    @
    FINISHED.
    @

The new monitor is `<MON>CMON.SAV` with `BUGTABLE`, `RLRMON` and `MONSYMS`
files.  To boot it, dump `<MON>` with DUMPER (section 7) and make the
monitor directory on the host as `rebuild.sh` does (steps 3 and 4 in
`system-c/README.md`: `ssave2sav.py` splits `CMON.SAV` into `tenex.sav`
and `tenex.swp`).  On SRI-AI the same is `<MON>REBUILD.CMD` with two MACRO
runs.

## 11. SRI-AI

`sri-ai/run.sh` and `sri-ai/run.sh install` work as for System C.
Differences you will notice:

* **The date.**  SRI-AI has no clock with the date.  Every start asks for
  it, and the start-up script answers with the host's date and time in
  1975 (`SRIDATE="mm/dd/75 hh:mm"` in front of `run.sh` gives another).
  The time is the host's local time, labelled PST.  The boot ends with a
  job on the console that is already at `@`, so no `^C` is needed:

        **** TENEX IN OPERATION

         SRI-AIC Tenex 1.33.23, SRI-AI (KA10 EMULATOR) EXEC 1.54
         ENTER DATE AND TIME AS MM/DD/YY HH:MM -- 11/27/75 23:39
        @

  Sometimes (after an install, for example) the EXEC also asks `PLEASE
  RECONFIRM:`; the script answers that too.
* **BUGCHKs at every start.**  Two blocks `BUG AT 430464` and `BUG AT
  402055` with registers come before `TENEX RESTARTING`; they are the
  harmless `ACTINI: Failed to find UACHK.FILE` and `MAPGRP` checks of the
  README.  At the shutdown `BUG AT 074346` follows `HALT TENEX.`; its text,
  `SCHED HALTED`, is in `sri-ai/line0.log`.
* **Console padding.**  The console puts five rubouts (DEL) between CR and
  LF.  A terminal does not show them, but they are in any log of the
  console, and in what TELNET passes on from SRI-AI.
* **The line printer** exists (section 7).
* **Terminals** on port 12348.  The console is TTY10 here too; network
  terminals are TTY20 and up (System C: TTY11 and up).
* **Disk**: an RP10 with eight RP02 packs.

READMAIL answers a RETURN with `? Need a date` (as `sri-ai/README.md`
says): `d` and a date such as `1/1/75`, then a RETURN, show the mail since
then (section 9 has an example).  In an earlier session a RETURN alone had
shown it.

## 12. SUMEX

`sumex/` is a third system, of another generation: SUMEX-AIM TENEX
1.31.82 of 1977 on a KI10 (`sumex/README.md`).  `sumex/run.sh install`
(about 75 seconds), `sumex/run.sh` and the shutdown work as for System C;
`sumex/test.sh` installs afresh and tests (the packs are cleared).  Most of
sections 2-7 applies; the differences you will notice:

* **The EXEC is 1.51**, Lars Brinkhoff's build of SUMEX's EXEC, not 1.54.
  Most commands of this guide are the same; the shutdown is `ENABLE` (no
  password on the line), `QUIT`, `h`, `.`.
* **The date.**  As on SRI-AI, every start asks for it, and the script
  answers with today in 1977 (`SUMEXDATE="mm/dd/77 hh:mm"` gives another):

        TENEX RESTARTING, WAIT... NO CHECKDSK

        TENEX IN OPERATION

         SUMEX-AIM Tenex 1.31.82, SUMEX-AIM EXEC 1.51
         ENTER DATE AND TIME AS MM/DD/YY HH:MM -- 11/28/77 13:37
        @

  The console is then at `@`; no `^C` is needed.  Sometimes the EXEC
  adds `PLEASE RECONFIRM:` and the date in words; that needs no answer.
* **Terminals** on port 12349.  The console is TTY100; scanner line 0 is
  SUMEX's logging terminal (held by `run.sh`, its output in
  `sumex/line0.log`), so the first `telnet localhost 12349` gets line 1
  (TTY1); `^C` there gives the EXEC, as on the other systems.
  BUGCHKs go to line 0, among them `SCHED HALTED` at every shutdown.
* **Fewer programs**: no SNDMSG, READMAIL, TELNET, FTP, no network.  There
  are TECO, SOS, MACRO (MACRO 50; MACRO 53A as `MACRO53`), LOADER, FAIL,
  UDDT, SDDT, PIP, SRCCOM, FILES, DELVER, DUMPER, CCL, RUNFIL and
  INTERLISP (`LISP`).  The 1.34 programs of the other systems mostly do not
  run here (SNDMSG: `Unassigned JSYS executed`).
* **DLUSER** reports `? CAN'T CREATE USER ...` for every user it makes; the
  users are made all the same.
* **Magtapes are 9-track.**  DUMPER is MINI-DUMPER of 1971: a dump asks
  `DUMP WHOLE DISC?`, `SPECIFIC USERS?`, `USERS:`, `INCREMENTAL DUMP?` and
  one line of identification, and prints no listing.
* **The machine is busy even when TENEX is idle**: the simulator uses a
  whole host processor while SUMEX runs.

## 13. Things that will surprise you

* After LOGOUT, and whenever the terminal seems dead, type `^C` and wait
  for the `@`.  Typing before that only beeps.
* Right after a boot the first Ctrl-\\ does not give `sim>`; the second
  does.  A Ctrl-\\ at `sim>` crashes the simulator.
* `[New file]` and `[Confirm]` wait for a RETURN.  What you type there
  instead gets ` ?`s, and the next RETURN confirms anyway.
* `DELETE file` deletes the oldest version, `UNDELETE file` looks at the
  newest: give the version, or use ESC to see it.
* Control-U does not erase the line; `^X` does.  DELETE cancels the whole
  command.
* `TYPE` pads every page to 66 lines; use `COPY file TTY:`.
* Everything is upper case until you say `NO RAISE`.
* Other users cannot open your files, whatever their protection, until
  OPERATOR changes your directory's protection (section 3).
* `ENABLE` wants your password; privileged commands want `^E` first and
  `CREATE` the superpassword `GUESS`.
* DUMPER ends a dump at `[LPT: Busy-` on System C: `^C`.
* In TELNET, wait for the remote logout to finish before `^Z`, and give a
  connection attempt time (minutes, right after the network came up).
* FTP and network mail need the network up: right after a start that can
  take minutes (`host is disconnected`: try again later).
* Error 600146 prints as `MESSAGE NOT FOUND FOR ERROR 600146`: the
  system's error message file is older than the 1.34 monitor.
* Files from the install tape and from host-made tapes are dated 2026,
  everything made on the system 1975.
