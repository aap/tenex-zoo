# EMACS on TENEX

System C (BBN-TENEX 1.34) has MIT's EMACS of 1979: type `EMACS` at the
EXEC.  It is the EMACS that SUMEX-AIM ran on TENEX in 1979 (version 133;
the herald says `EMACS Editor, version 133.886`), on ITS TECO 886 built
from source on System C.  How it was built, and from what:
`userland/stuffed/progs/emacs/NOTES.md`.

## Your terminal

EMACS draws the screen for a VT100 (System C's terminals are network
virtual terminals; EMACS takes any of them for a VT100).  TECO 886 drives
a VT100 in its VT52 mode:

* **xterm**: works as it is; EMACS switches it into VT52 mode and back.
* **any other terminal** (tmux, GNOME Terminal, Konsole, ...): run the
  TELNET through the translator,

      python3 userland/stuffed/progs/emacs/vt52ansi.py arpa telnet bbn-tenex

The TELNET client needs two changes for EMACS (TENEX waits for an answer
to a `DONT BINARY` that the stock ncp-telnet does not send, and Return
must arrive as CR NUL): `userland/stuffed/progs/emacs/ncp-telnet-tenex.patch`,
for arpanet-zoo's `linux-ncp/apps/telnet.c` (`-z`).

## Keys

| | |
|---|---|
| `C-X C-V` file Return | visit a file |
| `C-X C-S` | save |
| `C-X C-Z` | back to the EXEC (`CONTINUE` returns) |
| `C-X B` name Return | switch buffer |
| `C-S`, `C-R` | incremental search |
| `C-K`, `C-W`, `C-Y` | kill line, kill region, yank |
| Altmode (Escape) | Meta: `Esc X` is M-X |
| `C-L` | redraw the screen |

`^C` inside EMACS is EMACS's (a Control-Meta prefix), not TENEX's.  Your
own `EMACS.INIT` in your login directory replaces the default one
(`<EMACS>EMACS.INIT`, SUMEX's, which prints SUMEX's news of 1979).

Not there: INFO, TAGS, RMAIL and the other libraries (no sources or
damaged copies in the collections; see NOTES).
