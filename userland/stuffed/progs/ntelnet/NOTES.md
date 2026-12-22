# NTELNET (Dodds, 28 Jun 1974), MACRO + BCPL

Source: `tenex/cusps/ntelne.mac` (`<DODDS>TELNET.MAC;92`, 28 Jun 1974, "corrected
operation with screen terminals", the host-names lister, no EOLs to non-terminals;
earlier: Dodds's conversion of TELNET to BCPL-coded primitives, 10 Apr 1974,
new option negotiation: `option.state.for.current.conn`, `recognized.options`,
echo, timing-mark, suppress-GA, data-mark timeout, `do...` for sending new
protocol commands by hand).  `ntelnet.runfil` is its build: BCPL compile of
`NTLPRM` (`ntlprm.bcp`, "primitive package for TELNET": SNDCH, RCVCH, TRNSMT, DOOPT,
DOAICP ... 31-JUL-75 version), MACRO `NTELNE`, then LOADER with `<BCPL>NETLIB.REL`, entry 140, SAV.

## What was done
`MACRO` assembles `NTELNE.MAC` as it is: `NO ERRORS DETECTED` (36 s; no edits; the
`NTELNE.REL` is in `work/out`).  The LOADER then stops with
`?CANNOT FIND FILE FORLIB`: the usual sign of undefined globals (PLAYBOOK): the
`EXTERN`s of line 203-206 (SNDCH, TRNSMT, SNDSYN, RCVCH, DOOPT, DNTOPT, WILOPT, WNTOPT,
SUBOPT, INSRCV, DOAICP, INITPK, DSCNXE, DRCNXE, DSCNCT, RTNSST, SETSST, CLRSST, RSITM,
RSOTM, RTOPTS, ZINSCT, BRKSND, RTSJFN, RTRJFN, STRPCH, RTNOSC, RTNISC) are all in `ntlprm.bcp`.

## Why BLOCKED
The collections have **no BCPL compiler** (the inventory's "BCPL ... a BCPL compiler: none")
and none of what `ntlprm.bcp` includes: `<bcpl>head`, `<bcpl>utilhead`,
`<bcpl>nlhead` (and `jshead` for TELPRM), nor `<BCPL>NETLIB.REL`.  The only BCPL
file is IMSSS's `subsys/bcplb2.rel.4` (a run-time library, not the compiler, not NETLIB).
Hand-translating the 1000-line BCPL package to MACRO would not be a rebuild
from source and is not a minimal edit.

Smallest next steps: (a) find a BCPL compiler for TENEX and its headers (BBN
`<BCPL>`: BCPL.SAV, HEAD.BCP, UTILHEAD.BCP, NLHEAD.BCP, NETLIB.REL) or (b)
decide to write the 28 primitives in MACRO as a replacement library ("NTLPRM.MAC") on its own work-list item.

Difference from the installed TELNET (3.5 of 14 Jun 1974 = the same Dodds
line, before the BCPL conversion in the file's own history order; the installed
source has no external primitives): NTELNET does the option negotiation with the new
protocol (option states per connection, recognised options, Timing-Mark,
Suppress-GA, data-mark time-out) in BCPL primitives.

RESULT: BLOCKED (BCPL compiler, headers and NETLIB absent; the MACRO half assembles cleanly)
