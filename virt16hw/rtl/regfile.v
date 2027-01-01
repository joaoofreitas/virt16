// regfile - 32 registers of 16 bits, including R0-R15, SP and A.
//
// Two read ports reflect their selected registers asynchronously. On a
// rising edge, reset clears every register; otherwise we writes wdata to
// waddr. Reset takes priority over writes, and R0 is writable.
module regfile (
    input wire clk,
    input wire rst,
    input wire we,
    input wire [4:0] raddr1,
    input wire [4:0] raddr2,
    input wire [4:0] waddr,
    input wire [15:0] wdata,
    output wire [15:0] rdata1,
    output wire [15:0] rdata2
);
  // 32 registers of 16 bits each
  //  32 slots, R0-R15/SP/A (Others can be extended)
  reg [15:0] regs[0:31];

  integer i;
  assign rdata1 = regs[raddr1];
  assign rdata2 = regs[raddr2];

  always @(posedge clk) begin
    if (rst) for (i = 0; i < 32; i = i + 1) regs[i] <= 16'd0;
    else if (we) regs[waddr] <= wdata;
  end
endmodule
