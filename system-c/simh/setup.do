; System C, after the EXEC has started from DECtape: log in as OPERATOR, save
; the EXEC, DLUSER and DUMPER on the disk, ERROR.MNEMONICS and the BUGTABLE.
; COPY and SSAVE print "[New file]" and wait for RETURN to confirm.
; JOB0 looks for <SYSTEM>BUGTABLE.BBN-SYSTEM-C with the version SVNUM, 13400.
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE\r"; continue
expect "\n!" send "MOUNT DTA0:\r"; continue
expect "\n!" send "GET DTA0:EXEC.SAV\r"; continue
expect "\n!" send "SSAVE 0 777 <SYSTEM>EXEC.SAV\r"; continue
expect "[New file]" send "\r"; continue
expect "\n!" send "COPY DTA0:DLUSER.SAV <SYSTEM>DLUSER.SAV\r"; continue
expect "[New file]" send "\r"; continue
expect "\n!" send "COPY DTA0:USERS.TXT <SYSTEM>USERS.TXT\r"; continue
expect "[New file]" send "\r"; continue
expect "\n!" send "RESET\r"; continue
expect "\n!" send "GET DTA0:DUMPER.SAV\r"; continue
expect "\n!" send "SSAVE 0 777 <SUBSYS>DUMPER.SAV\r"; continue
expect "[New file]" send "\r"; continue
expect "\n!" send "COPY DTA0:ERROR.MNE <SYSTEM>ERROR.MNEMONICS\r"; continue
expect "[New file]" send "\r"; continue
expect "\n!" send "COPY DTA0:BUGTAB.C <SYSTEM>BUGTABLE.BBN-SYSTEM-C;13400\r"; continue
expect "[New file]" send "\r"; continue
expect "\n!" send "UNMOUNT DTA0:\r"; continue
