; The display's demonstration (run.sh demo, LDS1=1; test.sh with LDS1=1):
; boot from the packs, as GUEST copy <SUBSYS>DPTEST.MAC, assemble it with
; MACRO 53A, load it with LOADER 55(64), save it, run it: A (ASNDP), C
; (ASNDC), G (STRDP: the square and the diagonal, frame after frame), T
; (TIME and RUNTM) some seconds later, S (RDSDP), P (STPDP), Q (RELDP,
; RELDC, HALTF); LOGOUT, halt TENEX.  The picture is in the scope file
; (run.sh: LDS1SCOPE); the console in %LOG%.
;
; All expect rules are armed at once (see rebuild.do): every string here is
; either unique in the run or the next of its kind, in order.  A RETURN that
; confirms "[New file]" comes a moment later (simh/setup.do says why).
send delay=1M
set console log=%LOG%
do simh/hardware.do
expect "\n" sleep 1; send "SYSGO1\033G"; continue
expect "MM/DD/YY HH:MM --" send "%UDATE%\r"; continue
expect "PLEASE RECONFIRM:" send "\r"; continue
expect "\n@" send "LOGIN GUEST SECRET 1\r"; continue
expect " ON TTY" send after=20M "COPY <SUBSYS>DPTEST.MAC DPTEST.MAC\r"; continue
; MACRO 53A (a 10/50 program: PA1050 runs it), then LOADER 55(64): /G ends
; the load; the EXEC's SAVE then writes pages 0-3 (the display list maps
; them all: DPTEST.MAC)
expect "DPTEST.MAC [New" send after=10M "\r"; send after=50M "MACRO\r"; continue
expect "MACRO\r\n" send after=50M "DPTEST_DPTEST\r"; continue
expect "ERRORS DETECTED" send after=50M "\003"; continue
expect "^C\r\n@" send after=20M "LOADER\r"; continue
expect "LOADER\r\n" send after=50M "DPTEST/G\r"; continue
expect "EXIT." send after=50M "SAVE 0 3777 DPTEST.SAV\r"; continue
expect "DPTEST.SAV [New" send after=10M "\r"; send after=50M "RUN DPTEST.SAV\r"; continue
; DPTEST's one-letter commands (no RETURN)
expect "COMMANDS: A C G" send after=20M "A"; continue
expect "ASNDP: PROCESS" send after=20M "C"; continue
expect "ASNDC: CONSOLE 0" send after=20M "G"; continue
; frames at about 45 a second; 600 million instructions are about 5 s
expect "STRDP: STARTED" send after=600M "T"; continue
expect "RUNTM" send after=100M "S"; continue
expect "EVENT" send after=20M "P"; continue
expect "STPDP: STOPPED" send after=20M "Q"; continue
expect "RELDP, RELDC" send after=50M "LOGOUT\r"; continue
expect "USER GUEST" do simh/testhalt.do; continue
do simh/load.do
continue
