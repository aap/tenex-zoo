# NOTIFY (SUMEX 1975)

"NOTIFY" (SUMEX, Cower 1-Apr and 15-Jul 1975; MAH 12/74): the operator's
message to terminals.  It asks `TTYS:` (octal line numbers separated by
commas, `n-m`, `-1` for all, `A` the ARPANET lines, `T` the Tymnet lines;
RETURN ends) and `MESSAGE:` (^A deletes a character, ^X the message, ^D
ends it), then types the message on each of those terminals that has a job,
waiting for busy ones and listing them.

**How to use it.**  `@NOTIFY` as OPERATOR or WHEEL (`ENABLE` first) to reach
other users' terminals; anyone may send to his own.

* Source: `tenex/cusps/notify.mac` (296 lines).  Installed as
  `<SUBSYS>NOTIFY.SAV`; the IMSSS NOTIFY of 1970 (`progs/notify`) as
  `NOTIFY70.SAV`.
* The GTBLT stand-in (work list B2): `../../lib/gtblt.mac`, `gtbdef.mac`
  (as GWATCH).  The table it reads with GTBLT is TTYJOB (line -> job): in
  1.34's GETAB.  TYMLIN and NVTLIN (SUMEX's line ranges for `T` and `A`) are
  not: SYSGT gives 0, so `A` and `T` mean line 0 alone.
* Build (`build.rcp`): no errors; about 40 s.  No edits.
* Check (`test.exp`, GUEST): `TTYS:` its own line (the session's terminal,
  `%TTY%` in the check script), `MESSAGE:` `HELLO FROM NOTIFY` ^D: the
  message comes back on the terminal right after the echo.  PASS.

RESULT: DONE
