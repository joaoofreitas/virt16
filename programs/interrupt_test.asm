; interrupt_test.asm — timer and keyboard interrupt test bench
;
; Prints 5 rows to the 16x16 console:
;   Row 0  TIMER ON  — timer ISR fires when EI is active
;   Row 1  TIMER DI  — timer ISR blocked when DI
;   Row 2  RETI OK   — RETI resumes execution and re-enables interrupts
;   Row 3  ISR SAFE  — ISR preserves caller registers via PUSH/POP
;   Row 4  TPER DIS  — TPER=0 disables timer even with EI
;
; Scratch convention (shared, not saved across tests):
;   R9, R10  — scratch for ISRs, write routines, and I/O setup
;   R11      — sentinel register for RETI test
;   R12      — console address for write subroutines
;   R13      — loop counter
;   R15      — zero constant (set once in .main, never modified by ISRs)
;
; ISR counter addresses:
;   0x0200  — timer fires counter (test 0)
;   0x0201  — timer blocked counter (test 1 — should remain 0)
;   0x0202  — RETI marker (test 2 — ISR sets to 1)
;   0x0203  — ISR safe counter (test 3)
;   0x0204  — TPER=0 counter (test 4 — should remain 0)

@import "lib/io.asm"

@import "lib/font.asm"

; ── Console rows ──────────────────────────────────────────────────────────────
.PLACE 0x2900 "TIMER ON        "
.PLACE 0x2910 "TIMER DI        "
.PLACE 0x2920 "RETI OK         "
.PLACE 0x2930 "ISR SAFE        "
.PLACE 0x2940 "TPER DIS        "

; ── Macros ────────────────────────────────────────────────────────────────────

@macro PASS_ROW [addr]
    LOAD R12, addr
    CALL .write_pass
@endmacro

@macro FAIL_ROW [addr]
    LOAD R12, addr
    CALL .write_fail
@endmacro

; ── Main ──────────────────────────────────────────────────────────────────────
.main:
    LOAD SP, #0x4000
    LOAD R9, #%IO_DISP
    LOAD R10, #0x3000
    STORE R9, R10
    LOAD R15, #0x0000           ; R15 = 0 constant (ISRs must not touch it)

    ; Zero ISR counters
    LOAD R9, #0x0200
    STORE R9, R15
    INC R9
    STORE R9, R15               ; mem[0x0201] = 0
    INC R9
    STORE R9, R15               ; mem[0x0202] = 0
    INC R9
    STORE R9, R15               ; mem[0x0203] = 0
    INC R9
    STORE R9, R15               ; mem[0x0204] = 0

    ; ── Test 0: TIMER ON ──────────────────────────────────────────────────────
    ; TPER=20, loop 300 iters (~900 steps) → ~45 timer fires expected
    LOAD R9, #%IO_TVEC
    LOAD R10, #.isr_count
    STORE R9, R10
    LOAD R9, #%IO_TIME          ; restart the count so TIME == TPER is reachable
    STORE R9, R15
    LOAD R9, #%IO_TPER
    LOAD R10, #20
    STORE R9, R10
    EI
    LOAD R13, #300
    JMP .t0_loop

.t0_loop:
    DEC R13
    CMP R13, R15
    JNE .t0_loop
    DI
    LOAD R9, #0x0200
    LOAD R0, R9                 ; R0 = fire count
    CMP R0, R15                 ; count > 0?
    JE .t0_fail
    @PASS_ROW #0x2908
    JMP .t1

.t0_fail:
    @FAIL_ROW #0x2908
    JMP .t1

; ── Test 1: TIMER DI ──────────────────────────────────────────────────────────
; Same period but interrupts disabled — counter must stay 0
.t1:
    LOAD R9, #%IO_TVEC
    LOAD R10, #.isr_count2
    STORE R9, R10
    LOAD R9, #%IO_TIME          ; restart the count so TIME == TPER is reachable
    STORE R9, R15
    LOAD R9, #%IO_TPER
    LOAD R10, #20
    STORE R9, R10
    DI
    LOAD R13, #300
    JMP .t1_loop

.t1_loop:
    DEC R13
    CMP R13, R15
    JNE .t1_loop
    LOAD R9, #0x0201
    LOAD R0, R9                 ; R0 = counter (must be 0)
    CMP R0, R15
    JNE .t1_fail
    @PASS_ROW #0x2918
    JMP .t2

.t1_fail:
    @FAIL_ROW #0x2918
    JMP .t2

; ── Test 2: RETI OK ───────────────────────────────────────────────────────────
; ISR sets mem[0x0202]=1 then RETI. Verify execution resumes (R11 unchanged)
; and the marker was written.
.t2:
    LOAD R9, #%IO_TVEC
    LOAD R10, #.isr_reti
    STORE R9, R10
    LOAD R9, #%IO_TIME          ; restart the count so TIME == TPER is reachable
    STORE R9, R15
    LOAD R9, #%IO_TPER
    LOAD R10, #20
    STORE R9, R10
    LOAD R11, #0xBEEF           ; sentinel — ISR must not corrupt R11
    EI
    LOAD R13, #200
    JMP .t2_loop

.t2_loop:
    DEC R13
    CMP R13, R15
    JNE .t2_loop
    DI
    ; Check marker written by ISR
    LOAD R9, #0x0202
    LOAD R0, R9
    CMP R0, R15
    JE .t2_fail                 ; marker == 0 → ISR never fired
    ; Check sentinel unchanged
    LOAD R9, #0xBEEF
    CMP R11, R9
    JNE .t2_fail
    @PASS_ROW #0x2928
    JMP .t3

.t2_fail:
    @FAIL_ROW #0x2928
    JMP .t3

; ── Test 3: ISR SAFE ──────────────────────────────────────────────────────────
; ISR pushes/pops R1 and R2, so caller values must survive.
.t3:
    LOAD R1, #0xAAAA
    LOAD R2, #0xBBBB
    LOAD R9, #%IO_TVEC
    LOAD R10, #.isr_safe
    STORE R9, R10
    LOAD R9, #%IO_TIME          ; restart the count so TIME == TPER is reachable
    STORE R9, R15
    LOAD R9, #%IO_TPER
    LOAD R10, #20
    STORE R9, R10
    EI
    LOAD R13, #200
    JMP .t3_loop

.t3_loop:
    DEC R13
    CMP R13, R15
    JNE .t3_loop
    DI
    ; Verify R1 and R2 survived the ISR
    LOAD R9, #0xAAAA
    CMP R1, R9
    JNE .t3_fail
    LOAD R9, #0xBBBB
    CMP R2, R9
    JNE .t3_fail
    @PASS_ROW #0x2938
    JMP .t4

.t3_fail:
    @FAIL_ROW #0x2938
    JMP .t4

; ── Test 4: TPER DIS ──────────────────────────────────────────────────────────
; TPER=0 disables timer. EI active but counter at 0x0204 must stay 0.
.t4:
    LOAD R9, #%IO_TVEC
    LOAD R10, #.isr_tper0
    STORE R9, R10
    LOAD R9, #%IO_TIME          ; restart the count so TIME == TPER is reachable
    STORE R9, R15
    LOAD R9, #%IO_TPER
    LOAD R10, #0
    STORE R9, R10  ; disabled
    EI
    LOAD R13, #300
    JMP .t4_loop

.t4_loop:
    DEC R13
    CMP R13, R15
    JNE .t4_loop
    DI
    LOAD R9, #0x0204
    LOAD R0, R9                 ; must be 0
    CMP R0, R15
    JNE .t4_fail
    @PASS_ROW #0x2948
    HLT

.t4_fail:
    @FAIL_ROW #0x2948
    HLT

; ── Write subroutines ─────────────────────────────────────────────────────────
; Input: R12 = console address (row base + 8).

.write_pass:
    LOAD R9, #0x0020
    STORE R12, R9
    INC R12
    LOAD R9, #0x003A
    STORE R12, R9
    INC R12
    LOAD R9, #0x0020
    STORE R12, R9
    INC R12
    LOAD R9, #0x0050
    STORE R12, R9
    INC R12
    LOAD R9, #0x0041
    STORE R12, R9
    INC R12
    LOAD R9, #0x0053
    STORE R12, R9
    INC R12
    STORE R12, R9
    RET

.write_fail:
    LOAD R9, #0x0020
    STORE R12, R9
    INC R12
    LOAD R9, #0x003A
    STORE R12, R9
    INC R12
    LOAD R9, #0x0020
    STORE R12, R9
    INC R12
    LOAD R9, #0x0046
    STORE R12, R9
    INC R12
    LOAD R9, #0x0041
    STORE R12, R9
    INC R12
    LOAD R9, #0x0049
    STORE R12, R9
    INC R12
    LOAD R9, #0x004C
    STORE R12, R9
    RET

; ── ISR: isr_count — increment counter at 0x0200 (test 0) ────────────────────
.isr_count:
    LOAD R9, #0x0200
    LOAD R10, R9
    INC R10
    STORE R9, R10
    RETI

; ── ISR: isr_count2 — increment counter at 0x0201 (test 1) ───────────────────
.isr_count2:
    LOAD R9, #0x0201
    LOAD R10, R9
    INC R10
    STORE R9, R10
    RETI

; ── ISR: isr_reti — set mem[0x0202] = 1, then RETI (test 2) ─────────────────
.isr_reti:
    LOAD R9, #0x0202
    LOAD R10, #0x0001
    STORE R9, R10
    RETI

; ── ISR: isr_safe — preserve R1/R2, increment counter at 0x0203 (test 3) ─────
.isr_safe:
    PUSH R1
    PUSH R2
    LOAD R9, #0x0203
    LOAD R10, R9
    INC R10
    STORE R9, R10
    LOAD R1, #0x0000            ; clobber R1/R2 intentionally
    LOAD R2, #0x0000
    POP R2
    POP R1
    RETI

; ── ISR: isr_tper0 — increment counter at 0x0204 (test 4, should never fire) ─
.isr_tper0:
    LOAD R9, #0x0204
    LOAD R10, R9
    INC R10
    STORE R9, R10
    RETI
