# A stuffed TENEX: what is in it, and what is not yet

The owner's wish: "a cool and hopefully stuffed TENEX on the ARPANET ... a
fairly full and mature installation, KA10 preferably."  System C, BBN TENEX
1.34 of December 1975 on the KA10, is that system.  This file says what the
stuffed System C carries now (third round, 22 December 2026), what works
only in part, what is built but not installed, and what is blocked and on
what.  The evidence: each program's `../userland/stuffed/progs/NAME/NOTES.md`;
the method `../userland/stuffed/PLAYBOOK.md`; the work list
`../userland/stuffed/WORKLIST.md`; everything in the collections
`userland-inventory.md`.

## The rule

Everything **built from source on 1.34, over the network, with the tools
on the system**, and **seen working** by a scripted check -- on the
installed system, not only where it was built.  Where no source exists in
the public collections (tenex, imsss, build-tenex), a binary from them may
be installed as it is, marked as such -- as with MACRO 53A and INTERLISP.
Edits to the historical sources: minimal, each with its reason in the
program's NOTES.md.  What is ours (the PSTIN and GTBLT stand-ins, the
install glue, a few OPDEFs and prefix files) says so in its header.

## How it is installed

    STUFFED=1 system-c/run.sh install

(`../userland/README.md`, "Installing it"): the usual System C and its
userland, then `<SYSSUP>`, `<EMACS>`, `<DOC>` and the stuffed userland's
tape, made from `../seed/userland-stuffed/` as `../userland/stuffed/MANIFEST`
says.  No network is needed for the install.  The seed is what
`tools/stuffed build-all` made on worker networks of arpanet-zoo and
`tools/stuffed collect` took; `tools/stuffed verify-all` makes it again
from source and compares.  `<DOC>STUFFED.INDEX` lists the programs, and
`TYPE <DOC>NAME.TXT` tells what each is and how to use it: the system
explains itself.  In arpanet-zoo a setting would install BBN-TENEX this
way (`tenex.stuffed`; not there yet, see "For arpanet-zoo" below).

**The simulator** must have arpanet-zoo's patch 0008 (KA10: JSA, ORCBM and
DFN restart right after a page fault on their store), now also
`../lib/simh-patches`, which `../setup.sh` applies: TENEX BASIC's compiled
programs and EMACS stop without it.

## What is in it (57 files of 47 programs)

Every program below was checked on the installed system (`tools/stuffed
test-installed`; the table is in `../userland/README.md`).

| Category | Programs (name on System C) |
|---|---|
| Program development | TYPREL, TYPBIN, CRSREF, EXTR, CREF52, CCL (replaces), RUNFIL (replaces), SUBSYS, ALIAS, PCSAMP; **TENEX BASIC** (TBASIC, `<SYSSUP>BRTP.SAV`, `<DOC>TBASIC.HELP`): compile and go, save, debugger |
| Editors | TECO 1.30 (TECO.SAV;2), TECO 1.29 (TECO129), SUMEX's TECO 10.30 (STECO), ITS TECO 886 (ITECO), SOS (replaces), **EMACS 133** (`<EMACS>`, `<SUBSYS>EMACS.SAV`) |
| Mail and network | RD (mail reader in TECO macros), OSNDMS (SNDMSG of 1974), TELN76 (SUMEX TELNET 1976), NOTIFY (SUMEX 1975), NOTIFY70 (IMSSS 1970) |
| Files and documents | CLEAN, CRFILE, DELVER-BBN, COPYM-BBN, SRCCOM-BBN, PIP33A, RUNOFF10, DO (to-do and bug lists), SIGN (banners) |
| Accounts, users, operator | MY-ACCOUNTS (with `<ACCOUNTS>NAMES.TXT`), GROUPS, SETMRP, GLUP, SETTIM, RUNDET, ERSTR, ACCESS, `_` (the SYSJOB communicator), MHALT and SHALT (the halt schedule), `<SYSTEM>GWATCH.SAV` (job records), `<SYSTEM>DLUSER.SAV` |
| Terminals | TTYTST, TALK, MULTI (several EXECs on one terminal) |

Which installed binaries the from-source builds replace, and which they
stand beside (MANIFEST's status column):

* **replaces** (the same program: the from-source build is version 2 of
  its name, the binary stays as version 1): RUNFIL and CCL (code identical
  to build-tenex's binaries), SOS (the IMSSS binary is an older build of the
  same program), and TECO: 1.30 (Jan 1976) takes the place of
  build-tenex's 1.29, which is also there rebuilt as TECO129 (code
  identical).
* **beside** (another program or version; the IMSSS binary keeps the plain
  name): DELVER-BBN (BBN 1974; IMSSS's DELVER is a later program),
  COPYM-BBN (same family, another build), SRCCOM-BBN (BBN's; IMSSS's is a
  FAIL program that knows SOS line numbers), CREF52 (IMSSS: 51(20)),
  PIP33A (IMSSS: 33B, newer), RUNOFF10 (IMSSS: V7, older), TELN76 and
  OSNDMS (beside TELNET 3.5 and SNDMSG of 1975).
* DLUSER goes to `<SYSTEM>`; the boot DECtape keeps build-tenex's (the
  same code) for the install.

### Partial: what does not work

| Program | What works | What does not, and why |
|---|---|---|
| EMACS | edits, searches, kills and yanks, buffers, saves, M-X; VT52/VT100 over TELNET | no INFO, TAGS, RMAIL (no such libraries in the collection); the `[PURE]` library is a compiled one from the tape, repaired by program (no source exists); needs the patched ncp-telnet of `progs/emacs/ncp-telnet-tenex.patch` (1.34's SFMOD waits for an answer to DONT BINARY) and, without a VT52-capable terminal, `progs/emacs/vt52ansi.py` |
| RD | lists and types mail | its source in the collection is unreadable: reconstructed from the IMSSS binary's Q-registers |
| MULTI | runs inferior EXECs | its PRSV.MAC is lost: ours is a reconstruction |
| SETTIM | runs, asks the net | no time server on the simulated ARPANET |
| MHALT, SHALT | the refusal without privileges | not run as OPERATOR on purpose: they schedule a halt of the system |

### Built and checked, not installed

| Program | Why |
|---|---|
| DSKACC | needs SUMEX's `<SYSTEM>UACHK.SAV` (the default account of a directory), in no collection |
| GUESTS, LOGGER | parts of SUMEX's guest login: need SUMEX's EXEC and its file `<SYSTEM>GUESTS.^C.;` (LOGGER also SUMEX's line tables) |
| HELP | needs `<SYSSUP>DOC.INDEX`, made by BUILD, which loops on 1.34 |
| BUILD | loops in its own table building on 1.34 (cause not found) |
| FINGER | needs SUMEX's `SYSDAT.PMAP` besides GTBLT |
| IMPTST | refuses while the network is on (it would cut the network) |

## Blocked, and on what

* **BCPL**: no BCPL compiler in any collection: NTELNET (Dodds), the BCPL
  halves of the TELNETs.
* **The SAIL link library**: the compiler (HISAIL, binary) runs and the
  runtime segment T-6 works, but `HLBSA8.REL` is missing: TV/TVEDIT, BBD,
  POST, DIABLO, MEDIA, SEARCH and some 25 more SAIL programs from source.
  SAIL's own sources are not in the collections (SAILDART, PDP-10/sail
  have them): a decision for the owner.
* **BLISS**: no BLISS-10 compiler: FORTRAN-10, BLISS-10 itself.
* **SUMEX-only monitor data and programs**: UACHK (DSKACC), the guest
  files of SUMEX's EXEC (GUESTS, LOGGER), SYSDAT.PMAP (FINGER), the SYSGT
  tables DIALIN/TYMLIN/NVTLIN (LOGGER; NOTIFY's `A` and `T` lines).
* **JSYSes 1.34 lacks** with no stand-in yet: DELCH (625), RAND (612),
  PTINF/GTINF (614/615: HISAIL's end, LOADER's CCL entry), the PTY group
  (BATCH, SUBMIT); IIT (630) is switchable in TECO.
* **Missing pieces**: MATRIX (its universal MATPRO and five routines),
  MAILBOX (the tape's "source" is a disassembly with undefined literals).
* **MACRO 53A**, FILES, INTERLISP: binaries, no source; they stay.

## The PSTIN and GTBLT stand-ins (work list B1, B2)

SUMEX programs call PSTIN (611, string input with editing) and GTBLT (634,
a monitor table in one call), which 1.34 lacks.  `../userland/stuffed/lib/`
has a user-mode routine for each, written from the JSYS's code in SUMEX's
monitor (build-tenex `mon/isys.mac`, `swpmon.mac`), and a one-line prefix
assembled in front of the program's unchanged source that makes the name a
`JSR` to it: no stack and no AC needed, every AC kept as the JSYS keeps
them.  PSTIN keeps the JSYS's editing (^A and RUBOUT a character, ^W a
word, ^X the line, ^R retype) in its hard-copy form (the display form needs
DELCH); the time limit is ignored, as SUMEX's own monitor did (IMSSS==0
there).  A string aimed at the caller's ACs (DO reads a number into AC 4)
goes to the caller's ACs, as with the JSYS.  GTBLT reads the table with
GETAB word by word.  Absolute programs (`LOC 140`: DO, ALIAS, MHALT) load
the routine with LOADER's `/20000O`, above their pages.  With them: ERSTR,
DO, ALIAS, SIGN, `_`, MHALT, GWATCH, NOTIFY 1975 installed; DSKACC, GUESTS,
HELP, LOGGER built (above).

## Disk space

Measured on the installed stuffed system (`DSKSTAT` in each directory, 22
Dec 2026): `<SUBSYS>` 1058 pages of its 4096 (411 without the stuffed
userland), `<EMACS>` 186 of 4096, `<SYSTEM>` 135 (127), `<DOC>` 51 of 512,
`<SYSSUP>` 26 of 512, `<ACCOUNTS>` 4; the whole system 2417 pages used,
184828 left.  So the stuffed userland is about 900 pages, and there is
room for ten times as much; `<SUBSYS>`'s quota wants raising only past
~3000 pages (`system-c/mkmedia.sh`'s user list).  The arpanet-zoo image
grows from 1.2 to 1.8 MB (xz).

## The binary seeds, and what replaced them

| Installed binary | From | Now |
|---|---|---|
| `<SUBSYS>MACRO.SAV` (MACRO 53A(1152)) | IMSSS | stays: no source |
| `<SUBSYS>MACRO50.SAV` (MACRO 50) | build-tenex | rebuilt identically by arpanet-zoo's example; not yet installed from there |
| `<SUBSYS>LOADER.SAV`, `LINK10.SAV`, `JOBDAT.REL` | build-tenex, IMSSS | work list A10, A15 |
| `<SUBSYS>TECO.SAV` (1.29) | build-tenex | version 1; TECO 1.30 from source is version 2, 1.29 from source TECO129 |
| `<SUBSYS>RUNFIL.SAV`, `CCL.SAV` | build-tenex | from source as version 2 (code identical) |
| `<SUBSYS>SOS.SAV` | IMSSS | from source as version 2 |
| `<SUBSYS>UDDT`, `SDDT`, `IDDT` | IMSSS | work list A8, A9 |
| `<SUBSYS>SRCCOM`, `CREF`, `PIP`, `RUNOFF`, `DELVER`, `COPYM` | IMSSS | stay; the from-source versions beside them |
| `<SUBSYS>FILES.SAV`, `LISP.SAV` | IMSSS | stay: no source (FILES), not buildable (INTERLISP) |
| boot DECtape DUMPER, DLUSER, EXEC 1.51 | build-tenex | DLUSER also in `<SYSTEM>` from source; DUMPER A11, EXEC 1.51 A16 |
| `<SYSTEM>ERROR.MNEMONICS` | IMSSS | a data file |

## Next: the most valuable ten

1. **SAIL**: bring SAIL's sources in (a submodule: SAILDART or PDP-10/sail)
   or rebuild the link library HLBSA8 from the segment; it opens TV/TVEDIT,
   BBD, POST, MSG and some 30 more programs at once.
2. **HELP and BUILD**: find BUILD's loop (its SIN into an indexed string
   pointer, BIN from a string pointer: `progs/build/NOTES.md`), then HELP
   over `<DOC>` -- the system would answer questions about itself.
3. **The tool chain's last binaries**: LINK-10 (A15), LOADER 57 (A10),
   DDT/IDDT (A8, A9), DUMPER (A11), EXEC 1.51 (A16): then everything that
   builds the userland but MACRO 53A is from source.
4. **FORTRAN**: F40 and FOROTS (C3, C4) with MAKLIB (C5); DEC BASIC (C2).
5. **arpanet-zoo**: the setting, the re-made diff and the image of "For
   arpanet-zoo" below; ncp-telnet's patch for EMACS.
6. **A magtape for the workers** (B4): DUMPER from source, BSYS, MTCOPY.
7. **EMACS's other libraries**: DIRED, KBDMAC, GRIND, MAZLIB, CHESS are
   repaired and only need installing and a check each.
8. **Small stand-ins of ours** in the manner of PSTIN: DELCH (PSTIN's and
   SNDMSG's display editing), RAND (Z, POET), a UACHK from 1.34's GDACC
   (DSKACC), a SYSDAT for FINGER.
9. **The printer**: PRINTR/SPOOLR and System C's LPT (F17), so that SIGN
   and RUNOFF10 print.
10. **MIDAS from source** (C8: TNXDFS from a MONSYM) and HOSTS2 (C9).

## For arpanet-zoo

arpanet-zoo's tenex cage installs System C with `./run.sh install` in its
tenex-zoo checkout (network.json: tenex-zoo `b2f1202` with
`patches/tenex-zoo.diff`).  To give it the stuffed system:

1. network.json: tenex-zoo at this branch's commit once it is merged, and
   `patches/tenex-zoo.diff` made again for it: two hunks conflict and are
   resolved as follows -- `setup.sh`: the `PDP10KA` branch takes the new
   `lib/simh-patches` block into its `else`; `system-c/run.sh`: the
   `BOOTDIR=...` line keeps `STUFFTAPE=media/stuffed.tap` and takes
   `DCPORT=${DCPORT:-...}`.  The rest applies unchanged.
2. `cages/tenex/cage.py`: a setting `tenex.stuffed` (default off) that adds
   `STUFFED=1` to the environment of System C's nodes (run.sh reads it only
   when it installs), and `image_pack` noting `userland: stuffed` in the
   image's `built_from` when `media/installed-stuffed` is there.  About a
   dozen lines.
3. The simulator: arpanet-zoo's has patch 0008 already.
4. A release image of the stuffed BBN-TENEX, made here (not uploaded):
   `bbn-tenex.tar.xz` of 1 807 240 bytes (the plain one: 1 233 504),
   `built_from.userland: stuffed`; a release would carry it beside the
   plain image (under another file name, or for a node of its own).
5. EMACS over `arpa telnet` needs ncp-telnet with
   `../userland/stuffed/progs/emacs/ncp-telnet-tenex.patch` (DONT BINARY
   answered with WONT; `-z`: RETURN as CR NUL).

This was done in a scratch copy (a worker runtime whose tenex-zoo is this
branch with the re-made diff, and the cage with the setting): `arpa install
bbn-tenex` installed the stuffed system in 80 s, and the installed-system
checks ran there.
