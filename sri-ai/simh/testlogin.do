; ../userland/test.do: from the boot to GUEST's login on the CTY.  No clock
; with the date: the EXEC that SPECJL starts on the CTY asks for it
; (simh/diskboot.do answers) and then prompts; that is the first "@".
expect "\n@" send "LOGIN GUEST SECRET 1\r"; continue
