; Load the stuffed userland's tape (tools/stuffed mktape, %STUFFTAPE%) with
; DUMPER, after the userland (../install.do; system-c/install.do does this
; file when run.sh install has STUFFED=1).  OPERATOR is enabled at "!".  The
; directories <SYSSUP>, <EMACS>, <DOC> were made by DLUSER (system-c/
; mkmedia.sh); the files carry their versions and protection 777777 on the
; tape, so nothing is renamed: a program that takes the place of an
; installed binary is version 2 of its name, the binary stays as version 1.
; Ours (2026).
;
; All expect rules of the install are armed at once; those of the same text
; as in ../install.do (DUMPER's questions, "\n!") come after them in the
; order of definition, so each fires at its turn.
expect "\n!" attach -r mta0 %STUFFTAPE%; send "DUMPER\r"; continue
expect "DUMP, LOAD, CHECK, OR SINGLE?" send "L"; continue
expect "SPECIFIC USERS?" send "N"; continue
expect "INTO SAME DIRECTORY(S)?" send "Y"; continue
expect "TYPE MAG TAPE UNIT NUMBER:" send "0"; continue
expect "TYPE N IF NO MORE:" send "N"; continue
expect "\n!" detach mta0; send "DIRECTORY <SYSSUP>\r"; continue
expect "\n!" send "DIRECTORY <EMACS>\r"; continue
expect "\n!" send "DIRECTORY <DOC>\r"; continue
