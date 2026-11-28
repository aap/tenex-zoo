; Fresh install: refresh the seven packs (and the drums), DLUSER and EXEC from
; the boot DECtape, then the userland from magtape.  Ends logged in as
; OPERATOR at "!".
send delay=1M
do simh/hardware.do
do simh/syslod.do
do simh/setup.do
do simh/userland.do
expect "\n!" send "DAYTIME\r"; continue
do simh/load.do
continue
