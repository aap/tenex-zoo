# EMACS on TENEX 1.34 (System C)

MIT's EMACS, the TECO-macro EMACS of 1979, running on BBN-TENEX 1.34 over
the simulated ARPANET: started as `EMACS` from the EXEC, with a VT52/VT100
screen over TELNET.  It edits, searches, kills and yanks, switches
buffers, saves (`^X ^S`) and returns to the EXEC (`^X ^Z`).

What it is made of, in one line: **ITS TECO 886 built from source** on
1.34 (as `progs/teco-its`), purified there into `TECPUR.SAV;886`; the
**main EMACS library `[PURE]` compiled, from the tape** (no source exists
anywhere for that version), repaired from a damaged archive copy; the
environment library **EINIT from its source** (with a purifier of ours,
the PURIFY library being absent) and name changes so that it fits that
older `[PURE]`; the tape's TECO.INIT changed for TENEX; then TECO dumps
`<EMACS>EMACS.SAV` on 1.34 itself, which is installed as `<SUBSYS>EMACS.SAV`.

The version: the herald says **`EMACS Editor, version 133.886`** (EMACS
133, TECO 886).  The collection is labelled "142" and has TECO 886, the
142 TECO.INIT and the 142 EINIT source, but its compiled `[PURE]` is an
older one (below): what runs is the EMACS of SUMEX-AIM's `<EMACS>` of 1979,
whose every key binding is documented in the tape's own `emacs.odoc` ("^R
Commands defined in the EMACS editor (as of 01/06/80)").

## The material (`tenex/other/emacs/142/`), and what is source

| File | What | Used |
|---|---|---|
| `teco.mid.886` | ITS TECO 886, MIDAS, TENEX (`10X`) conditionals | **source**, assembled on 1.34 (MIDAS 419) |
| `emacs._ej` | the main library `[PURE]`, compiled, **no source anywhere** | repaired (below), installed as `<EMACS>EMACS.:EJ;133` |
| `emacs._ej.135` | another compiled `[PURE]` (EMACS 135) | repaired too, not used: one q-vector word stays ambiguous |
| `einit.` | EINIT source (142): builds EMACS's environment before the dump | **source**, compiled by `purify.py`, 46 lines changed (below) |
| `einit._ej` | EINIT compiled | lossy (NULs dropped), not usable |
| `teco.init` | the TECO.INIT that builds an EMACS dump (142, TWENEX) | basis of `dump.init` (ours) |
| `emacs.init` | SUMEX's default user init file (prints SUMEX's EMACS news, loads PATCH) | installed as `<EMACS>EMACS.INIT`, unchanged |
| `patch.` | PATCH library source (one patched `Select Buffer`) | compiled by `purify.py`, `<EMACS>PATCH.:EJ` |
| `emacs.ctl`, `emacs.log`, `twenex.instal`, `teco.files` | the TWENEX/SUMEX build: `MIDAS TECO`, `IDDT`, `PURIFY$G`, `MMRUN$PURIFY$DUMP$NEMACS.SAV$` | followed |
| `emacs.odoc` | the self-documentation printout of this EMACS (01/06/80) | the reference for the name changes in EINIT |
| `kbdmac._ej`, `dired._ej`, `grind._ej`, `wordab._ej`, ... (25) | other compiled libraries, some with sources | 12 repaired (same method), **not installed** |

The ITS repository (github.com/PDP-10/its, a checkout named by `ITS_REPO`) has EMACS sources (`src/emacs1/`)
and TECO 1213, but of 1981-86 (EMACS 162-170): too new for TECO 886
(TECO 1213 itself needs `CONFIG`, `TECTRM`, `TNXDFS`... insert files that
are not anywhere).  Used only as text: CCL's `Dump Environment` for the
dump step, and the sources as a language model for the repair.

## The repair of the compiled libraries (`ejrepair/`, `emacs-pure.a5`)

The `._ej` files of the collection went through two kinds of damage:

* `emacs._ej` and 13 others are 36-bit words in the core-dump form (four
  octets of the high 32 bits, an octet with the low 4), after a text
  conversion that made every LF, every CR and every CR LF into CR LF (the
  files have no bare CR or LF at all).  Each of the 6758 CR LFs of
  `emacs._ej` stands for LF, CR or CR LF.  `ejrepair/vit2.py` chooses by
  a Viterbi search: the fifth octet of each word must be < 20 octal; the
  7-bit text of the library must read like TECO code (a 5-gram model of
  the ITS EMACS sources and the collection's sources); the string headers
  (177, length in three characters) must chain from the first string to
  the end; every word of the q-vector (the name table) must point at a
  string.  Result: 168960 octets = 66 pages exactly (5941 LF, 82 CR LF,
  735 CR); 1378 strings chained to the end, the rest zeros; 640 names, all
  pointers valid, the names in the q-vector's sort order (upper case);
  every English word of the documentation strings in the vocabulary of
  the EMACS sources except five typos of the original ("documenation",
  "typage", "apropriate"...).  An earlier, plainer model got 11 names wrong
  (`orite File` for `Write File`: an LF/CR choice moves 3 bits): the
  checks above catch that kind of error; there is no other check possible
  without another copy.  `emacs-pure.a5` is the result (DUMPER's a5 form).
* `einit._ej`, `datamedia._ej` and 11 others went through a 7-bit text
  conversion that dropped the NULs (string headers and the binary q-vector
  lose them): not repairable with certainty, not used.

## Recipe

From `userland/stuffed/`, worker network up (`PLAYBOOK.md`):

    STUFFED_USER=OPERATOR STUFFED_PASSWORD=OPERATOR tools/stuffed session progs/emacs/mkdir.exp
    tools/stuffed build emacs                      # TECO 886, PURIFY: TECO.SAV, TECPUR.SAV
    python3 progs/emacs/mklibs.py                  # EINIT, PATCH -> work/lib/*.a5 (purify.py)
    STUFFED_USER=OPERATOR STUFFED_PASSWORD=OPERATOR tools/stuffed session progs/emacs/install.exp
    tools/stuffed test emacs                       # needs the patched ncp-telnet, below

* `mkdir.exp` (OPERATOR): `<EMACS>`, protection 777777, disk 4000 pages.
* `build.exp` (GUEST): MIDAS 419 assembles `TECO.MID;886` (sent with
  version 886, so that `.FNAM3` is 886 and the herald says `TECO.886`;
  TECO looks for `<EMACS>TECPUR.SAV;<its version>`); the answers as in
  `progs/teco-its` (IIT 0, VT52 = GTTYP 15, VT100 = 16, glass TTY 12).
  Then `GET TECO.SAV`, `DDT`, `PURIFY$G`: TECO writes `TECO.SAV;886` and
  `TECPUR.SAV;886`.  About 3.5 minutes.
* `mklibs.py`: `purify.py` compresses `einit.` and `patch.` (comments,
  spaces and tabs out, `_` to space, `^Q_` stays, `^^` in documentation to
  `!`) and writes them in the layout of the tape's libraries.  Checked
  against `kbdmac._ej` repaired: of its 52 strings, 49 identical; the
  three others differ because the collection's `kbdmac.` source is a
  later edit (two `1:<1fsmodech$>` lines) and because the source lost a
  bare CR (the CR -> CR LF damage again).
* `install.exp` (OPERATOR): copies to `<EMACS>` `TECPUR.SAV;886`,
  `TECO.SAV;886`, `EMACS.:EJ;133` (the colon is ^V-quoted, as TECO writes
  it), `EINIT.:EJ;142`, `PATCH.:EJ;1`, `EMACS.INIT`; runs `<EMACS>TECO.SAV;886`
  with `dump.init` as `TECO.INIT` in OPERATOR's directory: TECO loads
  `[PURE]` and EINIT, runs `& Load Essential Environment`, `& Load Patches`,
  `& Load Default Environment`, `Purify Variables`, defines `MM & Startup
  EMACS`, and dumps (`ei @ej`) `<EMACS>EMACS.SAV` (its herald line:
  `entering teco.init 01234 dumping dumped`; the digits are EINIT's own
  `@ft0`..`@ft4` progress marks); installed as `<SUBSYS>EMACS.SAV`.
  Files in `<EMACS>`: about 200 pages.

## The edits, each with its reason

`edits.diff`:

1. `teco.886`: the bare CR of the CR entry of INIDLM (as `progs/teco-its`).
2. `einit.` (46 lines): the EINIT source is 142's, the `[PURE]` is older.
   Its names are mapped to the older ones, each confirmed in `emacs.odoc`
   (the binding table of this very `[PURE]`): `& Macro Get`, `& Macro
   Execute`, `& Prepare For Input`, `& Prefix Character Driver`, `& Error
   Handler` -> `^^ ...` (so named in the old `[PURE]`); `& Make Variable`,
   `& Set Variable Comment` -> `Make Variable`, `Set Variable Comment`
   (142's changes list, item 12: they became subroutines); `^R Transpose
   Characters/Words/Sexps` -> `^R Exchange ...` (item 9); `^R Transpose
   Lines` on `^X ^T` -> `^R Mini Visited File` (odoc); `^R Extended
   Command` -> `^R Execute Completed MM Command` (M-X), `^R Instant Extended
   Command` -> `^R MM Via Minibuffer` (C-M-X); `^R Buffer Not Modified` ->
   `^R Not Modified` (M-~); `^R Command ^X ^E Flushed` -> `^R Edit File`
   (^X ^E, item 1); `Read Mail` -> `^R RMAIL` (^X R).  Lines removed, for
   commands this `[PURE]` does not have: `^R Backwards Kill Characters` as
   FS RUB MACRO (Rubout stays TECO's own, as odoc says), `Abort Recursive
   Edit` on C-] ("same as in a bare TECO", odoc), `& Matching Paren` as an
   MM variable and `-1U$Display Matching Paren$` (142's new feature, item
   10; its variable stays, 0).

`dump.init` (ours; the tape's `teco.init` with changes, commented at its
top): no TWENEX library (`teco.init` loads `<EMACS>TWENEX.:EJ` when FS
OSTECO is nonzero, 2 on TENEX; the library is in no collection); `^^
Macro Get`; the TWENEX start-up macro (EMACS.INIT in the login directory,
else `<EMACS>EMACS.INIT`) with one line added: **a terminal that is not a
display is taken for a VT100** (`fs rgetty$"e 18fs tty init$'`: System C has
only NVTs, the EXEC's TERMINAL command has no VT52/VT100 type, and the
type 18 is TECO's internal number of its VT100, counted from its DEFTYP
list); at the end PURIFY's Dump done by hand, after CCL's `Dump
Environment` (a `..L` that reloads `EMACS.:EJ`, puts back `..L` and `..P`
and runs `MM & Startup EMACS`; then `et<EMACS>EMACS.SAV$ ei @ej$`).

## The terminal

* TECO 886's VT100 type uses the VT100's **VT52 mode** for everything
  (ESC Y row col, ESC K, ESC J) and ANSI only for scroll regions (ESC < ...
  ESC [ ? 2 l back to VT52).  **xterm** has that mode and TECO switches it
  in and out itself; not tried here (no display on this machine), but
  nothing else is needed.  Terminals without VT52 mode (tmux, GNOME
  Terminal, most others): run the TELNET through `vt52ansi.py` (ours, 90
  lines), which translates VT52 to ANSI: `python3 progs/emacs/vt52ansi.py
  arpa telnet bbn-tenex`.  Tried in tmux (below).
* **ncp-telnet needs two changes** (`ncp-telnet-tenex.patch`, against
  arpanet-zoo's `linux-ncp/apps/telnet.c`; not applied there, I may not
  write that repository):
  1. **TENEX hangs the job without it.**  When TECO puts the terminal
     into display (binary data) mode, TENEX 1.34's SFMOD on an NVT
     negotiates (IMPDV `NVTMOD` -> `NVTNGF`): it sends `IAC DONT BINARY`
     and waits (EDISMS on `NVTNTT`) for the answer.  ncp-telnet answers
     DO and WILL but not DONT; the job waits for ever, ^C included (seen:
     `recv 376 0`, nothing after; load average 0).  The patch answers DONT
     with WONT (and WONT BINARY with DONT).
  2. **Return** reaches EMACS as CR LF, which EMACS takes as Return
     followed by Linefeed (`^R Indent New Line`): every line typed got a
     blank line and an indentation.  The patch adds `-z`: Return is sent as
     CR NUL (RFC 854's bare carriage return), Linefeed as LF.  The EXEC is
     happy with that too (tried).  `arpa telnet` would pass `-z` to TENEX
     hosts (or always: not tried with the other hosts).
  The checks here ran with that client, through a wrapper `arpa` in
  scratch (`ARPANET_ZOO` pointing at a copy of arpanet-zoo's lib/tools and
  an `arpa` script that runs the patched `ncp-telnet -z -c 241` for
  `telnet`).
* Keys: `C-X C-Z` back to the EXEC (`CONTINUE` resumes, the screen is
  redrawn); `^C` inside EMACS is TECO's (here `^R Prefix Control-Meta`, as
  `C-Z` and Altmode-Control), not TENEX's; Meta is Altmode; Help is `^_`
  (TENEX), `^H` per the herald.

## The check (`test.exp`) and what it shows

`EMACS`; the herald `EMACS Editor, version 133.886` at row 9 (`ESC Y ) `);
`^X ^V EMTEST.TXT` -> `(New File)`, mode line at row 20 (`ESC Y 4 ESC K
EMACS  (Fundamental)  Main:`); three lines typed; `M-<`, `^K` kills the
first line's text, `M->`, Return, `^Y` yanks it as the last line; `M-<`,
`^S dog Altmode` (I-Search), ` and cat` inserted; `^X B Other`, text there,
`^X B Main` (the Main screen comes back with the edits); `^X ^S` ->
`Written: DSK:<GUEST>EMTEST.TXT;1`; `^X ^Z`; the EXEC's `TYPE EMTEST.TXT`
shows

    jumps over the lazy dog and cat.
    third line
    The quick brown fox

and not the other buffer's text.  PASS (with the patched client).

The screen, in tmux through `vt52ansi.py` (the real path a user takes,
`ncp-telnet -z` in a pty, `tmux capture-pane`), after `^X ^V EMTEST.TXT`,
`M->`, typing, and `^L`:

```
(blank)
jumps over the lazy dog and cat.
third line
The quick brown foxTyped in tmux, through vt52ansi.py.
(16 blank lines)
EMACS  (Fundamental)  Main:  DSK:<GUEST>EMTEST.TXT;0
```

## What does not work, or was not tried

* **INFO, TAGS, RMAIL, DIRED, M-X Load Library of other libraries**: not
  installed.  No INFO library or INFO files in the collection (`^X I`
  fails); RMAIL's library is not in the collection either (and ITS RMAIL
  files are not TENEX's MESSAGE.TXT: not tried); DIRED, KBDMAC, GRIND,
  MAZLIB, CHESS, VARG, ... exist compiled and are repaired as well as
  `[PURE]` (same checks pass for dired, kbdmac, grind, chess, mazlib,
  mqrepl, nabstr, varg), but were not installed or tried; WORDAB, PL1LIB,
  XWORDA are IVORY-purified (another layout) and still have bad names.
* The SUMEX `EMACS.INIT` prints SUMEX's 1979 news ("NEMACS (emacs version
  135) has been renamed...") at every start without a file argument: the
  file as it was; a site would replace it.
* The screen's first line is not cleared at start-up until the first
  full redisplay (`^L`); on `^X ^Z` TECO sends `ESC Y 6 SP` after it has
  switched the terminal to ANSI mode (a stray `6 ` before the EXEC's `@`).
  Both are TECO 886's.
* M-X works (Altmode X, name, Return): `List Loaded Libraries` shows
  PATCH and EMACS; `M-X Info` says `OPN0104 DSK:<GUEST>INFO.^V:EJ;0 GTJFN:
  Old file required?`.  EXEC JCL (`EMACS FOO.TXT`), auto-save, `^H` help,
  `C-X C-F` not tried.
* The `[PURE]` is a compiled library from the tape, repaired by program:
  its correctness rests on the checks above.

## Time

From a fresh System C image (`rt remove 5`, `rt make 5`), measured
22 Dec 2026: `rt up` 58 s, `mkdir.exp` a few seconds, `build` 219 s,
`mklibs.py` under a second, `install.exp` (with the dump) 136 s, `test`
63 s: 522 s in all, every step PASS.

## Installed (third round, 22 Dec 2026)

`tools/stuffed build-all` makes EMACS with `steps` (mkdir.exp, build,
mklibs.py, install.exp, which now also fetches the dump, 433 s), `collect`
takes TECO.SAV and TECPUR.SAV (886), the repaired `[PURE]`, EINIT, PATCH,
EMACS.INIT and the dump into `seed/userland-stuffed/emacs`, and
`STUFFED=1 system-c/run.sh install` puts them into `<EMACS>` (and the dump
as `<SUBSYS>EMACS.SAV`) from the tape.  The check passes on the installed
system with the patched ncp-telnet; with arpa's own client the job hangs
at its first screen, as described above.

RESULT: PARTIAL (EMACS 133 runs and edits/saves on 1.34 over TELNET, TECO from source, [PURE] compiled from the tape (repaired), EINIT from source; needs ncp-telnet-tenex.patch in arpanet-zoo; no INFO/TAGS/RMAIL)
