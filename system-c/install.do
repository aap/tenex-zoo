; Fresh install: refresh the five packs, DLUSER and EXEC from the boot DECtape,
; then the userland from magtape (with STUFFED=1 also the stuffed userland).
; Ends logged in as OPERATOR at "!".
send delay=1M
do simh/hardware.do
do simh/syslod.do
do simh/setup.do
do ../userland/install.do
; the stuffed userland (run.sh: STUFFED=1), or nothing
do media/stuffed.do
expect "\n!" send "DAYTIME\r"; continue
do simh/load.do
continue
