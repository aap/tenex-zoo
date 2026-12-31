; Install dialogue for UTAH-10 (TENEX 1.28): refresh the disk, make the bit
; table, then the EXEC from the boot DECtape in the mini-exec, the date.
; Rules with the same string fire in order; a match uses up the output
; before it, so the mini-exec's letter and its argument go together (see
; ../../system-c/simh/syslod.do).  The mini-exec of 1971 (swpmon.mac, EXEC2):
; I init bit table, M mount DECtape, G get file, S start, H halt, R reset.
expect "\n" sleep 1; send "SYSLOD\033G"; continue
expect "CLOBBER THE DISC BY RE-INITIALIZING?" send "Y"; continue
; with no <SYSTEM>EXEC.SAV yet job 1 is the mini-exec ("NO EXEC", ".")
expect "\n." send "I"; continue
expect "NIT BIT TABLE" send "."; continue
; DSKRBS (rp2drv.mac) reads the bad spots from a file: none, ^Z on TTY:
expect "READ BADSPOTS FROM FILE:" send "TTY:\r\r\032"; continue
; the boot DECtape must be mounted (M0) before G can read it, and attached
; with write access (simh/load.do), or MOUNT fails.  EXEC.SAV is a plain
; save file there: 1.28's GET takes a sharable one only from the disk
; (swpmon.mac .GET, SGET: SSAVX1); the G's file name waits for a RETURN
expect "\n." send "M0"; continue
expect "MOUNT DTA0\r\n." send "G"; send after=2M "DTA0:EXEC.SAV\r"; continue
expect "GET FILE DTA0:EXEC.SAV" send after=20M "\r"; continue
expect "\n." send "S"; send after=2M "."; continue
expect "MM/DD/YY HH:MM --" send "%UDATE%\r"; continue
expect "PLEASE RECONFIRM:" send "\r"; continue
