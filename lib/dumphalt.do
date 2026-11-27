; After a DUMPER dump (the rebuild.do files of system-c, sri-ai and userland;
; done from the action of its rule on "TOTAL PAGES DUMPED =", so that these
; rules are armed only now): DUMPER then wants to print its listing on LPT:.
; System C has no LPT:; SRI-AI's rebuild.do detaches the emulated printer
; first, so that it is off line (see there).  Mostly DUMPER says "[LPT:
; Busy-", the monitor retries the OPENF every 3 s, the first of the two
; control-C rebuild.do types is lost there and the second gets the EXEC;
; sometimes the first control-C comes before that and gets the EXEC itself.
; Either way the first "^C" and EXEC prompt from now on mean the EXEC is
; back; the commands wait until the second control-C is over.  %CTYNL% is the
; CTY's line end (run.sh).
expect "^C%CTYNL%@" send after=30M "ENABLE OPERATOR\rQUIT\r"; continue
; shut down: QUIT to the mini-exec, H (HALT TENEX) and . to confirm
expect "!QUIT%CTYNL%." send "H."; continue
expect "HALT TENEX." do ../lib/halted.do; continue
