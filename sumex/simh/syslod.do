; Install dialogue for SUMEX (SUMEX-AIM TENEX 1.31.82): refresh the disk,
; make the bit table, the bad spots (none), then the EXEC from DECtape in
; the mini-exec, and the date.  All rules are armed at once; rules with the
; same string fire in order, and a match uses up the output before it, so
; the mini-exec's letter and its argument go together (see
; ../system-c/simh/syslod.do).
expect "\n" sleep 1; send "SYSLOD\033G"; continue
expect "CLOBBER THE DISC BY RE-INITIALIZING?" send "Y"; continue
; no EXEC on the disk yet: the mini-exec on the CTY ("NO EXEC", ".")
expect "\n." send "I"; continue
expect "NIT BIT TABLE" send "."; continue
; SUMEX's DSKRBS reads the bad spots from a file: TTY:, and control-Z ends it
expect "READ BADSPOTS FROM FILE:" send "TTY:\r"; continue
expect "[Confirm]" send "\r"; send after=2M "\032"; continue
; then the EXEC (EXEC 1.51), which asks the date: run.sh puts today with the
; year 77 in SUMEXDATE.  The job is the mini-exec's, logged in as SYSTEM.
expect "\n." send "G"; send after=2M "DTA0:EXEC.SAV\r"; continue
expect "[Confirm]" send "\r"; continue
expect "\n." send "S"; send after=2M "."; continue
expect "MM/DD/YY HH:MM --" send "%SUMEXDATE%\r"; continue
