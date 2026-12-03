LDI A, 0x0A    ; Load 10 into A
LDI B, 0x00    ; Load 0 into B
DIV            ; Hardware should trap, abort, and TX "DIV0"
EXEC
HLT