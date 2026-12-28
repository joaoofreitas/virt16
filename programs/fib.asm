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
    LOAD R13, #1
    SUB SP, SP, R13
    LOAD R0, #65283
    PUSH R0
    LOAD R0, #.cc_timer_isr
    POP R2
    STORE R2, R0
    LOAD R0, #65280
    PUSH R0
    POP R0
    CALL .cc_virt16_set_tper
    EI
    CALL .cc_virt16_clear
    LOAD R0, #16429
    PUSH R0
    POP R0
    CALL .cc_virt16_print
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_1:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #16
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_3
    JE .Lcmp_end_3
    LOAD R0, #0
.Lcmp_end_3:
    LOAD R13, #0
    CMP R0, R13
    JE .L..32
    LOAD R0, #16424
    PUSH R0
    POP R0
    CALL .cc_virt16_print
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    CALL .cc_virt16_print_int
    LOAD R0, #16419
    PUSH R0
    POP R0
    CALL .cc_virt16_print
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    CALL .cc_fib
    PUSH R0
    POP R0
    CALL .cc_virt16_print_int
    LOAD R0, #10
    PUSH R0
    POP R0
    CALL .cc_virt16_putchar
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #16
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_5
    LOAD R0, #1
.Lcmp_end_5:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_4
    LOAD R0, #65535
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
    CALL .cc_virt16_clear
    LOAD R0, #16403
    PUSH R0
    POP R0
    CALL .cc_virt16_print
    LOAD R0, #0
    LOAD R2, #16463
    STORE R2, R0
.Lfor_begin_6:
    LOAD R0, #16463
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #0
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_7
    LOAD R0, #1
.Lcmp_end_7:
    LOAD R13, #0
    CMP R0, R13
    JE .L..37
.L..38:
    JMP .Lfor_begin_6
.L..37:
    CALL .cc_virt16_clear
    LOAD R0, #16384
    PUSH R0
    POP R0
    CALL .cc_virt16_print
.Lelse_4:
.L..33:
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
    JMP .Lfor_begin_1
.L..32:
    LOAD R0, #0
    JMP .Lreturn_main
    LOAD R0, #0
.Lreturn_main:
    MOV SP, R12
    POP R12
    RET

.cc_timer_isr:
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R3
    PUSH R4
    PUSH R5
    PUSH R6
    PUSH R7
    PUSH R8
    PUSH R9
    PUSH R10
    PUSH R11
    PUSH R12
    PUSH R13
    PUSH R14
    PUSH R15
    PUSH A
    LOAD R0, #0
    JL .Lflags_8
    LOAD R0, #1
    JE .Lflags_8
    LOAD R0, #2
.Lflags_8:
    LOAD R1, #65535
    LOAD R2, #1
    JC .Lcarry_8
    LOAD R1, #0
    LOAD R2, #0
.Lcarry_8:
    JZ .Lzero_flag_8
    INC R2
.Lzero_flag_8:
    PUSH R0
    PUSH R1
    PUSH R2
    PUSH R12
    MOV R12, SP
    LOAD R0, #1
    LOAD R2, #16463
    STORE R2, R0
.Lreturn_timer_isr:
    MOV SP, R12
    POP R12
    POP R2
    POP R1
    POP R0
    LOAD R3, #1
    CMP R0, R3
    ADD R3, R1, R2
    POP A
    POP R15
    POP R14
    POP R13
    POP R12
    POP R11
    POP R10
    POP R9
    POP R8
    POP R7
    POP R6
    POP R5
    POP R4
    POP R3
    POP R2
    POP R1
    POP R0
    RETI

.cc_fib:
    PUSH R12
    MOV R12, SP
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_10
    JE .Lcmp_end_10
    LOAD R0, #0
.Lcmp_end_10:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_9
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    JMP .Lreturn_fib
.Lelse_9:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    SUB R0, R1, R0
    PUSH R0
    POP R0
    CALL .cc_fib
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #2
    SUB R0, R1, R0
    PUSH R0
    POP R0
    CALL .cc_fib
    POP R1
    ADD R0, R1, R0
    JMP .Lreturn_fib
.Lreturn_fib:
    MOV SP, R12
    POP R12
    RET

.cc_virt16_print_int:
    PUSH R12
    MOV R12, SP
    PUSH R0
    LOAD R13, #7
    SUB SP, SP, R13
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #0
    LOAD R2, #65533
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #0
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_14
    LOAD R0, #0
.Lcmp_end_14:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_13
    LOAD R0, #45
    PUSH R0
    POP R0
    CALL .cc_virt16_putchar
    LOAD R0, #0
    PUSH R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    SUB R0, R1, R0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
.Lelse_13:
.Ldo_begin_15:
    LOAD R0, #65528
    ADD R0, R12, R0
    PUSH R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65533
    ADD R2, R12, R2
    STORE R2, R0
    MOV R1, R0
    LOAD R0, #65535
    ADD R0, R1, R0
    POP R1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #48
    PUSH R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #10
    CALL .rt_udiv16
    MOV R0, R4
    POP R1
    ADD R0, R1, R0
    POP R2
    STORE R2, R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #10
    CALL .rt_udiv16
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
.L..25:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #0
    CMP R0, R13
    JNE .Ldo_begin_15
.L..24:
.Lfor_begin_16:
    LOAD R0, #0
    PUSH R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_17
    LOAD R0, #0
.Lcmp_end_17:
    LOAD R13, #0
    CMP R0, R13
    JE .L..26
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    SUB R0, R1, R0
    LOAD R2, #65533
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65528
    ADD R0, R12, R0
    PUSH R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    CALL .cc_virt16_putchar
.L..27:
    JMP .Lfor_begin_16
.L..26:
.Lreturn_virt16_print_int:
    MOV SP, R12
    POP R12
    RET

.cc_virt16_print:
    PUSH R12
    MOV R12, SP
    PUSH R0
.Lfor_begin_18:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R0, R0
    LOAD R13, #0
    CMP R0, R13
    JE .L..16
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    CALL .cc_virt16_putchar
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
.L..17:
    JMP .Lfor_begin_18
.L..16:
.Lreturn_virt16_print:
    MOV SP, R12
    POP R12
    RET

.cc_virt16_putchar:
    PUSH R12
    MOV R12, SP
    PUSH R0
    LOAD R13, #1
    SUB SP, SP, R13
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65289
    LOAD R0, R0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    POP R0
    CALL .cc_virt16_uart_putchar
    LOAD R0, #16
    PUSH R0
    LOAD R0, #16578
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_21
    JE .Lcmp_end_21
    LOAD R0, #0
.Lcmp_end_21:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_20
    CALL .cc_virt16_scroll
    LOAD R0, #15
    LOAD R2, #16578
    STORE R2, R0
.Lelse_20:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #10
    CMP R1, R0
    LOAD R0, #0
    JNE .Lcmp_end_23
    LOAD R0, #1
.Lcmp_end_23:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_22
    LOAD R0, #0
    LOAD R2, #16579
    STORE R2, R0
    LOAD R0, #16578
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #16578
    STORE R2, R0
    JMP .Lreturn_virt16_putchar
.Lelse_22:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #16578
    LOAD R0, R0
    LOAD R13, #4
    SHL R0, R0, R13
    PUSH R0
    LOAD R0, #16579
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    POP R1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R2
    STORE R2, R0
    LOAD R0, #16579
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #16579
    STORE R2, R0
    LOAD R0, #16
    PUSH R0
    LOAD R0, #16579
    LOAD R0, R0
    POP R1
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_25
    JE .Lcmp_end_25
    LOAD R0, #0
.Lcmp_end_25:
    LOAD R13, #0
    CMP R0, R13
    JE .Lelse_24
    LOAD R0, #0
    LOAD R2, #16579
    STORE R2, R0
    LOAD R0, #16578
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #16578
    STORE R2, R0
.Lelse_24:
.Lreturn_virt16_putchar:
    MOV SP, R12
    POP R12
    RET

.cc_virt16_scroll:
    PUSH R12
    MOV R12, SP
    LOAD R13, #3
    SUB SP, SP, R13
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65289
    LOAD R0, R0
    LOAD R2, #65533
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_27:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #15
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
    JE .L..8
    LOAD R0, #0
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_29:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #16
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_30
    LOAD R0, #0
.Lcmp_end_30:
    LOAD R13, #0
    CMP R0, R13
    JE .L..10
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    LOAD R13, #4
    SHL R0, R0, R13
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    POP R1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R13, #4
    SHL R0, R0, R13
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    POP R1
    ADD R0, R1, R0
    LOAD R0, R0
    POP R2
    STORE R2, R0
.L..11:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lfor_begin_29
.L..10:
.L..9:
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lfor_begin_27
.L..8:
    LOAD R0, #0
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_31:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #16
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_32
    LOAD R0, #0
.Lcmp_end_32:
    LOAD R13, #0
    CMP R0, R13
    JE .L..12
    LOAD R0, #65533
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #240
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    POP R1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #0
    POP R2
    STORE R2, R0
.L..13:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lfor_begin_31
.L..12:
.Lreturn_virt16_scroll:
    MOV SP, R12
    POP R12
    RET

.cc_virt16_clear:
    PUSH R12
    MOV R12, SP
    LOAD R13, #2
    SUB SP, SP, R13
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R13, #0
    STORE R0, R13
    LOAD R0, #65289
    LOAD R0, R0
    LOAD R2, #65534
    ADD R2, R12, R2
    STORE R2, R0
    LOAD R0, #0
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
.Lfor_begin_34:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #256
    LOAD R13, #32768
    XOR R1, R1, R13
    XOR R0, R0, R13
    CMP R1, R0
    LOAD R0, #1
    JL .Lcmp_end_35
    LOAD R0, #0
.Lcmp_end_35:
    LOAD R13, #0
    CMP R0, R13
    JE .L..5
    LOAD R0, #65534
    ADD R0, R12, R0
    LOAD R0, R0
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R1
    ADD R0, R1, R0
    PUSH R0
    LOAD R0, #0
    POP R2
    STORE R2, R0
.L..6:
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    ADD R0, R1, R0
    LOAD R2, #65535
    ADD R2, R12, R2
    STORE R2, R0
    JMP .Lfor_begin_34
.L..5:
    LOAD R0, #0
    LOAD R2, #16579
    STORE R2, R0
    LOAD R0, #0
    LOAD R2, #16578
    STORE R2, R0
.Lreturn_virt16_clear:
    MOV SP, R12
    POP R12
    RET

.cc_virt16_uart_putchar:
    PUSH R12
    MOV R12, SP
    PUSH R0
.Lfor_begin_36:
    LOAD R0, #65288
    LOAD R0, R0
    MOV R1, R0
    LOAD R0, #1
    AND R0, R1, R0
    LOAD R13, #0
    CMP R0, R13
    LOAD R0, #1
    JE .Lnot_end_37
    LOAD R0, #0
.Lnot_end_37:
    LOAD R13, #0
    CMP R0, R13
    JE .L..2
.L..3:
    JMP .Lfor_begin_36
.L..2:
    LOAD R0, #65287
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R2
    STORE R2, R0
.Lreturn_virt16_uart_putchar:
    MOV SP, R12
    POP R12
    RET

.cc_virt16_set_tper:
    PUSH R12
    MOV R12, SP
    PUSH R0
    LOAD R0, #65281
    PUSH R0
    LOAD R0, #0
    POP R2
    STORE R2, R0
    LOAD R0, #65282
    PUSH R0
    LOAD R0, #65535
    ADD R0, R12, R0
    LOAD R0, R0
    POP R2
    STORE R2, R0
.Lreturn_virt16_set_tper:
    MOV SP, R12
    POP R12
    RET

.rt_udiv16:
    LOAD R4, #0
    LOAD R3, #16
    LOAD R13, #15
    LOAD R14, #1
.rt_udiv16_loop:
    SHR R2, R1, R13
    SHL R1, R1, R14
    SHL R4, R4, R14
    OR R4, R4, R2
    CMP R4, R0
    JL .rt_udiv16_next
    SUB R4, R4, R0
    INC R1
.rt_udiv16_next:
    DEC R3
    JZ .rt_udiv16_done
    JMP .rt_udiv16_loop
.rt_udiv16_done:
    MOV R0, R1
    RET

.PLACE 0x4000 [
0x002A,
0x002A,
0x0020,
0x0054,
0x0049,
0x004D,
0x0045,
0x0052,
0x0020,
0x0046,
0x0049,
0x0052,
0x0045,
0x0044,
0x0020,
0x002A,
0x002A,
0x000A,
0x0000
]
.PLACE 0x4013 [
0x0057,
0x0041,
0x0049,
0x0054,
0x0020,
0x0046,
0x004F,
0x0052,
0x0020,
0x0054,
0x0049,
0x004D,
0x0045,
0x0052,
0x000A,
0x0000
]
.PLACE 0x4023 [
0x0029,
0x0020,
0x003D,
0x0020,
0x0000
]
.PLACE 0x4028 [
0x0066,
0x0069,
0x0062,
0x0028,
0x0000
]
.PLACE 0x402D [
0x0057,
0x0065,
0x006C,
0x0063,
0x006F,
0x006D,
0x0065,
0x0020,
0x0074,
0x006F,
0x0020,
0x0056,
0x0069,
0x0072,
0x0074,
0x0031,
0x0036,
0x000A,
0x0000
]
.PLACE 0x4040 [
0x006D,
0x0061,
0x0069,
0x006E,
0x0000
]
.PLACE 0x4045 [
0x0074,
0x0069,
0x006D,
0x0065,
0x0072,
0x005F,
0x0069,
0x0073,
0x0072,
0x0000
]
.PLACE 0x4050 [
0x0066,
0x0069,
0x0062,
0x0000
]
.PLACE 0x4054 [
0x0076,
0x0069,
0x0072,
0x0074,
0x0031,
0x0036,
0x005F,
0x0070,
0x0072,
0x0069,
0x006E,
0x0074,
0x005F,
0x0069,
0x006E,
0x0074,
0x0000
]
.PLACE 0x4065 [
0x0076,
0x0069,
0x0072,
0x0074,
0x0031,
0x0036,
0x005F,
0x0070,
0x0072,
0x0069,
0x006E,
0x0074,
0x005F,
0x006C,
0x006F,
0x006E,
0x0067,
0x0000
]
.PLACE 0x4077 [
0x0076,
0x0069,
0x0072,
0x0074,
0x0031,
0x0036,
0x005F,
0x0070,
0x0072,
0x0069,
0x006E,
0x0074,
0x0000
]
.PLACE 0x4084 [
0x0076,
0x0069,
0x0072,
0x0074,
0x0031,
0x0036,
0x005F,
0x0070,
0x0075,
0x0074,
0x0063,
0x0068,
0x0061,
0x0072,
0x0000
]
.PLACE 0x4093 [
0x0076,
0x0069,
0x0072,
0x0074,
0x0031,
0x0036,
0x005F,
0x0073,
0x0063,
0x0072,
0x006F,
0x006C,
0x006C,
0x0000
]
.PLACE 0x40A1 [
0x0076,
0x0069,
0x0072,
0x0074,
0x0031,
0x0036,
0x005F,
0x0063,
0x006C,
0x0065,
0x0061,
0x0072,
0x0000
]
.PLACE 0x40AE [
0x0076,
0x0069,
0x0072,
0x0074,
0x0031,
0x0036,
0x005F,
0x0075,
0x0061,
0x0072,
0x0074,
0x005F,
0x0070,
0x0075,
0x0074,
0x0063,
0x0068,
0x0061,
0x0072,
0x0000
]
.PLACE 0x40C2 [
0x0000
]
.PLACE 0x40C3 [
0x0000
]
.PLACE 0x40C4 [
0x0076,
0x0069,
0x0072,
0x0074,
0x0031,
0x0036,
0x005F,
0x0073,
0x0065,
0x0074,
0x005F,
0x0074,
0x0070,
0x0065,
0x0072,
0x0000
]
.PLACE 0x3100 [
0x0000,
0x0000,
0x0000,
0x0000,
0x3078,
0x7830,
0x3000,
0x3000,
0x6C6C,
0x6C00,
0x0000,
0x0000,
0x6C6C,
0xFE6C,
0xFE6C,
0x6C00,
0x307C,
0xC078,
0x0CF8,
0x3000,
0x00C6,
0xCC18,
0x3066,
0xC600,
0x386C,
0x3876,
0xDCCC,
0x7600,
0x6060,
0xC000,
0x0000,
0x0000,
0x1830,
0x6060,
0x6030,
0x1800,
0x6030,
0x1818,
0x1830,
0x6000,
0x0066,
0x3CFF,
0x3C66,
0x0000,
0x0030,
0x30FC,
0x3030,
0x0000,
0x0000,
0x0000,
0x0030,
0x3060,
0x0000,
0x00FC,
0x0000,
0x0000,
0x0000,
0x0000,
0x0030,
0x3000,
0x060C,
0x1830,
0x60C0,
0x8000,
0x7CC6,
0xCEDE,
0xF6E6,
0x7C00,
0x3070,
0x3030,
0x3030,
0xFC00,
0x78CC,
0x0C38,
0x60CC,
0xFC00,
0x78CC,
0x0C38,
0x0CCC,
0x7800,
0x1C3C,
0x6CCC,
0xFE0C,
0x1E00,
0xFCC0,
0xF80C,
0x0CCC,
0x7800,
0x3860,
0xC0F8,
0xCCCC,
0x7800,
0xFCCC,
0x0C18,
0x3030,
0x3000,
0x78CC,
0xCC78,
0xCCCC,
0x7800,
0x78CC,
0xCC7C,
0x0C18,
0x7000,
0x0030,
0x3000,
0x0030,
0x3000,
0x0030,
0x3000,
0x3030,
0x6000,
0x1830,
0x60C0,
0x6030,
0x1800,
0x0000,
0xFC00,
0x00FC,
0x0000,
0x6030,
0x180C,
0x1830,
0x6000,
0x78CC,
0x0C18,
0x3000,
0x3000,
0x7CC6,
0xDEDE,
0xDEC0,
0x7800,
0x3078,
0xCCCC,
0xFCCC,
0xCC00,
0xFC66,
0x667C,
0x6666,
0xFC00,
0x3C66,
0xC0C0,
0xC066,
0x3C00,
0xF86C,
0x6666,
0x666C,
0xF800,
0xFE62,
0x6878,
0x6862,
0xFE00,
0xFE62,
0x6878,
0x6860,
0xF000,
0x3C66,
0xC0C0,
0xCE66,
0x3E00,
0xCCCC,
0xCCFC,
0xCCCC,
0xCC00,
0x7830,
0x3030,
0x3030,
0x7800,
0x1E0C,
0x0C0C,
0xCCCC,
0x7800,
0xE666,
0x6C78,
0x6C66,
0xE600,
0xF060,
0x6060,
0x6266,
0xFE00,
0xC6EE,
0xFEFE,
0xD6C6,
0xC600,
0xC6E6,
0xF6DE,
0xCEC6,
0xC600,
0x386C,
0xC6C6,
0xC66C,
0x3800,
0xFC66,
0x667C,
0x6060,
0xF000,
0x78CC,
0xCCCC,
0xDC78,
0x1C00,
0xFC66,
0x667C,
0x6C66,
0xE600,
0x78CC,
0xE070,
0x1CCC,
0x7800,
0xFCB4,
0x3030,
0x3030,
0x7800,
0xCCCC,
0xCCCC,
0xCCCC,
0xFC00,
0xCCCC,
0xCCCC,
0xCC78,
0x3000,
0xC6C6,
0xC6D6,
0xFEEE,
0xC600,
0xC6C6,
0x6C38,
0x386C,
0xC600,
0xCCCC,
0xCC78,
0x3030,
0x7800,
0xFEC6,
0x8C18,
0x3266,
0xFE00,
0x7860,
0x6060,
0x6060,
0x7800,
0xC060,
0x3018,
0x0C06,
0x0200,
0x7818,
0x1818,
0x1818,
0x7800,
0x1038,
0x6CC6,
0x0000,
0x0000,
0x0000,
0x0000,
0x0000,
0x00FF,
0x3030,
0x1800,
0x0000,
0x0000,
0x0000,
0x780C,
0x7CCC,
0x7600,
0xE060,
0x607C,
0x6666,
0xDC00,
0x0000,
0x78CC,
0xC0CC,
0x7800,
0x1C0C,
0x0C7C,
0xCCCC,
0x7600,
0x0000,
0x78CC,
0xFCC0,
0x7800,
0x386C,
0x60F0,
0x6060,
0xF000,
0x0000,
0x76CC,
0xCC7C,
0x0CF8,
0xE060,
0x6C76,
0x6666,
0xE600,
0x3000,
0x7030,
0x3030,
0x7800,
0x0C00,
0x0C0C,
0x0CCC,
0xCC78,
0xE060,
0x666C,
0x786C,
0xE600,
0x7030,
0x3030,
0x3030,
0x7800,
0x0000,
0xCCFE,
0xFED6,
0xC600,
0x0000,
0xF8CC,
0xCCCC,
0xCC00,
0x0000,
0x78CC,
0xCCCC,
0x7800,
0x0000,
0xDC66,
0x667C,
0x60F0,
0x0000,
0x76CC,
0xCC7C,
0x0C1E,
0x0000,
0xDC76,
0x6660,
0xF000,
0x0000,
0x7CC0,
0x780C,
0xF800,
0x1030,
0x7C30,
0x3034,
0x1800,
0x0000,
0xCCCC,
0xCCCC,
0x7600,
0x0000,
0xCCCC,
0xCC78,
0x3000,
0x0000,
0xC6D6,
0xFEFE,
0x6C00,
0x0000,
0xC66C,
0x386C,
0xC600,
0x0000,
0xCCCC,
0xCC7C,
0x0CF8,
0x0000,
0xFC98,
0x3064,
0xFC00,
0x1C30,
0x30E0,
0x3030,
0x1C00,
0x1818,
0x1800,
0x1818,
0x1800,
0xE030,
0x301C,
0x3030,
0xE000,
0x76DC,
0x0000,
0x0000,
0x0000,
0x0000,
0x0000,
0x0000,
0x0000
]
