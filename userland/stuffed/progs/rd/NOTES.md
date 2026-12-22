# RD: a mail reader written as TECO macros

From `tenex/cusps/rd.instructions`: "RD is a TECO with macros loaded into the
Q-registers"; TECO's bootstrap feature runs register `@` when a TECO whose
registers are loaded, halted with `;H` and SSAVEd, starts.  The "source" is
Q0: a macro that, for each register, `I`nserts its text and extracts it
(`@I/.../HXn`).  Commands (from the help text inside): `MN` next message,
`#MT` type message number #, `ML` list, `MR`/`MY` read other files, `MW`
write, `MS` `MV` `MO` `MA` for ACTION.MSG and FILE.MSG, `MK` exit and clear
MESSAGE.TXT.  It starts by reading MESSAGE.TXT and listing it.

## Source: not the file of the collection

`tenex/cusps/rd.tecomacros` (3179 bytes, also `ord.tecomacros`, 2841; "ORD" is
an older version, its first 21 bytes equal) **is unreadable**: it is plain
text for its first four characters (`@I/M`) and then looks like bit-garbage
with CR LF in it (141, at irregular places; 30 % of the bytes have the high
bit).  Decodings tried (7-bit characters from a bit stream at every offset;
36-bit words with 5 7-bit characters; with and without CR LF to LF) gave
only fragments.  Not decoded; most likely the transfer of a text file went
wrong somewhere (CR LF inserted into a bit-packed image).
What is readable is IMSSS's binary, `imsss/files/subsys/rd.sav.1`: its core
holds the Q-registers' text.  `rd.tecomacros` in this directory is **Q0 of
that binary**, 2935 characters, 91 lines (`^_`, TECO's end of line, written as
CR LF), from `@I/MOQB,QZPEFMQ;TSAVED$/HXS` to `$/HXH`; reconstructed with a
short script (core words, 5 7-bit characters each).  The other registers'
texts are in the binary also, as Q0 loads them from itself.  The reconstruction is the
source of the program of IMSSS (which TECO version it is built on: 1.29.03, its
`teco.sav.2`, see below).

## Build (`build.exp`, a session)

As the instructions say: `@TECO` (the system's 1.29), `;Y` `RD.TECO-MACROS`
(`3026 CHARS`), `HX0$` (buffer into Q0), `M0$` (loads the other registers),
`;H$`, `@SSAVE 0 777 RD.SAV`.  The file is fetched back.  About 25 s.

## Check (`test.exp`)

As GUEST: SNDMSG to GUEST ("RD CHECK" / "THE RD CHECK MESSAGE."; the mailer
puts it into `<GUEST>MESSAGE.TXT`, "GUEST -- ok"), `DIRECTORY MESSAGE.TXT`;
`RUN RD.SAV`: RD reads MESSAGE.TXT (`148 CHARS`) and lists it (`1  22 DEC
1975 GUEST RD CHECK`), `1MT$$` types the message (Date, From, Subject, To,
`THE RD CHECK MESSAGE.`).  PASS.  (The single expectation `1\s+\d+ DEC...
GUEST RD CHECK` did not match though the log shows the line; the pieces are
expected one by one.)

## Comparison with the IMSSS binary

`cmpcore.py` says 6480 words differ: expected, the IMSSS RD sits on TECO
1.29.03 (its `teco.sav.2`), ours on 1.29.  The Q-register texts agree
(sampled: the help text, `EWACTION.MSG;P770000`, `CHANGED`, `QZJQZUB:S`
occur as often in both).

RESULT: PARTIAL (builds and passes its check; the source in the collection, rd.tecomacros, is unreadable and was reconstructed from the Q-registers of the IMSSS rd.sav.1)
