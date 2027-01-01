; Exercise load/store operands, aliasing, flags and a store interrupted by reset.
.main:
    LOAD R1, #0xffff
    LOAD R2, #1
    ADD R3, R1, R2
    CMP R1, R2
    LOAD R10, #0x4000
    LOAD R11, #0xcafe
    STORE R10, R11
    LOAD R12, R10
    LOAD R10, R10
    LOAD R13, #0x4001
    STORE R13, R13
    LOAD R14, #0xffff
    STORE R14, R11
    LOAD R14, R14
    STORE R13, R11
    HLT
