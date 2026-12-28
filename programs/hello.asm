; hello.asm — displays "Hello World!" on the 16x16 console
;
; The console buffer (IO_CON) defaults to 0x2900 (16x16 = 256 words).
; The font (IO_FONT) defaults to 0x3100 (4 words per glyph, ASCII 32-127).
; Each console cell stores one ASCII code as a 16-bit word.
;
; Load this .bin in the VM, then select Console mode in the Monitor tab.

@import "lib/io.asm"

@import "lib/font.asm"

; Console character buffer: "Hello World!" starting at row 0, col 0.
; Each word is one ASCII character code.
.PLACE 0x2900 "Hello World!"

.main:
    LOAD SP, #0x4000    ; init stack
    LOAD R0, #%IO_DISP  ; set display base address
    LOAD R1, #0x3000
    STORE R0, R1
    HLT
