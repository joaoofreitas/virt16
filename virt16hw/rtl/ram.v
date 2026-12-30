module ram (
    input  wire        clk,
    input  wire [15:0] a_addr,
    input  wire [15:0] a_wdata,
    input  wire        a_we,
    output reg  [15:0] a_rdata,
    input  wire [15:0] b_addr,
    output reg  [15:0] b_rdata
);

  reg [15:0] mem[0:65535];
  initial $readmemh("sim/roms/instructions.hex", mem);

  always @(posedge clk) begin
    if (a_we) mem[a_addr] <= a_wdata;
    a_rdata <= mem[a_addr];
    b_rdata <= mem[b_addr];
  end
endmodule
