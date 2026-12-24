.main:
    LOAD SP, #0xFF00
    LOAD R0, #0
    LOAD R1, #0
    CMP R0, R1
    CALL .cc_main
    HLT

.cc_main:
    PUSH R12
    MOV R12, SP
    LOAD R13, #9
    SUB SP, SP, R13
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65024
    LOAD R2, #65527
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65528
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #128
    LOAD R2, #65529
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #13312
    LOAD R2, #65530
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_5:
    LOAD R0, #0
    LOAD R2, #65531
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_6:
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #32
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_7
    LOAD R0, #0
.Lcmp_end_7:
    LOAD R13, #0
    CMP R0, R13
    JE .L..6
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #16
    SUB R0, R1, R0
    PUSH R0
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    CALL .rt_mul16
    POP R1
    ADD R0, R1, R0
    LOAD R2, #65532
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65533
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_9:
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #32
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_11
    LOAD R0, #0
.Lcmp_end_11:
    LOAD R13, #0
    CMP R0, R13
    JE .L..8
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #5
    SHL R0, R0, R13
    PUSH R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    POP R1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #16
    SUB R0, R1, R0
    PUSH R0
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    CALL .rt_mul16
    POP R1
    ADD R0, R1, R0
    PUSH R0
    POP R0
    POP R1
    CALL .cc_pixel
    POP R2
    STORE R2, R0
.L..9:
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65533
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lfor_begin_9
.L..8:
    LOAD R0, #65286
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    AND R0, R1, R0
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_12
    JMP .L..6
.Lelse_12:
.L..7:
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65531
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lfor_begin_6
.L..6:
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #32
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_14
    LOAD R0, #1
.Lcmp_end_14:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_13
    LOAD R0, #65280
    PUSH R0
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R0, R0
    POP R2
    STORE R2, R0
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #13312
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_16
    LOAD R0, #1
.Lcmp_end_16:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_15
    LOAD R0, #12288
    JMP .Lcond_end_15
.Lelse_15:
    LOAD R0, #13312
.Lcond_end_15:
    LOAD R2, #65530
    ADD R2, R12, R2
    STORE R2, R0
.Lelse_13:
.Lfor_begin_17:
    LOAD R0, #65286
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    AND R0, R1, R0
    LOAD R13, #0
    CMP R0, R13
    LOAD R0, #1
    JE .Lnot_end_18
    LOAD R0, #0
.Lnot_end_18:
    LOAD R13, #0
    CMP R0, R13
    JE .L..10
.L..11:
    JMP .Lfor_begin_17
.L..10:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65285
    LOAD R0, R0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #2
    SHL R0, R0, R13
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #2
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_23
    LOAD R0, #1
.Lcmp_end_23:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_22
    LOAD R0, #61440
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_24
    JE .Lcmp_end_24
    LOAD R0, #0
.Lcmp_end_24:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_22
    LOAD R0, #1
    JMP .Llogand_end_22
.Lfalse_22:
    LOAD R0, #0
.Llogand_end_22:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_21
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    LOAD R2, #65528
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lend_21
.Lelse_21:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #8
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_27
    LOAD R0, #1
.Lcmp_end_27:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_26
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #4096
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_28
    JE .Lcmp_end_28
    LOAD R0, #0
.Lcmp_end_28:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_26
    LOAD R0, #1
    JMP .Llogand_end_26
.Lfalse_26:
    LOAD R0, #0
.Llogand_end_26:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_25
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    LOAD R2, #65528
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lend_25
.Lelse_25:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #4
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_31
    LOAD R0, #1
.Lcmp_end_31:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_30
    LOAD R0, #61440
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_32
    JE .Lcmp_end_32
    LOAD R0, #0
.Lcmp_end_32:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_30
    LOAD R0, #1
    JMP .Llogand_end_30
.Lfalse_30:
    LOAD R0, #0
.Llogand_end_30:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_29
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    LOAD R2, #65527
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lend_29
.Lelse_29:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #6
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_35
    LOAD R0, #1
.Lcmp_end_35:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_34
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #4096
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_36
    JE .Lcmp_end_36
    LOAD R0, #0
.Lcmp_end_36:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_34
    LOAD R0, #1
    JMP .Llogand_end_34
.Lfalse_34:
    LOAD R0, #0
.Llogand_end_34:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_33
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    LOAD R2, #65527
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lend_33
.Lelse_33:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #5
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_39
    LOAD R0, #1
.Lcmp_end_39:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_38
    LOAD R0, #4
    PUSH R0
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_40
    LOAD R0, #0
.Lcmp_end_40:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_38
    LOAD R0, #1
    JMP .Llogand_end_38
.Lfalse_38:
    LOAD R0, #0
.Llogand_end_38:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_37
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    CALL .rt_sar16
    LOAD R2, #65529
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lend_37
.Lelse_37:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #0
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_43
    LOAD R0, #1
.Lcmp_end_43:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_42
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #128
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_44
    LOAD R0, #0
.Lcmp_end_44:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_42
    LOAD R0, #1
    JMP .Llogand_end_42
.Lfalse_42:
    LOAD R0, #0
.Llogand_end_42:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_41
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    SHL R0, R1, R0
    LOAD R2, #65529
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lend_41
.Lelse_41:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #15
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_46
    LOAD R0, #1
.Lcmp_end_46:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_45
    LOAD R0, #65024
    LOAD R2, #65527
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #0
    LOAD R2, #65528
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #128
    LOAD R2, #65529
    ADD R2, R12, R2
    STORE R2, R0
.Lelse_45:
.Lend_41:
.Lend_37:
.Lend_33:
.Lend_29:
.Lend_25:
.Lend_21:
.L..5:
    JMP .Lfor_begin_5
.L..4:
    LOAD R0, #0
.Lreturn_main:
    MOV SP, R12
    POP R12
    RET

.cc_pixel:
    PUSH R12
    MOV R12, SP
    PUSH R0
    PUSH R1
    LOAD R13, #7
    SUB SP, SP, R13
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65527
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65528
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65529
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_49:
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #32
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_51
    LOAD R0, #0
.Lcmp_end_51:
    LOAD R13, #0
    CMP R0, R13
    JE .L..1
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R13, #0
    LOAD R14, #2
.Lzero_52:
    STORE R0, R13
    INC R0
    DEC R14
    JZ .Lzero_end_52
    JMP .Lzero_52
.Lzero_end_52:
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R1, #0
    LOAD R13, #32768
    CMP R0, R13
    JL .Lsext32_53
    LOAD R1, #0xFFFF
.Lsext32_53:
    PUSH R1
    PUSH R0
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R1, #0
    LOAD R13, #32768
    CMP R0, R13
    JL .Lsext32_54
    LOAD R1, #0xFFFF
.Lsext32_54:
    POP R2
    POP R3
    CALL .rt_mul32
    LOAD R2, #65530
    ADD R2, R12, R2
    STORE R2, R0
    INC R2
    STORE R2, R1
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R13, #0
    LOAD R14, #2
.Lzero_55:
    STORE R0, R13
    INC R0
    DEC R14
    JZ .Lzero_end_55
    JMP .Lzero_55
.Lzero_end_55:
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R1, #0
    LOAD R13, #32768
    CMP R0, R13
    JL .Lsext32_56
    LOAD R1, #0xFFFF
.Lsext32_56:
    PUSH R1
    PUSH R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R1, #0
    LOAD R13, #32768
    CMP R0, R13
    JL .Lsext32_57
    LOAD R1, #0xFFFF
.Lsext32_57:
    POP R2
    POP R3
    CALL .rt_mul32
    LOAD R2, #65532
    ADD R2, R12, R2
    STORE R2, R0
    INC R2
    STORE R2, R1
    LOAD R0, #0
    LOAD R1, #64
    PUSH R1
    PUSH R0
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R13, #1
    ADD R13, R0, R13
    LOAD R1, R13
    LOAD R0, R0
    PUSH R1
    PUSH R0
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R13, #1
    ADD R13, R0, R13
    LOAD R1, R13
    LOAD R0, R0
    POP R2
    POP R3
    CALL .rt_add32
    POP R2
    POP R3
    LOAD R13, #32768
    XOR R3, R3, R13
    XOR R1, R1, R13
    CMP R3, R1
    JNE .Lcmp_low_59
    CMP R2, R0
.Lcmp_low_59:
    LOAD R0, #1
    JL .Lcmp_end_59
    LOAD R0, #0
.Lcmp_end_59:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_58
    LOAD R0, #16395
    PUSH R0
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #15
    AND R0, R1, R0
    POP R1
    ADD R0, R1, R0
    LOAD R0, R0
    JMP .Lreturn_pixel
.Lelse_58:
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R1, #0
    LOAD R13, #32768
    CMP R0, R13
    JL .Lsext32_60
    LOAD R1, #0xFFFF
.Lsext32_60:
    PUSH R1
    PUSH R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R1, #0
    LOAD R13, #32768
    CMP R0, R13
    JL .Lsext32_61
    LOAD R1, #0xFFFF
.Lsext32_61:
    POP R2
    POP R3
    CALL .rt_mul32
    PUSH R1
    PUSH R0
    LOAD R0, #9
    POP R2
    POP R3
    CALL .rt_sar32
    PUSH R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    LOAD R2, #65528
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R13, #1
    ADD R13, R0, R13
    LOAD R1, R13
    LOAD R0, R0
    PUSH R1
    PUSH R0
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R13, #1
    ADD R13, R0, R13
    LOAD R1, R13
    LOAD R0, R0
    POP R2
    POP R3
    CALL .rt_sub32
    PUSH R1
    PUSH R0
    LOAD R0, #10
    POP R2
    POP R3
    CALL .rt_sar32
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    LOAD R2, #65527
    ADD R2, R12, R2
    STORE R2, R0
.L..2:
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65529
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lfor_begin_49
.L..1:
    LOAD R0, #0
    JMP .Lreturn_pixel
.Lreturn_pixel:
    MOV SP, R12
    POP R12
    RET

.rt_mul16:
    LOAD R2, #0
    LOAD R3, #16
.rt_mul16_loop:
    LOAD R13, #1
    AND R13, R0, R13
    LOAD R14, #0
    CMP R13, R14
    JE .rt_mul16_skip
    ADD R2, R2, R1
.rt_mul16_skip:
    LOAD R13, #1
    SHR R0, R0, R13
    SHL R1, R1, R13
    DEC R3
    JZ .rt_mul16_done
    JMP .rt_mul16_loop
.rt_mul16_done:
    MOV R0, R2
    RET

.rt_sar16:
    LOAD R13, #32768
    AND R13, R1, R13
    MOV R3, R0
    SHR R0, R1, R0
    LOAD R14, #0
    CMP R13, R14
    JE .rt_sar16_done
    LOAD R2, #16
    SUB R2, R2, R3
    LOAD R14, #0xFFFF
    SHL R14, R14, R2
    OR R0, R0, R14
.rt_sar16_done:
    RET

.rt_add32:
    ADD R0, R2, R0
    ADD R1, R3, R1
    CMP R0, R2
    JG .rt_add32_done
    JE .rt_add32_done
    INC R1
.rt_add32_done:
    RET

.rt_sub32:
    MOV R13, R0
    SUB R0, R2, R0
    SUB R1, R3, R1
    CMP R2, R13
    JG .rt_sub32_done
    JE .rt_sub32_done
    DEC R1
.rt_sub32_done:
    RET

.rt_mul32:
    LOAD R4, #0
    LOAD R5, #0
    LOAD R6, #32
.rt_mul32_loop:
    LOAD R13, #1
    AND R7, R0, R13
    LOAD R14, #0
    CMP R7, R14
    JE .rt_mul32_skip
    ADD R4, R4, R2
    ADD R5, R5, R3
    CMP R4, R2
    JG .rt_mul32_skip
    JE .rt_mul32_skip
    INC R5
.rt_mul32_skip:
    LOAD R13, #15
    SHR R7, R2, R13
    LOAD R13, #1
    SHL R2, R2, R13
    SHL R3, R3, R13
    OR R3, R3, R7
    AND R7, R1, R13
    SHR R0, R0, R13
    SHR R1, R1, R13
    LOAD R13, #15
    SHL R7, R7, R13
    OR R0, R0, R7
    DEC R6
    JZ .rt_mul32_done
    JMP .rt_mul32_loop
.rt_mul32_done:
    MOV R0, R4
    MOV R1, R5
    RET

.rt_sar32:
    MOV R4, R2
    MOV R5, R3
    LOAD R13, #32768
    AND R6, R5, R13
.rt_sar32_loop:
    LOAD R13, #0
    CMP R0, R13
    JE .rt_sar32_done
    LOAD R13, #1
    AND R7, R5, R13
    SHR R4, R4, R13
    SHR R5, R5, R13
    OR R5, R5, R6
    LOAD R13, #15
    SHL R7, R7, R13
    OR R4, R4, R7
    DEC R0
    JMP .rt_sar32_loop
.rt_sar32_done:
    MOV R0, R4
    MOV R1, R5
    RET

.PLACE 0x4000 [
0x006D,
0x0061,
0x0069,
0x006E,
0x0000
]
.PLACE 0x4005 [
0x0070,
0x0069,
0x0078,
0x0065,
0x006C,
0x0000
]
.PLACE 0x400B [
0x0130,
0x0250,
0x0370,
0x0490,
0x05B0,
0x07D0,
0x0AF0,
0x0DF0,
0x3FF0,
0x8FF0,
0xFFF0,
0xFE90,
0xFC40,
0xF800,
0xC300,
0x7000
]
