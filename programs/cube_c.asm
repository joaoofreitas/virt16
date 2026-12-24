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
    LOAD R13, #31
    SUB SP, SP, R13
    LOAD R0, #65505
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65505
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65506
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65506
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65523
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #13312
    LOAD R2, #65523
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_4:
    LOAD R0, #1
    LOAD R13, #0
    CMP R0, R13
    JE .L..10
    LOAD R0, #65523
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    CALL .cc_clear
    LOAD R0, #65524
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65505
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    CALL .cc_sine
    LOAD R2, #65524
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65525
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65505
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #64
    ADD R0, R1, R0
    PUSH R0
    POP R0
    CALL .cc_sine
    LOAD R2, #65525
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65526
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65506
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    CALL .cc_sine
    LOAD R2, #65526
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65506
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #64
    ADD R0, R1, R0
    PUSH R0
    POP R0
    CALL .cc_sine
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
.Lfor_begin_9:
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #8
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
    JE .L..12
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #16439
    PUSH R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #3
    CALL .rt_mul16
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #0
    ADD R0, R1, R0
    LOAD R0, R0
    LOAD R2, #65529
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #16439
    PUSH R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #3
    CALL .rt_mul16
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R0, R0
    LOAD R2, #65530
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #16439
    PUSH R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #3
    CALL .rt_mul16
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #2
    ADD R0, R1, R0
    LOAD R0, R0
    LOAD R2, #65531
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65525
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    POP R1
    CALL .cc_fpm7
    PUSH R0
    LOAD R0, #65524
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    POP R1
    CALL .cc_fpm7
    POP R1
    ADD R0, R1, R0
    LOAD R2, #65532
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65525
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    POP R1
    CALL .cc_fpm7
    PUSH R0
    LOAD R0, #65524
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    POP R1
    CALL .cc_fpm7
    POP R1
    SUB R0, R1, R0
    LOAD R2, #65533
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    POP R1
    CALL .cc_fpm7
    PUSH R0
    LOAD R0, #65526
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    POP R1
    CALL .cc_fpm7
    POP R1
    SUB R0, R1, R0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65507
    ADD R0, R12, R0
    PUSH R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #1
    SHL R0, R0, R13
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #0
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #16
    PUSH R0
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    POP R2
    STORE R2, R0
    LOAD R0, #65507
    ADD R0, R12, R0
    PUSH R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #1
    SHL R0, R0, R13
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #16
    PUSH R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    POP R2
    STORE R2, R0
.L..13:
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65528
    ADD R2, R12, R2
    STORE R2, R0
    MOV R1, R0
    LOAD R0, #65535
    ADD R0, R1, R0
    JMP .Lfor_begin_9
.L..12:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_18:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #12
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_20
    LOAD R0, #0
.Lcmp_end_20:
    LOAD R13, #0
    CMP R0, R13
    JE .L..14
    LOAD R0, #65507
    ADD R0, R12, R0
    PUSH R0
    LOAD R0, #16415
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #1
    SHL R0, R0, R13
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R0, R0
    LOAD R13, #1
    SHL R0, R0, R13
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65507
    ADD R0, R12, R0
    PUSH R0
    LOAD R0, #16415
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #1
    SHL R0, R0, R13
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R0, R0
    LOAD R13, #1
    SHL R0, R0, R13
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #0
    ADD R0, R1, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65507
    ADD R0, R12, R0
    PUSH R0
    LOAD R0, #16415
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #1
    SHL R0, R0, R13
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #0
    ADD R0, R1, R0
    LOAD R0, R0
    LOAD R13, #1
    SHL R0, R0, R13
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65507
    ADD R0, R12, R0
    PUSH R0
    LOAD R0, #16415
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #1
    SHL R0, R0, R13
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #0
    ADD R0, R1, R0
    LOAD R0, R0
    LOAD R13, #1
    SHL R0, R0, R13
    POP R1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #0
    ADD R0, R1, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65523
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    POP R1
    POP R2
    POP R3
    CALL .cc_draw_line
    LOAD R13, #1
    ADD SP, SP, R13
.L..15:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
    MOV R1, R0
    LOAD R0, #65535
    ADD R0, R1, R0
    JMP .Lfor_begin_18
.L..14:
    LOAD R0, #65280
    PUSH R0
    LOAD R0, #65523
    ADD R0, R12, R0
    LOAD R0, R0
    POP R2
    STORE R2, R0
    LOAD R0, #65523
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #13312
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_22
    LOAD R0, #1
.Lcmp_end_22:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_21
    LOAD R0, #12288
    LOAD R2, #65523
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lend_21
.Lelse_21:
    LOAD R0, #13312
    LOAD R2, #65523
    ADD R2, R12, R2
    STORE R2, R0
.Lend_21:
    LOAD R0, #65505
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #3
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #255
    AND R0, R1, R0
    LOAD R2, #65505
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65506
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    MOV R1, R0
    LOAD R0, #255
    AND R0, R1, R0
    LOAD R2, #65506
    ADD R2, R12, R2
    STORE R2, R0
.L..11:
    JMP .Lfor_begin_4
.L..10:
    LOAD R0, #0
.Lreturn_main:
    MOV SP, R12
    POP R12
    RET

.cc_draw_line:
    PUSH R12
    MOV R12, SP
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    LOAD R13, #7
    SUB SP, SP, R13
    LOAD R0, #65525
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_25
    LOAD R0, #0
.Lcmp_end_25:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_24
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    JMP .Lcond_end_24
.Lelse_24:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
.Lcond_end_24:
    LOAD R2, #65525
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65526
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #2
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_28
    LOAD R0, #0
.Lcmp_end_28:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_27
    LOAD R0, #2
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    JMP .Lcond_end_27
.Lelse_27:
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #2
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
.Lcond_end_27:
    LOAD R2, #65526
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_31
    LOAD R0, #0
.Lcmp_end_31:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_30
    LOAD R0, #1
    JMP .Lcond_end_30
.Lelse_30:
    LOAD R0, #65535
.Lcond_end_30:
    LOAD R2, #65527
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #2
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_34
    LOAD R0, #0
.Lcmp_end_34:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_33
    LOAD R0, #1
    JMP .Lcond_end_33
.Lelse_33:
    LOAD R0, #65535
.Lcond_end_33:
    LOAD R2, #65528
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65525
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65526
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    LOAD R2, #65529
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65530
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_36:
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #64
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_38
    LOAD R0, #0
.Lcmp_end_38:
    LOAD R13, #0
    CMP R0, R13
    JE .L..7
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    POP R1
    POP R2
    CALL .cc_plot
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_41
    LOAD R0, #1
.Lcmp_end_41:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_40
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #2
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_42
    LOAD R0, #1
.Lcmp_end_42:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_40
    LOAD R0, #1
    JMP .Llogand_end_40
.Lfalse_40:
    LOAD R0, #0
.Llogand_end_40:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_39
    JMP .L..7
.Lelse_39:
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    LOAD R2, #65531
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65526
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #0x0000
    SUB R0, R13, R0
    PUSH R0
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_45
    LOAD R0, #0
.Lcmp_end_45:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_44
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65526
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    LOAD R2, #65529
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65527
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
.Lelse_44:
    LOAD R0, #65531
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65525
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_47
    LOAD R0, #0
.Lcmp_end_47:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_46
    LOAD R0, #65529
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65525
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    LOAD R2, #65529
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65528
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    LOAD R2, #65533
    ADD R2, R12, R2
    STORE R2, R0
.Lelse_46:
.L..8:
    LOAD R0, #65530
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65530
    ADD R2, R12, R2
    STORE R2, R0
    MOV R1, R0
    LOAD R0, #65535
    ADD R0, R1, R0
    JMP .Lfor_begin_36
.L..7:
.Lreturn_draw_line:
    MOV SP, R12
    POP R12
    RET

.cc_plot:
    PUSH R12
    MOV R12, SP
    PUSH R0
    PUSH R1
    PUSH R2
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #32
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_50
    LOAD R0, #0
.Lcmp_end_50:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_49
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #32
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_51
    LOAD R0, #0
.Lcmp_end_51:
    LOAD R13, #0
    CMP R0, R13
    JE .Lfalse_49
    LOAD R0, #1
    JMP .Llogand_end_49
.Lfalse_49:
    LOAD R0, #0
.Llogand_end_49:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_48
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #5
    SHL R0, R1, R0
    PUSH R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    POP R1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #3840
    POP R2
    STORE R2, R0
.Lelse_48:
.Lreturn_plot:
    MOV SP, R12
    POP R12
    RET

.cc_clear:
    PUSH R12
    MOV R12, SP
    PUSH R0
    LOAD R13, #1
    SUB SP, SP, R13
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_52:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1024
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_54
    LOAD R0, #0
.Lcmp_end_54:
    LOAD R13, #0
    CMP R0, R13
    JE .L..3
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #0
    POP R2
    STORE R2, R0
.L..4:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
    MOV R1, R0
    LOAD R0, #65535
    ADD R0, R1, R0
    JMP .Lfor_begin_52
.L..3:
.Lreturn_clear:
    MOV SP, R12
    POP R12
    RET

.cc_fpm7:
    PUSH R12
    MOV R12, SP
    PUSH R0
    PUSH R1
    LOAD R13, #2
    SUB SP, SP, R13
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
    LOAD R0, #65535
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
    LOAD R0, #65534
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
    LOAD R0, #65532
    ADD R0, R12, R0
    LOAD R13, #1
    ADD R13, R0, R13
    LOAD R1, R13
    LOAD R0, R0
    PUSH R1
    PUSH R0
    LOAD R0, #7
    POP R2
    POP R3
    CALL .rt_sar32
    JMP .Lreturn_fpm7
.Lreturn_fpm7:
    MOV SP, R12
    POP R12
    RET

.cc_sine:
    PUSH R12
    MOV R12, SP
    PUSH R0
    LOAD R13, #2
    SUB SP, SP, R13
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #63
    AND R0, R1, R0
    LOAD R2, #65533
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #16468
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #64
    AND R0, R1, R0
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_60
    LOAD R0, #64
    PUSH R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    JMP .Lcond_end_60
.Lelse_60:
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
.Lcond_end_60:
    POP R1
    ADD R0, R1, R0
    LOAD R0, R0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #128
    AND R0, R1, R0
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_61
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #0x0000
    SUB R0, R13, R0
    JMP .Lcond_end_61
.Lelse_61:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
.Lcond_end_61:
    JMP .Lreturn_sine
.Lreturn_sine:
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
0x0064,
0x0072,
0x0061,
0x0077,
0x005F,
0x006C,
0x0069,
0x006E,
0x0065,
0x0000
]
.PLACE 0x400F [
0x0070,
0x006C,
0x006F,
0x0074,
0x0000
]
.PLACE 0x4014 [
0x0063,
0x006C,
0x0065,
0x0061,
0x0072,
0x0000
]
.PLACE 0x401A [
0x0066,
0x0070,
0x006D,
0x0037,
0x0000
]
.PLACE 0x401F [
0x0000,
0x0001,
0x0001,
0x0002,
0x0002,
0x0003,
0x0003,
0x0000,
0x0004,
0x0005,
0x0005,
0x0006,
0x0006,
0x0007,
0x0007,
0x0004,
0x0000,
0x0004,
0x0001,
0x0005,
0x0002,
0x0006,
0x0003,
0x0007
]
.PLACE 0x4037 [
0xFFF8,
0xFFF8,
0xFFF8,
0x0008,
0xFFF8,
0xFFF8,
0x0008,
0x0008,
0xFFF8,
0xFFF8,
0x0008,
0xFFF8,
0xFFF8,
0xFFF8,
0x0008,
0x0008,
0xFFF8,
0x0008,
0x0008,
0x0008,
0x0008,
0xFFF8,
0x0008,
0x0008
]
.PLACE 0x404F [
0x0073,
0x0069,
0x006E,
0x0065,
0x0000
]
.PLACE 0x4054 [
0x0000,
0x0003,
0x0006,
0x0009,
0x000D,
0x0010,
0x0013,
0x0016,
0x0019,
0x001C,
0x001F,
0x0022,
0x0025,
0x0028,
0x002B,
0x002E,
0x0031,
0x0034,
0x0037,
0x003A,
0x003C,
0x003F,
0x0042,
0x0044,
0x0047,
0x004A,
0x004C,
0x004F,
0x0051,
0x0054,
0x0056,
0x0058,
0x005B,
0x005D,
0x005F,
0x0061,
0x0063,
0x0065,
0x0067,
0x0069,
0x006A,
0x006C,
0x006E,
0x006F,
0x0071,
0x0072,
0x0074,
0x0075,
0x0076,
0x0077,
0x0079,
0x007A,
0x007A,
0x007B,
0x007C,
0x007D,
0x007E,
0x007E,
0x007F,
0x007F,
0x007F,
0x0080,
0x0080,
0x0080,
0x0080
]
