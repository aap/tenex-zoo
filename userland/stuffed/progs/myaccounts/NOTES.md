# MY-ACCOUNTS

"MY-ACCOUNTS EPHEMERON" (Jim Lieb, SUMEX, 7 Nov 1974): tells a user which
accounts he may charge computer time to.

**How to use it.**  `@RUN MY-ACCOUNTS`.  It takes the login directory (the
connected directory if the user is ENABLED) and finds its line in the
site's accounting file `<ACCOUNTS>NAMES.TXT`: one line per directory,
`NAME:account,account,account*,account` (colon after the name; the account
followed by `*` is the default; the file is read with SIN up to colons and CRs; an EOF
interrupt ends a failed search).  It prints `NAME HAS A DEFAULT ACCOUNT: x`, then `AND ACCOUNTS:`
and the others (in the reverse order of the file), or, if the name is not found,
`YOU DO NOT EXIST--PLEASE CHECK WITH <RINDFLEISCH> OR <CARPENTER> TO GET YOU
ON THE ACCOUNTING FILES`; file errors are printed with ERSTR.

* Source: `tenex/cusps/myaccounts.mac` (`SEARCH STENEX`).  Built as `MYACCO` (six
  characters for MACRO).
* Build (`build.rcp`): MACRO, LOADER, `SSAVE 0 777 MYACCO.SAV`: no errors,
  no undefined, 27-31 s.
* Edit (`edits.diff`), one: `DIR=6` becomes `DIRN=6`.  The source names an accumulator `DIR`
  and also uses the JSYS `DIR` (disable interrupts) at START: the user symbol wins over
  STENEX's, `DIR` assembled as the word 6 and the program stopped with `ILLEG INST 6
  AT 146`.  The accumulator is never used under that name.
* Data: `<ACCOUNTS>` exists on System C (it holds only `FACT.`); `NAMES.TXT` did not.  `setup.exp` (OPERATOR) copies our
  `names.txt` (`OPERATOR:1*`, `GUEST:7,8*,9`, `WHEEL:3`) there; this is
  site data, not part of the program, and has to be made when the program is installed.
* Check (`test.exp`): after `setup.exp`: `GUEST HAS A DEFAULT ACCOUNT: 8 / AND ACCOUNTS: 9 7`;
  without the file it accepts the error `GTJFN: Old file required`.  PASS after setup.

RESULT: DONE
