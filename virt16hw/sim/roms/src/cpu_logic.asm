; Exercise arithmetic, logic, comparisons and both outcomes of branches.
; Each conditional branch skips a JMP to the same destination when taken.
.main:
    LOAD R1, #0xffff
    LOAD R2, #1
    ADD R3, R1, R2
    MOV R4, R1
    AND R4, R1, R2
    OR R4, R1, R2
    XOR R4, R1, R2
    NOT R4, R1
    SHL R4, R2, R2
    SHR R4, R1, R2
    LOAD R5, #0
    SHL R4, R1, R5
    LOAD R5, #15
    SHL R4, R2, R5
    SHR R4, R1, R5
    LOAD R5, #16
    SHL R4, R1, R5
    SHR R4, R1, R5
    LOAD R5, #0x8000
    SHR R4, R1, R5
    INC R1
    DEC R1
    JZ .after_jz_clear
    JMP .after_jz_clear
.after_jz_clear:
    JC .after_jc_set
    JMP .after_jc_set
.after_jc_set:
    SUB R3, R3, R2
    SUB R3, R2, R2
    JZ .after_jz_set
    JMP .after_jz_set
.after_jz_set:
    JC .after_jc_clear
    JMP .after_jc_clear
.after_jc_clear:
    CMP R2, R2
    JE .equal_je
    JMP .equal_je
.equal_je:
    JNE .equal_jne
    JMP .equal_jne
.equal_jne:
    JG .equal_jg
    JMP .equal_jg
.equal_jg:
    JL .equal_jl
    JMP .equal_jl
.equal_jl:
    ADD R4, R2, R2
    JZ .independent_jz
    JMP .independent_jz
.independent_jz:
    JE .independent_je
    JMP .independent_je
.independent_je:
    SUB R3, R2, R2
    CMP R1, R2
    JE .greater_je
    JMP .greater_je
.greater_je:
    JNE .greater_jne
    JMP .greater_jne
.greater_jne:
    JG .greater_jg
    JMP .greater_jg
.greater_jg:
    JL .greater_jl
    JMP .greater_jl
.greater_jl:
    CMP R2, R1
    JG .less_jg
    JMP .less_jg
.less_jg:
    JL .less_jl
    JMP .less_jl
.less_jl:
    HLT
