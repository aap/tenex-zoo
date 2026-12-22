# A stuffed TENEX: the plan

The owner's wish: "a cool and hopefully stuffed TENEX on the ARPANET ... a
fairly full and mature installation, KA10 preferably."  System C, BBN TENEX
1.34 of December 1975 on the KA10, is that system: this is what it can
plausibly carry when the work list (`../userland/stuffed/WORKLIST.md`) is
done, what will stay out and why, and what it costs on its disks.  The
evidence is `userland-inventory.md`; the method `../userland/stuffed/PLAYBOOK.md`.

## The rule

Everything **built from source on 1.34, over the network, with the tools
on the system**, and **seen working** by a scripted check.  Where no source
exists in the public collections (tenex, imsss, build-tenex), a binary from
them may be installed as it is, marked as such -- as today with MACRO 53A
and INTERLISP.  Edits to the historical sources: minimal, each with its
reason.

## What it will plausibly contain, with honest odds

| Category | Today | When the work list is done | Odds |
|---|---|---|---|
| Tool chain | MACRO 53A (binary), MACRO 50 (binary; rebuilt over the net in arpanet-zoo), FAIL 12 (source), LOADER 57, LINK-10, DDT, CREF, RUNFIL, CCL (binaries) | everything from source except **MACRO 53A**; plus BBN's MACRO 47, MIDAS 419 (binary), MAKLIB, CRSREF, EXTR, TYPREL/TYPBIN | high (most are difficulty 1-2; LINK-10 is the big one) |
| Editors | TECO 1.29 (binary), SOS (binary) | TECO 1.29 and 1.30 from source, **SOS from source (done)**, **RD** (mail reader in TECO macros), **ITS TECO 886 (done)** and **EMACS 142** | TECO/SOS/RD high; EMACS medium (the TECO assembles and runs; the library build has missing pieces) |
| Languages | INTERLISP (binary) | **TENEX BASIC** (BBN's own), DEC BASIC, **F40 + FOROTS** (FORTRAN), SNOBOL4 and AID (binaries); SAIL compiler (binary) | BASICs high; FORTRAN medium; SAIL: compiling works today, linking needs a library we do not have (low without outside sources) |
| Mail | SNDMSG, READMAIL, MAILER, FTPSRV mail (source) | + RD, the 1974 SNDMSG, MAILBOX; **MSG** (binary, runs with the SAIL segment) | high (MSG: medium, it is a binary that uses SUMEX JSYSes in places) |
| Network | TELNET 3.5, FTP, FTPSRV, NETSER (source) | + the 1976 SUMEX TELNET, Dodds's NTELNET, FINGER, IMPTST, TIPCPY, HOSTS2 | high for the TELNETs; FINGER after the GTBLT work |
| System utilities | DELVER, COPYM, FILES, PIP, SRCCOM, RUNOFF (binaries) | 40-odd from `cusps` and `deccusps`: DELVER, COPYM, CLEAN (done), CRFILE, MATRIX, SORT, MTCOPY, FILEX, PIP, RUNOFF 10, DUMPER (Dec 1975), BSYS, the SUMEX operator tools (HELP, ALIAS, DO, GUESTS, LOGGER, SHALT ...) once PSTIN and GTBLT have substitutes | high for 30, medium for the SUMEX group |
| Documentation | RUNOFF V7 | RUNOFF 10 (DEC); SPELL | high / medium |
| SAIL programs | none | with a link library: TV/TVEDIT, BBD, POST, DIABLO, MEDIA, SEARCH and ~25 more from source; without one: the T-6 binaries (MSG, TMERGE, CSEARCH, POST, BBD) | low / high |
| Games | none | Z, POET (binaries), EMACS's CHESS and MAZLIB libraries | medium |

Counted from the inventory: about 80 rows (programs or small families) of
difficulty 1-3 look reachable; if half of them are done, System C has
roughly 60-70 programs in `<SUBSYS>` instead of 30, nearly all made on
itself.

## What stays out, and why

* **MACRO 53A from source**: the assembler of every build here; no
  source in the collections.  It stays the one binary in the tool chain.
* **SAIL from source**: compiler and runtime sources are not in the
  collections (SAILDART and github PDP-10/sail have them).  A decision for
  the owner: bring them in as a new public submodule, or reconstruct the
  link library from the segment (`progs/sail-t6/NOTES.md`).
* **BLISS-10 and FORTRAN-10**: source only, no BLISS compiler to start from;
  FORTRAN-10's modules are incomplete.
* **INTERLISP from source**: a MAKESYS needs compiled INTERLISP files that
  are not there; the binary stays (it runs).
* **PARRY, MLISP, MACLISP, UCI LISP**: no LISP 1.6/UCI LISP interpreter;
  MACLISP is a stub.
* **BATCH (BATCON, SUBMIT)**: PTY JSYSes not in 1.34.
* **MM**: TOPS-20 MM; a port, not a build.
* **PUP/Ethernet programs**: no PUP in 1.34.
* **IMSSS speech and teaching systems** (VOICE, VOCAL, AUDXEC ...): IMSSS
  hardware and JSYSes.
* **ADVENT, ZORK, LIFE, DOCTOR**: not in any collection.

## The binary seeds today, and what replaces them

| Installed binary | From | Source in the collections | Work list |
|---|---|---|---|
| `<SUBSYS>MACRO.SAV` (MACRO 53A(1152)) | IMSSS `xmacro.sav.1` | **none** | stays |
| `<SUBSYS>MACRO50.SAV` (MACRO 50) | build-tenex | `cusps/macro.mac` | done in arpanet-zoo's tenex-build example (identical to IMSSS's MACRO); install the rebuilt one |
| `<SUBSYS>LOADER.SAV` (LOADER 57) | build-tenex | `deccusps/loader.mac` | A10 |
| `<SUBSYS>LINK10.SAV` | IMSSS `link10.sav.4` | `deccusps/lnk*.mac` (V2, 1974; the IMSSS one may be later) | A15 |
| `<SUBSYS>TECO.SAV` (1.29) | build-tenex | `cusps/teco.mac` | A5 |
| `<SUBSYS>RUNFIL.SAV` | build-tenex | `cusps/runfil.mac` | A3 |
| `<SUBSYS>CCL.SAV` | build-tenex | `cusps/ccl.mac` | A7 |
| `<SUBSYS>JOBDAT.REL` | build-tenex | `deccusps/jobdat.mac`, `imsss/sources/jobdat.mac.1` | with A10 |
| `<SUBSYS>UDDT.SAV`, `SDDT.SAV` | IMSSS | `cusps/ddt10x.mac` | A8 |
| `<SUBSYS>IDDT.SAV` | IMSSS | `cusps/iddt.mac` | A9 |
| `<SUBSYS>SRCCOM.SAV` | IMSSS | `cusps/srccom.mac`, `imsss/sources/srccom.fai.1` | A4 |
| `<SUBSYS>RUNOFF.SAV` (V7) | IMSSS | `deccusps/runoff.mac` is version 10 (newer) | A14 |
| `<SUBSYS>SOS.SAV` | IMSSS | `cusps/sos.fai` | **done (pilot)** |
| `<SUBSYS>PIP.SAV` (33B) | IMSSS | `deccusps/pip.mac` is 33A | A13 |
| `<SUBSYS>CREF.SAV` | IMSSS | `deccusps/cref.mac`, `imsss/sources/cref.mac.2` | A6 |
| `<SUBSYS>DELVER.SAV` | IMSSS | `cusps/delver.mac`, `imsss/sources/delver.mac.1` | A1 |
| `<SUBSYS>COPYM.SAV` | IMSSS | `cusps/copym.mac` | A2 |
| `<SUBSYS>FILES.SAV` | IMSSS | **none** | stays |
| `<SUBSYS>LISP.SAV` (INTERLISP) | IMSSS | `other/lisp/unknown` (1977, not buildable) | stays |
| `<SUBSYS>DUMPER.SAV`, boot DECtape DUMPER | build-tenex | `build-tenex/sources/dumper.fai` (its source), `cusps/dumper.fai` (Dec 1975) | A11 |
| boot DECtape `DLUSER.SAV` | build-tenex | `cusps/dluser.mac` | A12 |
| boot DECtape `EXEC.SAV` (1.51) | build-tenex | `151-exec/` | A16 |
| `<SYSTEM>ERROR.MNEMONICS` | IMSSS | (a data file) | stays |

So after section A of the work list only **MACRO 53A, FILES and
INTERLISP** remain binaries in today's userland (plus MIDAS 419 and the
SAIL pieces if they are installed), and MACRO 53A is the only one the
builds depend on.

## Disk space, quotas

System C has five IBM 3330 packs on the SA-10; 1.34 counts them as one file
system.  Measured on a fresh release image (`DSKSTAT`, 22 Dec 2026):
**2152 pages used, 185093 free** (a page is 512 words); `<SUBSYS>` 411
pages of its 4096 allowed, `<SYSTEM>` 127 of 4096, `<LISP>` 3 of 512,
GUEST 1024 allowed.  A stuffed userland is small against that: the biggest
pieces are INTERLISP (already there), EMACS (TECO, TECPUR and the
libraries: some 300 pages, I), SAIL (compiler 140 pages, segment 35),
FORTRAN (compiler and library ~150), the BASICs (~100); the whole of
section A-F is likely under 2500 pages more.  `<SUBSYS>`'s quota (4096)
should be raised when it passes ~3000 (`^E CREATE SUBSYS,` `DISK n`, in
`system-c/mkmedia.sh`'s user list); new directories (`<SAIL>`, `<EMACS>`,
`<SYSSUP>` for TENEX BASIC's run-time) go into the same list.  The
release image grows a little (the packs are sparse; today 1.2 MB xz).

## How it is done

* The harness: `userland/stuffed/tools/stuffed` around arpanet-zoo's
  `tools/tenex-build`: sources by FTP over the simulated ARPANET to
  BBN-TENEX, the build typed in a TELNET session, the products fetched
  back, a scripted functional check in another session.
* Workers (Sonnet for difficulty 1-2, Opus for 3-4), each with a network
  of its own (IMP 49, the Linux host, BBN-TENEX; ~80 MB of memory idle,
  one core while building), one program each, few at a time.
* The lead folds done programs into the userland build (`MANIFEST` ->
  `userland/rebuild.sh` or its network successor) and the release image.
