// alu - Combinational 16-bit arithmetic and logic unit.
//
// Selects an operation on a and b with op; zero reflects the result, carry
// reports arithmetic carry or borrow, and overflow reports signed overflow.
// Compare uses subtraction; shifts of 16 or more return zero.
//
// Flag updates are controlled by the CPU, not this module.
module alu (
    input wire [15:0] a,
    input wire [15:0] b,
    input wire [3:0] op,
    output reg [15:0] result,
    output wire zero,
    output reg carry,
    output reg overflow
);

  // OP: 0 add, 1 sub, 2 and, 3 or, 4 xor, 5 not, 6 shl, 7 shr, 8 cmp,
  //     9 inc, 10 dec
  //
  // For virt16b-m the math extension should be used and implemented in
  // alu-xt.v
  always_comb begin
    carry = 1'b0;
    overflow = 1'b0;

    case (op)
      0: begin
        {carry, result} = {1'b0, a} + {1'b0, b};
        overflow = (a[15] == b[15]) && (result[15] != a[15]);
      end
      // Comparing and subtracting are the same operation, flags represent
      // things differently
      // a == b:            zero
      // unsigned a < b:    carry
      // unsigned a > b:    !carry && !zero
      // signed   a < b:    result[15] ^ overflow
      // signed   a > b:    !zero && !(result[15] ^ overflow)
      1, 8: begin
        result = a - b;
        carry = (a < b);
        overflow = ((a[15] != b[15]) && (result[15] != a[15]));
      end
      2: result = a & b;
      3: result = a | b;
      4: result = a ^ b;
      5: result = ~a;
      6: result = (b >= 16) ? 16'd0 : (a << b[3:0]);
      7: result = (b >= 16) ? 16'd0 : (a >> b[3:0]);
      9: begin
        {carry, result} = {1'b0, a} + 16'd1;
        overflow = (a == 16'h7FFF);
      end
      10: begin
        {carry, result} = {1'b0, a} - 16'd1;
        overflow = (a == 16'h8000);
      end
      default: result = a;
    endcase
  end
  assign zero = (result == 16'd0);
endmodule
