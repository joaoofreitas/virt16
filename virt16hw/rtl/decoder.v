// decoder - Combinational Virt16 instruction decoder.
//
// Splits a 32-bit instruction into opcode, x/y/z registers, 16-bit immediate
// and 12-bit math-extension operation. The immediate overlaps z and the math
// operation; the instruction determines which fields are meaningful.
module decoder (
    input  wire [31:0] instruction,
    output reg  [ 4:0] opcode,
    output reg  [ 4:0] x,
    output reg  [ 4:0] y,
    output reg  [ 4:0] z,
    output reg  [15:0] imm,
    output reg [11:0] op_mathxt
);

  always_comb begin
    opcode = instruction[31:27];
    x      = instruction[26:22];
    y      = instruction[21:17];
    z      = instruction[16:12];
    imm    = instruction[15:0];
    op_mathxt = instruction[11:0];
  end
endmodule
