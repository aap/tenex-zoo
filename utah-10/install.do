; Fresh install: refresh the packs, the EXEC from the boot DECtape, the date,
; the users (DLUSER), the EXEC, DLUSER and DUMPER on the disk, then the
; programs from the DUMPER tape.  Ends logged in as OPERATOR at "!".
send delay=1M
do simh/hardware.do
do simh/syslod.do
do simh/setup.do
do simh/userland.do
expect "\n!" send "DAYTIME\r"; continue
do simh/load.do
continue
