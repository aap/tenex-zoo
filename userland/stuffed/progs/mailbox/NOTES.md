# MAILBOX FINDER (IMSSS, 2/4/75), MACRO, source incomplete

What it is (from the program's own text and strings): "MAILBOX FINDER (2/4/75) -- TYPE USER@SITE<CR>":
finds a person's mailbox by user and site, with options V (given site), A (all
sites), N (NIC ident), S (suppress hunting), from the data files
`<SUBSYS>MAILBOX.TEXT` (blocks of USER@SITE synonyms delimited by `\`, NIC idents as
8-character "sites", `#n` user id numbers, group entries) and `<SUBSYS>MAILBOX.HASH`
(a hash table made from the text by the program's own BUILD entry,
`REBUILD MAILBOX.HASH FILE`, entry vector word 3).  Used by IMSSS's mail
system to resolve names.  Not a mail program itself.

Source: `imsss/files/sources/mailbox.mac.1`.  **It is not an original source but
a disassembly of `mailbox.sav.3`**: labels `LX1`...`LX116`, constants shown as JOBDAT
symbols (`SUBI A,.JBUUO` is `SUBI A,40`; `CAIN A,.JBCNI` a character), data words disassembled as
instructions (`LX26: ANDCB 200000`), and the tape file begins with a
TITLE JOBDAT module that INTERNs symbols it never defines.  The data files on the tape
(`subsys/mailbox.text.2`, `.hash.2`) are cut to the first block (2556 bytes), `mailbox.build.1` is a binary.

## What was tried
Second module only (`mailbo.mac`, cut after `END ENTVEC`), with BBN's real
JOBDAT (`jobdat.mac.1`) for the `.JBxxx` EXTERNs: MACRO says `?20 ERRORS DETECTED`:
twenty labels are used and never defined: LX2 LX20 LX21 LX22 LX40 LX41 LX47 LX50 LX51
LX54 LX65 LX70 LX71 LX73 LX77 LX100 LX101 LX102 LX103 LX111 (all `MOVE/CAME reg,LXnn`:
the literal-pool words of the original, which the disassembly did not emit).
The other 58 labels are defined.

## Why BLOCKED, and the next step
The 20 words are in `mailbox.sav.3` but at addresses of the binary's layout (entry
vector at 220, ours at 60+), which the disassembly's order does not match,
so they cannot be read off by address.  Recovering them means aligning the instruction
stream of the binary with the source routine by routine (SUBR, HASHOK, SKIPIT, BUILD,
SCAN7 ...) and reading each literal off the matching instruction's address field: a
reconstruction of the source, as was done for RD, not a rebuild; filling them
by guess would invent.  Smallest next step: write that alignment as a script (match
the 400-odd code words of the binary against the assembled REL), generate
`LXnn:` definitions from it, check that the rebuilt SAV equals `mailbox.sav.3`
with `tools/cmpcore.py`, and complete the data files from the NIC ident list.  Until then the IMSSS binary can be installed as a
binary (WORKLIST H).

RESULT: BLOCKED (tape "source" is a disassembly with 20 undefined literal words; data files truncated)
