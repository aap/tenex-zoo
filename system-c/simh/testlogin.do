; ../userland/test.do: from the boot to GUEST's login on the CTY.  The RTI
; clock gives the date, so no job is started on the CTY: control-C starts one.
expect "TENEX IN OPERATION" send after=50M "\003"; continue
expect "EXEC 1.54\r\n@" send "LOGIN GUEST SECRET 1\r"; continue
