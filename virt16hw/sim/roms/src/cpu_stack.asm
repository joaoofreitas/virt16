; Test stack wrapping, SP aliasing, nested calls, returns and interrupt flags.
.main:
    PUSH SP
    POP R1
    LOAD SP, #0x4000
    LOAD R2, #0x1234
    PUSH R2
    PUSH SP
    POP R3
    POP R4
    LOAD R5, #0x2221
    PUSH R5
    POP SP
    LOAD SP, #0x4000
    LOAD R6, #0xffff
    LOAD R7, #1
    ADD R8, R6, R7
    CMP R6, R7
    NOP
    EI
    DI
    CALL .outer
    LOAD SP, #0x5000
    RET
    HLT

.outer:
    CALL .inner
    RET

.inner:
    EI
    DI
    RETI
