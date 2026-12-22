# SAIL on 1.34: the runtime segment from HISAIL (pilot)

Not a program build: what SAIL needs on System C, measured.  SAIL matters
because 116 source files of the collections are SAIL (TV, BBD, POST,
DIABLO, MEDIA, the IMSSS tools) and some 80 IMSSS binaries are SAIL
programs.  No SAIL compiler or runtime source is in the collections.

What is there (IMSSS tape): `subsys/sail.sav.29` (a compiler that wants
`<SAIL>T-7-SAISG8.SAV`, absent), **`subsys/hisail.sav.6`** ("Tenex SAIL
8.1 9-20-79", its runtime in its own pages 630-671), `subsys/saisg5.sav.8`
(an older segment at pages 650-671), `subsys/lowtsa.rel.18` (module LOWER:
the transfer vector of `T-7-HGHSG8` at 725013-725510, 308 entry points, and
100 data symbols).  The SAIL binaries ask for `T-2-SAISG7` (5), `T-4-SAISG8`
(7), `T-5-SAISG8` (9), `T-6-SAISG8` (10), `T-7-SAISG8` (7) or
`T-7-HGHSG8` (64: EDIR, TV, TVEDIT, FINGER, LINEPR, DIABLO, MEDIA, RECORD,
VOICE ...).

Measured (E):

1. `setup.exp` (as OPERATOR): `<SAIL>` made with `^E CREATE` (protection
   777777 like `<LISP>`), `GET HISAIL.SAV`, `SSAVE 630 671
   <SAIL>T-6-SAISG8.SAV` (35 pages; its transfer vector: 332 JRSTs at
   630013-630526), protection 777752.
2. `test.exp` (as GUEST): TMERGE ("Text page merger!"), CSEARCH ("LIBRARY
   search routine (compiled 24-AUG-76)") and MSG ("MSG -- version of 15
   June 1977") start and prompt.  HISAIL compiles `hello.sai` ("End of
   compilation.", `HELLO.REL` made) and then stops with `ILLEG INST
   104000000614 AT 500300` (PTINF, a SUMEX JSYS, after the compilation).
3. `saisg5.sav.8` put in as `T-7-HGHSG8.SAV`: EDIR says `ILLEG INST 0 AT
   725244` (wrong segment: it sits at 650-671).
4. `HELLO.REL` requests the library `DSK:<SAIL>HLBSA8` (block 17) and needs
   `$PSTR`, `BEXIT`, `.UINIT`: **HLBSA8.REL is in no collection**, so
   nothing compiled can be linked yet.  LOWTSA's vector (308) is not T-6's
   (332): rebasing it is not safe.

What a working SAIL needs (WORKLIST: SAIL-LIB, SAIL-PTINF):
* a link library for T-6 (`HLBSA8.REL`), reconstructed from the segment
  (the entry names of its vector, matched through what the code does; data
  symbols from LOWTSA where they are GOGTAB offsets) -- Opus, days -- or
  the SAIL sources from outside these collections;
* PTINF at HISAIL's 500300 made harmless (a one-word binary patch of a
  binary-only compiler: to be decided by the owner);
* then the SAIL programs with source here (TV, BBD, POST, DIABLO, MEDIA,
  2SIDES, SEARCH, the IMSSS tools) become ordinary work list items.

Without that, installable now (binary only, like INTERLISP): the segment
and the IMSSS programs that use T-6 (MSG, TMERGE, CSEARCH, POST, BBD,
NEWFILES, MULFILES, MOD3-TV, NEWNON), each after a check of what it does
on 1.34 (BBD and NEWFILES use PSTIN).

RESULT: PARTIAL (runtime works for T-6 binaries; no link library)
