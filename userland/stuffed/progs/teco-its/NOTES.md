# ITS TECO 886 for TENEX (the first step of EMACS)

MIT's TECO, the engine of EMACS, from the EMACS 142 distribution for
TWENEX that is in the tenex repository (`tenex/other/emacs/142/`).  The
source has `10X` (TENEX) conditionals next to `20X` and ITS; MIDAS sets
`10X` itself when it runs on TENEX (`.OSMIDAS`).

* Source: `tenex/other/emacs/142/teco.mid.886` (23050 lines, MIDAS).  Also
  there: `teco.mid` and `teco.mid.783`, and `tenex/other/teco/teco-714.mac`,
  `teco-877.mac` (MIDAS sources too).
* Assembler: **MIDAS 419**, the IMSSS binary `imsss/files/subsys/midas.sav.1`
  ("NOTPUR MIDAS.419"), sent with the build (a seed: MIDAS's own source
  `tenex/other/midas/midas.mid` needs `TNXDFS`/`TWXBTS` insert files that
  are not in the collections).  It runs on 1.34 as it is.
* Build (`build.exp`, a session, because MIDAS asks questions while it
  assembles): `TECO.886` to MIDAS; IIT JSYS type 0 (1.34 has neither BBN's
  247 nor SUMEX's 630); the GTTYP index of each display terminal TECO
  knows: VT52 15, VT100 16 (1.34's TTYSRV has types 0-16 with 15 and 16
  free; the EXEC's TERMINAL command can set them), the others none; glass
  TTYs: 12 (1.34's "SCOPES").  `TECO.SAV` comes out directly.  MIDAS's run
  time 3.2 s; the whole build about 3 minutes (the 137000-word source takes
  most of it).
* Edit (`edits.diff`), one: in the delimiter table INIDLM the entry for CR
  is `ASCII / <CR>   /`, five characters with a bare CR.  In the archive that
  CR has become CR LF (every line ends in CR LF there), which makes the
  entry six characters: `WRONG TABLE LENGTH` at INIDLM+202.  The edit puts
  the bare CR back.  (The harness keeps bare CRs and control characters in
  sources since this.)
* Check (`test.exp`): `IMPURE TECO.1`, prompt `&`; `IHELLO, WORLD$$`,
  `HT$$` types `HELLO, WORLD`.
* Odd: the herald says `TECO.1`: MIDAS 419 on TENEX takes `.FNAM2` from the
  file's version, not its extension (the TWENEX installation notes say the
  version must be in the extension); naming the source `TECO.MID;886` should
  give `TECO.886` -- not tried.

What EMACS needs from here (a worker task, difficulty 4): start TECO at
PURIFY to write `TECPUR` and a pure TECO (`twenex.instal`); load the
compiled libraries `emacs._ej`, `einit._ej` ... as `emacs.ctl` does
(`MMRUN PURIFY DUMP NEMACS.SAV`: the PURIFY library is not in the
collection, EINIT may serve); a `<EMACS>` directory (the 10X file names are
`<EMACS>TECPUR.SAV;n`, `teco.mid.886` line 1128); terminal types; check:
EMACS edits a file on a VT100 over TELNET.

RESULT: DONE (TECO); EMACS: next step
