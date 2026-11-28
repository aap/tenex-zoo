; SUMEX, after the EXEC has started from DECtape, in the mini-exec's job
; (logged in as SYSTEM, which may ENABLE): save the EXEC on the disk, DLUSER
; makes the directories, DLUSER, the user list, DUMPER and ERROR.MNEMONICS
; to the disk.  COPY and SSAVE print "[New file]" and wait for RETURN.
expect "\n@" send "ENABLE\r"; continue
expect "\n!" send "MOUNT DTA0:\r"; continue
expect "\n!" send "GET DTA0:EXEC.SAV\r"; continue
expect "\n!" send "SSAVE 0 777 <SYSTEM>EXEC.SAV\r"; continue
expect "[New file]" send "\r"; continue
; SUMEX's CRDIR returns +1 always (JSYS.MAC CRDIR4), Lars Brinkhoff's DLUSER
; (the 1975 source) expects +2: it says "? CAN'T CREATE USER ... CONTINUING"
; for every user, and the directories are made all the same.
expect "\n!" send "RUN DTA0:DLUSER.SAV\r"; continue
expect "DUMP OR LOAD?" send "L"; continue
expect "\nFILE:" send "DTA0:USERS.TXT\r"; continue
expect "[Old file]" send "\r"; continue
expect "\n!" send "COPY DTA0:DLUSER.SAV <SYSTEM>DLUSER.SAV\r"; continue
expect "[New file]" send "\r"; continue
expect "\n!" send "COPY DTA0:USERS.TXT <SYSTEM>USERS.TXT\r"; continue
expect "[New file]" send "\r"; continue
expect "\n!" send "GET DTA0:DUMPER.SAV\r"; continue
expect "\n!" send "SSAVE 0 777 <SUBSYS>DUMPER.SAV\r"; continue
expect "[New file]" send "\r"; continue
expect "\n!" send "COPY DTA0:ERROR.MNE <SYSTEM>ERROR.MNEMONICS\r"; continue
expect "[New file]" send "\r"; continue
; the BUGTABLE, for the texts of BUGCHKs and BUGHLTs (SWPMON BUGLK: GTJFN of
; <SYSTEM>BUGTABLE.SUMEX-AIM with the version SVNUM, 13182): media/bugtable.do
; (run.sh), when the monitor has one
do media/bugtable.do
expect "\n!" send "UNMOUNT DTA0:\r"; continue
