.org 0xF000

echo_loop:
    CALL getc
    CALL putc
    JMP echo_loop

putc:
    PUSH A
putc_wait:
    LD 0xFF01
    CMPI 0x02
    JC putc_wait
    POP A
    ST 0xFF00
    RET

getc:
    LD 0xFF01
    SHR A
    JNC getc
    LD 0xFF00
    RET