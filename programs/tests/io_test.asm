; io_test.asm — memory-mapped I/O and A register test
;
; Prints one row per test on the console:
;   Row 0  A REG    — A works as a general register (LOAD, ADD, PUSH/POP)
;   Row 1  DISP RW  — IO_DISP is readable and writable
;   Row 2  TIME     — IO_TIME counts one per instruction and can be reset
;   Row 3  IN IDLE  — IO_IN_STATUS reads 0 with no pending input
;   Row 4  STK TOP  — a stack at 0xFF00 grows down without touching I/O
;   Row 5  VIDEO    — IO_CON and IO_FONT reset values and writes
;
; R0 and mem[0x0300] on exit: 0xBEEF = all pass, 0xDEAD = a failure.

@import "../lib/io.asm"
@import "../lib/font.asm"

.PLACE 0x2900 "A REG           "
.PLACE 0x2910 "DISP RW         "
.PLACE 0x2920 "TIME            "
.PLACE 0x2930 "IN IDLE         "
.PLACE 0x2940 "STK TOP         "
.PLACE 0x2950 "VIDEO           "
.PLACE 0x2A00 " : PASS"
.PLACE 0x2A08 " : FAIL"

; CHECK reg, val, lbl — jump to lbl unless reg == val
@macro CHECK [reg, val, lbl]
    LOAD R15, val
    CMP reg, R15
    JNE lbl
@endmacro

.main:
    LOAD SP, #0x4000
    LOAD R8, #0               ; failure count

.t0:
    LOAD R12, #0x2908
    LOAD A, #0x1234
    ADD A, A, A
    @CHECK A, #0x2468, .t0_fail
    PUSH A
    LOAD A, #0
    POP R0
    @CHECK R0, #0x2468, .t0_fail
    CALL .pass
    JMP .t1
.t0_fail:
    CALL .fail

.t1:
    LOAD R12, #0x2918
    LOAD R0, #%IO_DISP
    LOAD R1, R0
    @CHECK R1, #0x3000, .t1_fail
    LOAD R1, #0x3400
    STORE R0, R1
    LOAD R2, R0
    @CHECK R2, #0x3400, .t1_fail
    LOAD R1, #0x3000
    STORE R0, R1
    CALL .pass
    JMP .t2
.t1_fail:
    CALL .fail

.t2:
    LOAD R12, #0x2928
    LOAD R0, #%IO_TIME
    LOAD R1, #0
    STORE R0, R1              ; TIME = 0, then +1 after this instruction
    LOAD R1, R0               ; reads 1
    LOAD R2, R0               ; reads 2
    @CHECK R1, #1, .t2_fail
    @CHECK R2, #2, .t2_fail
    CALL .pass
    JMP .t3
.t2_fail:
    CALL .fail

.t3:
    LOAD R12, #0x2938
    LOAD R0, #%IO_IN_STATUS
    LOAD R1, R0
    LOAD R2, #1
    AND R1, R1, R2
    @CHECK R1, #0, .t3_fail
    CALL .pass
    JMP .t4
.t3_fail:
    CALL .fail

.t4:
    LOAD R12, #0x2948
    MOV R10, SP
    LOAD SP, #0xFF00
    LOAD R1, #0xABCD
    PUSH R1                   ; writes 0xFEFF
    LOAD R0, #0xFEFF
    LOAD R2, R0
    POP R3
    MOV SP, R10
    @CHECK R2, #0xABCD, .t4_fail
    @CHECK R3, #0xABCD, .t4_fail
    LOAD R0, #%IO_DISP
    LOAD R2, R0
    @CHECK R2, #0x3000, .t4_fail
    CALL .pass
    JMP .t5
.t4_fail:
    CALL .fail

.t5:
    LOAD R12, #0x2958
    LOAD R0, #%IO_CON
    LOAD R1, R0
    @CHECK R1, #0x2900, .t5_fail
    LOAD R1, #0x2B00
    STORE R0, R1
    LOAD R2, R0
    LOAD R1, #0x2900
    STORE R0, R1
    @CHECK R2, #0x2B00, .t5_fail
    LOAD R0, #%IO_FONT
    LOAD R1, R0
    @CHECK R1, #0x3100, .t5_fail
    LOAD R1, #0x3500
    STORE R0, R1
    LOAD R2, R0
    LOAD R1, #0x3100
    STORE R0, R1
    @CHECK R2, #0x3500, .t5_fail
    CALL .pass
    JMP .done
.t5_fail:
    CALL .fail

.done:
    LOAD R0, #0xBEEF
    LOAD R1, #0
    CMP R8, R1
    JE .result
    LOAD R0, #0xDEAD
.result:
    LOAD R1, #0x0300
    STORE R1, R0
    HLT

; Copy " : PASS" or " : FAIL" (7 words) from R13 to the console at R12.
.pass:
    LOAD R13, #0x2A00
    JMP .write
.fail:
    INC R8
    LOAD R13, #0x2A08
.write:
    LOAD R14, #7
.write_loop:
    LOAD R9, R13
    STORE R12, R9
    INC R12
    INC R13
    DEC R14
    JZ .write_done
    JMP .write_loop
.write_done:
    RET
