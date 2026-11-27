; Install dialogue for SRI-AI (SRI-AIC TENEX 1.33.23, PARAMS.AIK): refresh the
; disk, make the bit table, run DLUSER and then the EXEC from DECtape in the
; mini-exec, give the date.  Rules with the same string fire in order; a match
; uses up the output before it, so the mini-exec's letter and its argument go
; together (see ../system-c/simh/syslod.do).
expect "\n" sleep 1; send "SYSLOD\033G"; continue
; DSKINI lists the 16 possible packs (0-7 ONLINE), FILINI asks:
expect "CLOBBER THE DISC BY RE-INITIALIZING?" send "Y"; continue
; No clock with the date (no RTICLK): SPECJL starts a job on the CTY by itself
; (GTAD < 0); with no <SYSTEM>EXEC.SAV yet it is the mini-exec ("NO EXEC", ".").
expect "\n." send "I"; continue
expect "NIT BIT TABLE" send "."; continue
; SRI's DSKRBS asks first (DSK.MAC:426)
expect "ANY BADSPOTS? (Y OR N)" send "N"; continue
; DLUSER makes the directories (the mini-exec job has all capabilities)
expect "\n." send "G"; send after=2M "DTA0:DLUSER.SAV\r"; continue
expect "[Confirm]" send "\r"; continue
expect "\n." send "S"; send after=2M "."; continue
expect "DUMP OR LOAD?" send "L"; continue
expect "\nFILE:" send "DTA0:USERS.TXT\r"; continue
expect "[Old file]" send "\r"; continue
; then the EXEC (EXEC 1.51), which asks the date: run.sh puts today with the
; year 75 in SRIDATE
expect "\n." send "G"; send after=2M "DTA0:EXEC.SAV\r"; continue
expect "[Confirm]" send "\r"; continue
expect "\n." send "S"; send after=2M "."; continue
expect "MM/DD/YY HH:MM --" send "%SRIDATE%\r"; continue
