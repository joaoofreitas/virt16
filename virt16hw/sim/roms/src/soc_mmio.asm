; Test UART write events and input LOAD side effects through RAM-backed MMIO.
.main:
    LOAD R1, #0xff07
    LOAD R2, #0x0141
    STORE R1, R2
    STORE R1, R2
    LOAD R3, R1
    LOAD R1, #0xff08
    LOAD R2, #0
    STORE R1, R2
    LOAD R4, R1
    LOAD R1, #0xff06
    LOAD R2, #0xfffe
    STORE R1, R2
    LOAD R1, #0xff05
    LOAD R5, R1
    LOAD R1, #0xff06
    LOAD R6, R1
    HLT
