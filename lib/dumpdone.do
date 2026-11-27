; After a DUMPER dump on a system with a line printer (the rebuild.do files;
; done from the action of the rule on "TOTAL PAGES DUMPED =", so that these
; rules are armed only now): DUMPER prints its listing and returns to the
; EXEC.  Then shut down: QUIT to the mini-exec, H (HALT TENEX), . to confirm.
expect "DONE.%CTYNL%@" send "ENABLE OPERATOR\rQUIT\r"; continue
expect "!QUIT%CTYNL%." send "H."; continue
expect "HALT TENEX." do ../lib/halted.do; continue
