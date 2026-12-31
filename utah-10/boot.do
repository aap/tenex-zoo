; Fresh packs, the monitor loaded: stops in EDDT; SYSLOD$G starts the
; refresh dialogue (simh/syslod.do does it for run.sh install).
send delay=1M
do simh/hardware.do
do simh/load.do
