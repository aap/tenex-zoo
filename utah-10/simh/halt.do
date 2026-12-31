; Shut down from the EXEC's prompt (done from the action of a rule, so that
; these rules are armed only now).  TENEX 1.28's halt (the mini-exec's H)
; waits for DDMP, which only marks a changed page of a file for the disk at
; its next swap-out: pages still in a working set are not written, and a
; file written just before would be lost.  So the job that worked logs out
; first (its forks go, their pages are swapped out to the disk), a new one
; logs in, QUITs to the mini-exec, H (HALT TENEX) and "." to confirm.  The
; mini-exec then waits for DDMP and stops the scheduler, and prints nothing
; more: the simulator runs on for 300 million instructions (some seconds)
; and ends.
expect "\n!" send after=20M "LOGOUT\r"; continue
expect "KILLED JOB" send after=20M "\003"; continue
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE\r"; continue
expect "\n!" send "QUIT\r"; continue
expect "QUIT\r\n." send "H"; continue
expect "ALT TENEX" send "."; step 300000000; exit
