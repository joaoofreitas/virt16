// ram - Dual-port 65536-word, 16-bit RAM.
//
// Port A reads and writes; port B reads only. Both reads update on a rising
// clock edge. A read and write to the same address return the old word for
// that edge. ROM_FILE selects the initial memory contents.
module ram #(
    parameter ROM_FILE = "sim/roms/instructions.hex"
) (
    input  wire        clk,
    input  wire [15:0] a_addr,
    input  wire [15:0] a_wdata,
    input  wire        a_we,
    output reg  [15:0] a_rdata,
    input  wire [15:0] b_addr,
    output reg  [15:0] b_rdata
);

  reg [15:0] mem[0:65535];
  initial $readmemh(ROM_FILE, mem);

  always @(posedge clk) begin
    if (a_we) mem[a_addr] <= a_wdata;
    a_rdata <= mem[a_addr];
    b_rdata <= mem[b_addr];
  end
endmodule
