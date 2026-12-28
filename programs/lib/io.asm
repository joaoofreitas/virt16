; io.asm — memory-mapped I/O addresses (I/O page 0xFF00–0xFFFF)
;
; @import "lib/io.asm"
;
; Use with %NAME, e.g.:
;   LOAD R0, #%IO_DISP
;   LOAD R1, #0x3000
;   STORE R0, R1

@define IO_DISP 0xFF00        ; display base address (reset: 0x3000)
@define IO_TIME 0xFF01        ; timer counter, +1 per instruction
@define IO_TPER 0xFF02        ; timer period, 0 = disabled
@define IO_TVEC 0xFF03        ; timer ISR address
@define IO_IVEC 0xFF04        ; input ISR address
@define IO_IN_DATA 0xFF05     ; input data; reading clears IO_IN_STATUS
@define IO_IN_STATUS 0xFF06   ; bit 0 = unread input data
@define IO_UART_TX 0xFF07     ; write low byte to UART
@define IO_UART_STATUS 0xFF08 ; bit 0 = transmit ready
@define IO_CON 0xFF09         ; console buffer address (reset: 0x2900)
@define IO_FONT 0xFF0A        ; console font address (reset: 0x3100)
