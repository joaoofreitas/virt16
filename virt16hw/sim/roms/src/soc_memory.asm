; Exercise RAM, MMIO registers, the unmapped high page and UART status.
.main:
    LOAD R1, #0x0200
    LOAD R2, #0xbeef
    STORE R1, R2
    LOAD R3, R1
    LOAD R4, #0xff00
    LOAD R5, R4
    LOAD R6, #0xcafe
    STORE R4, R6
    LOAD R7, R4
    LOAD R8, #0xff0b
    STORE R8, R2
    LOAD R9, R8
    LOAD R10, #0xff08
    LOAD R11, #0
    STORE R10, R11
    LOAD R12, R10
    HLT
