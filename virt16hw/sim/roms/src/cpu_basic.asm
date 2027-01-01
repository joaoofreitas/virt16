; Basic CPU fetch, arithmetic, jump and halt test.
; The testbench changes the R15 fields to R31, which the assembler cannot name.
.main:
    LOAD R1, #0xffff
    LOAD R2, #1
    ADD R3, R1, R2
    LOAD R15, #0xbeef
    ADD R1, R2, R2
    JMP 17
    LOAD R15, #0xdead
