; UTAH-10, after the EXEC has started from DECtape and the date is in: the
; users (DLUSER from the boot DECtape: the mini-exec's job is logged in as
; directory 1 and may ENABLE), then the EXEC, DLUSER, DUMPER onto the disk,
; and the files of the boot DECtape that belong in <SYSTEM>.  SSAVE and COPY
; print "[New file]" and wait for RETURN to confirm.  The monitor looks for
; <SYSTEM>BUGTABLE.IMG and MONSYMS.TBL with the version 128.
; A RETURN that confirms comes a moment after the question: the EXEC clears
; the typeahead (CFIBF) before it reads the confirmation (XSUBRS.MAC TCONF).
expect "\n@" send "ENABLE\r"; continue
expect "\n!" send "RUN DTA0:DLUSER.SAV\r"; continue
expect "DUMP OR LOAD?" send "L"; continue
expect "\nFILE:" send "DTA0:USERS.TXT\r"; continue
expect "[Old file]" send after=10M "\r"; continue
; DLUSER ends with two prompts (the RETURN that confirmed its file is read
; again by the EXEC)
expect "\n!" continue
expect "\n!" send "GET DTA0:EXEC.SAV\r"; continue
expect "\n!" send "SSAVE 0 777 <SYSTEM>EXEC.SAV\r"; continue
expect "[New file]" send after=10M "\r"; continue
expect "\n!" send "RESET\r"; continue
expect "\n!" send "GET DTA0:DLUSER.SAV\r"; continue
expect "\n!" send "SAVE 20 17777 <SYSTEM>DLUSER.SAV\r"; continue
expect "[New file]" send after=10M "\r"; continue
expect "\n!" send "RESET\r"; continue
expect "\n!" send "GET DTA0:DUMPER.SAV\r"; continue
expect "\n!" send "SAVE 20 37777 <SUBSYS>DUMPER.SAV\r"; continue
expect "[New file]" send after=10M "\r"; continue
expect "\n!" send "RESET\r"; continue
expect "\n!" send "COPY DTA0:USERS.TXT <SYSTEM>USERS.TXT\r"; continue
expect "[New file]" send after=10M "\r"; continue
expect "\n!" send "COPY DTA0:BUGTAB.IMG <SYSTEM>BUGTABLE.IMG;128\r"; continue
expect "[New file]" send after=10M "\r"; continue
expect "\n!" send "COPY DTA0:MONSYM.TBL <SYSTEM>MONSYMS.TBL;128\r"; continue
expect "[New file]" send after=10M "\r"; continue
expect "\n!" send "COPY DTA0:ERROR.MNE <SYSTEM>ERROR.MNEMONICS\r"; continue
expect "[New file]" send after=10M "\r"; continue
expect "\n!" send "LOGOUT\r"; continue
expect "LOGOUT\r\n" send after=50M "\003"; continue
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE\r"; continue
