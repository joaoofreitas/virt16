// alu_tb - Check ALU operations and flags using combinational test vectors.
//
// Inputs settle for one time unit before each check. Failures and timeouts
// terminate simulation; a successful run prints PASS alu.
`timescale 1ns / 1ps

module alu_tb;
  reg [15:0] a, b;
  reg  [ 3:0] op;
  wire [15:0] result;
  wire zero, carry, overflow;

  alu dut (
      .a(a),
      .b(b),
      .op(op),
      .result(result),
      .zero(zero),
      .carry(carry),
      .overflow(overflow)
  );

  task automatic check_word(input [15:0] got, input [15:0] want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%h want=%h", name, got, want);
    else $display("PASS %0s got=%h want=%h", name, got, want);
  endtask

  task automatic check_bit(input got, input want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%b want=%b", name, got, want);
    else $display("PASS %0s got=%b want=%b", name, got, want);
  endtask

  initial begin
    $dumpfile("build/alu_tb.vcd");
    $dumpvars(0, alu_tb);

    // Add two positive values.
    a = 16'h0001;
    b = 16'h0001;
    op = 4'd0;
    #1;
    check_word(result, 16'h0002, "alu add");
    check_bit(carry, 1'b0, "alu carry");
    check_bit(overflow, 1'b0, "alu overflow");

    // Add with carry.
    a = 16'hFFFF;
    b = 16'h0001;
    op = 4'd0;
    #1;
    check_word(result, 16'h0000, "alu add carry");
    check_bit(carry, 1'b1, "alu carry");
    check_bit(overflow, 1'b0, "alu overflow");

    // Add with overflow.
    a = 16'h7FFF;
    b = 16'h0001;
    op = 4'd0;
    #1;
    check_word(result, 16'h8000, "alu add overflow");
    check_bit(carry, 1'b0, "alu carry");
    check_bit(overflow, 1'b1, "alu overflow");

    // Subtract without borrow.
    a = 16'h0002;
    b = 16'h0001;
    op = 4'd1;
    #1;
    check_word(result, 16'h0001, "alu sub");
    check_bit(carry, 1'b0, "alu carry");
    check_bit(overflow, 1'b0, "alu overflow");

    // Subtract with borrow.
    a = 16'h0001;
    b = 16'h0002;
    op = 4'd1;
    #1;
    check_word(result, 16'hFFFF, "alu sub borrow");
    check_bit(carry, 1'b1, "alu carry");
    check_bit(overflow, 1'b0, "alu overflow");

    // Subtract with overflow.
    a = 16'h8000;
    b = 16'h0001;
    op = 4'd1;
    #1;
    check_word(result, 16'h7FFF, "alu sub overflow");
    check_bit(carry, 1'b0, "alu carry");
    check_bit(overflow, 1'b1, "alu overflow");

    // Compare equal values.
    a = 16'h0001;
    b = 16'h0001;
    op = 4'd8;
    #1;
    check_word(result, 16'h0000, "alu cmp equal");
    check_bit(zero, 1'b1, "alu cmp equal zero");

    // Compare a > b.
    a = 16'h0002;
    b = 16'h0001;
    op = 4'd8;
    #1;
    check_bit(carry, 1'b0, "alu cmp a>b carry");
    check_bit(overflow, 1'b0, "alu cmp a>b overflow");

    // Compare a < b.
    a = 16'h0001;
    b = 16'h0002;
    op = 4'd8;
    #1;
    check_bit(carry, 1'b1, "alu cmp a<b carry");
    check_bit(overflow, 1'b0, "alu cmp a<b overflow");

    // Bitwise AND.
    a = 16'hF0F0;
    b = 16'h0F0F;
    op = 4'd2;
    #1;
    check_word(result, 16'h0000, "alu and");

    // Bitwise OR.
    a = 16'hF0F0;
    b = 16'h0F0F;
    op = 4'd3;
    #1;
    check_word(result, 16'hFFFF, "alu or");

    // Bitwise XOR.
    a = 16'hffff;
    b = 16'h0F0F;
    op = 4'd4;
    #1;
    check_word(result, 16'hF0F0, "alu xor");

    // Bitwise NOT.
    a = 16'h0f0f;
    op = 4'd5;
    #1;
    check_word(result, 16'hf0f0, "alu not");

    // Shift left.
    a = 16'h0001;
    b = 16'd4;
    op = 4'd6;
    #1;
    check_word(result, 16'h0010, "alu shl");

    // Shift right.
    a = 16'h0010;
    b = 16'd4;
    op = 4'd7;
    #1;
    check_word(result, 16'h0001, "alu shr");

    // Increment.
    a = 16'h0001;
    op = 4'd9;
    #1;
    check_word(result, 16'h0002, "alu inc");

    // Increment with overflow.
    a = 16'h7FFF;
    op = 4'd9;
    #1;
    check_word(result, 16'h8000, "alu inc overflow");
    check_bit(overflow, 1'b1, "alu inc overflow flag");

    // Decrement.
    a = 16'h0002;
    op = 4'd10;
    #1;
    check_word(result, 16'h0001, "alu dec");

    // Decrement with overflow.
    a = 16'h8000;
    op = 4'd10;
    #1;
    check_word(result, 16'h7FFF, "alu dec overflow");
    check_bit(overflow, 1'b1, "alu dec overflow flag");

    // Decrement to zero.
    a = 16'h0001;
    op = 4'd10;
    #1;
    check_word(result, 16'h0000, "alu dec to zero");
    check_bit(zero, 1'b1, "alu dec to zero flag");

    $display("PASS alu");
    $finish;
  end

  initial begin
    #100000;
    $fatal(1, "FAIL alu timeout");
  end
endmodule
