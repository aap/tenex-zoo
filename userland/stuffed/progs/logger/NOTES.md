# LOGGER

(Hedberg, SUMEX, 10 Jun 1975): writes a line to a log for each login,
logout, EXEC and subsystem start: "DATE TIME NAME ACTION PATH" with the
kind of line (dial-up, Tymnet, ARPANET with the host, hardwired).  SUMEX's
EXEC ran it with the action code in AC 1 and the subsystem in AC 2.

* Source: `tenex/cusps/logger.mac` (300 lines).
* The GTBLT stand-in (work list B2): `../../lib/gtblt.mac` and
  `../../lib/gtbdef.mac`, as GWATCH (the tables NETAWD, NETSTS, NETBUF are in
  1.34's GETAB).
* Build (`build.rcp`): no errors; about 40 s.  No edits.
* What it needs and System C has not: SUMEX's EXEC to call it; the guest
  names of `<SYSTEM>GUESTS.^C.;` (see GUESTS); the SYSGT tables DIALIN,
  TYMLIN, NVTLIN (SUMEX's line ranges).
* Check (`test.exp`): run alone, it stops at the GTJFN of the guests file:
  `ILLEG INST 0 AT 150`.  PASS (for what it checks).  Not installed.

RESULT: PARTIAL (builds with the GTBLT stand-in; nothing on System C calls it, and it needs SUMEX's guest file and line tables)
