; Virt16b-M arithmetic and edge cases. 0x0300 = 0xBEEF on success.

@macro EXPECT [value]
    LOAD R5, value
    CMP R4, R5
    JNE .fail
@endmacro

.main:
    LOAD R1, #0xFFFF
    LOAD R2, #2
    MUL R4, R1, R2
    @EXPECT #0xFFFE
    MULH R4, R1, R2
    @EXPECT #0xFFFF
    MULHU R4, R1, R2
    @EXPECT #1
    LOAD R1, #0xFFF9
    LOAD R2, #3
    DIV R4, R1, R2
    @EXPECT #0xFFFE
    REM R4, R1, R2
    @EXPECT #0xFFFF
    DIVU R4, R1, R2
    @EXPECT #21843
    REMU R4, R1, R2
    @EXPECT #0
    LOAD R2, #0
    DIV R4, R1, R2
    @EXPECT #0xFFFF
    DIVU R4, R1, R2
    @EXPECT #0xFFFF
    REM R4, R1, R2
    @EXPECT #0xFFF9
    REMU R4, R1, R2
    @EXPECT #0xFFF9
    LOAD R1, #0x8000
    LOAD R2, #0xFFFF
    DIV R1, R1, R2
    MOV R4, R1
    @EXPECT #0x8000
    REM R4, R1, R2
    @EXPECT #0
    LOAD R1, #0xFFFF
    LOAD R2, #1
    ADD R3, R1, R2
    MUL R4, R1, R2
    JZ .carry_check
    JMP .fail
.carry_check:
    JC .pass
    JMP .fail
.pass:
    LOAD R0, #0x0300
    LOAD R1, #0xBEEF
    STORE R0, R1
    HLT
.fail:
    LOAD R0, #0x0300
    LOAD R1, #0xDEAD
    STORE R0, R1
    HLT
