; test.sh, part 1 (run.sh test): a fresh install as install.do, then as
; OPERATOR: TECO writes TEST.TXT, TYPE shows it; TECO writes HELLO.MAC,
; MACRO (MACRO 50) assembles it, LOADER loads it, START runs it, SAVE saves
; it as HELLO.SAV; INTERLISP adds, defines a function and calls it; halt
; TENEX and leave the simulator.  check.do (part 2) boots again and looks.
;
; All expect rules are armed at once (see rebuild.do); every string here is
; either unique in the run or the next of its kind, in order.  The CTY ends
; lines with CR LF.
send delay=1M
set console log=%LOG%
do simh/hardware.do
do simh/syslod.do
do simh/setup.do
do simh/userland.do
expect "\n!" send "TECO\r"; continue
; TECO 1.29 runs a command at its ESCAPE (a second one would be an empty
; command, and another "*"): EW opens the file for writing, I inserts, EX
; writes it and exits
expect "\n*" send "EWTEST.TXT\033"; continue
expect "\n*" send "IHELLO FROM SUMEX ON THE KI10\r\n\033"; continue
expect "\n*" send "EX\033"; continue
expect "\n!" send "TYPE TEST.TXT\r"; continue
expect "\n!" send "TECO\r"; continue
expect "\n*" send "EWHELLO.MAC\033"; continue
expect "\n*" send "I        TITLE HELLO\r\n        SEARCH STENEX\r\nSTART:  HRROI 1,[ASCIZ /HELLO FROM MACRO ON THE KI10\r\n/]\r\n        PSOUT\r\n        HALTF\r\n        END START\r\n\033"; continue
expect "\n*" send "EX\033"; continue
expect "\n!" send "MACRO\r"; continue
expect "\n*" send "HELLO=HELLO\r"; continue
expect "\n*" send "\003"; continue
expect "\n!" send "LOADER\r"; continue
; LOADER: the file, and ESCAPE to end (load and exit)
expect "\n*" send "HELLO\033"; continue
expect "\n!" send "START\r"; continue
; SAVE with ESCAPE: the EXEC fills in the range (TO) and asks (ON)
expect "\n!" send "SAVE \033"; continue
expect "(TO)" send "\033"; continue
expect "(ON)" send "HELLO.SAV\r"; continue
expect "[New file]" send "\r"; continue
; INTERLISP prompts with "_" on a new line (after a greeting that varies:
; "Hi.", "Hello.").  The reader takes a
; list at its closing parenthesis, so no RETURN after it.  Control-C back
; to the EXEC.
expect "\n!" send "LISP\r"; continue
expect "\r\n_" send "(PLUS 2 3)"; continue
expect "\r\n5\r\n_" send "(DEFINEQ (SQUARE (X) (TIMES X X)))"; continue
expect "\r\n(SQUARE)\r\n_" send "(SQUARE 12)"; continue
expect "\r\n144\r\n_" send "\003"; continue
; shut down: QUIT to the mini-exec, H (HALT TENEX) and . to confirm
expect "\n!" send "RESET\r"; continue
expect "\n!" send "QUIT\r"; continue
expect "QUIT\r\n." send "H."; continue
expect "HALT TENEX." do ../lib/halted.do; continue
do simh/load.do
continue
