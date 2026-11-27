; Done from the action of a rule on "HALT TENEX." (../lib/dumphalt.do,
; ../userland/test.do), so that this rule is armed only now: the mini-exec's
; prompt "." once TENEX is down, and the simulator ends.  (On SRI-AI the
; BUGCHK "SCHED HALTED" and its ACs come in between, with no "." in them.)
expect "\n." exit
