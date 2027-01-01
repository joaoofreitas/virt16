// ram - Dual-port 65536-word, 16-bit RAM.
//
// Both ports support synchronous reads and writes. A port holds its previous
// read output while writing. The caller must prevent simultaneous cross-port
// accesses to the same address when either port writes.
module ram #(
    parameter ROM_FILE = "sim/roms/instructions.hex"
) (
    input  wire        clk,
    input  wire        a_en,
    input  wire [15:0] a_addr,
    input  wire [15:0] a_wdata,
    input  wire        a_we,
    output reg  [15:0] a_rdata,
    input  wire        b_en,
    input  wire [15:0] b_addr,
    input  wire [15:0] b_wdata,
    input  wire        b_we,
    output reg  [15:0] b_rdata
);

  (* no_rw_check *) reg [15:0] mem[0:65535];
  initial $readmemh(ROM_FILE, mem);

  always @(posedge clk) begin
    if (a_en) begin
      if (a_we) mem[a_addr] <= a_wdata;
      else a_rdata <= mem[a_addr];
    end
    if (b_en) begin
      if (b_we) mem[b_addr] <= b_wdata;
      else b_rdata <= mem[b_addr];
    end
  end
endmodule
