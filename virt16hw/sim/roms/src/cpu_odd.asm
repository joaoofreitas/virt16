; Continuation of cpu_basic.asm, loaded at odd word address 17.
.main:
    ADD R0, R1, R2
    LOAD R1, #0xffff
    ADD R4, R1, R2
    HLT
