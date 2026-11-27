; Fresh install: refresh the eight packs, DLUSER and EXEC from the boot DECtape,
; the date, then the userland from magtape.  Ends logged in as OPERATOR at "!".
send delay=1M
do simh/hardware.do
do simh/syslod.do
do simh/setup.do
do ../userland/install.do
expect "\n!" send "DAYTIME\r"; continue
do simh/load.do
continue
