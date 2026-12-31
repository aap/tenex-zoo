; After the test's last LOGOUT (test.do; done from the action of a rule, so
; that these rules are armed only now): a new job on the CTY, OPERATOR,
; QUIT to the mini-exec, H and "."; then as simh/halt.do.
send after=30M "\003"
expect "\n@" send "LOGIN OPERATOR OPERATOR 1\r"; continue
expect "\n@" send "ENABLE\r"; continue
expect "\n!" send "QUIT\r"; continue
expect "QUIT\r\n." send "H"; continue
expect "ALT TENEX" send "."; step 300000000; exit
