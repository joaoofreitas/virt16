; Test stack writes and reads at MMIO addresses without LOAD side effects.
.main:
    LOAD SP, #0xff01
    LOAD R1, #0x1234
    PUSH R1
    POP R2
    LOAD R3, #0xff05
    LOAD R4, #0xbeef
    STORE R3, R4
    LOAD R3, #0xff06
    LOAD R4, #1
    STORE R3, R4
    LOAD SP, #0xff05
    POP R5
    HLT
