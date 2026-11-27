; Install dialogue for System C (BBN TENEX 1.34): refresh the disk, make the
; bit table, run DLUSER and then the EXEC from DECtape in the mini-exec
; (monitor manual, "Refreshing the Disk").  Rules with the same string fire
; in order; a match uses up the output before it, so the mini-exec's
; completions ("ET FILE", "TART") are not waited for: the command letter and
; its argument go together ("TART" would also match "RESTARTING", and "FILE:"
; the bad spot question).
expect "\n" sleep 1; send "SYSLOD\033G"; continue
expect "CLOBBER THE DISC BY RE-INITIALIZING?" send "Y"; continue
; The RTI clock gives the date, so no job is started on the CTY to ask for it;
; control-C starts one.  With no EXEC on the disk yet it lands in the mini-exec.
expect "TENEX IN OPERATION" send after=50M "\003"; continue
expect "\n." send "I"; continue
expect "NIT BIT TABLE" send "."; continue
; file name, confirmation, control-Z ends the (empty) bad spot list
expect "READ BADSPOTS FROM FILE:" send "TTY:\r"; continue
expect "[Confirm]" send "\r"; send after=2M "\032"; continue
; DLUSER makes the directories (the mini-exec job has all capabilities)
expect "\n." send "G"; send after=2M "DTA0:DLUSER.SAV\r"; continue
expect "[Confirm]" send "\r"; continue
expect "\n." send "S"; send after=2M "."; continue
expect "DUMP OR LOAD?" send "L"; continue
expect "\nFILE:" send "DTA0:USERS.TXT\r"; continue
expect "[Old file]" send "\r"; continue
; then the EXEC
expect "\n." send "G"; send after=2M "DTA0:EXEC.SAV\r"; continue
expect "[Confirm]" send "\r"; continue
expect "\n." send "S"; send after=2M "."; continue
