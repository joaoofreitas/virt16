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

  integer errors = 0;
  task check(input [15:0] got, input [15:0] want, input [255:0] name);
    if (got !== want) begin
      $display("FAIL %0s got=%h want=%h", name, got, want);
      errors = errors + 1;
    end
    else begin
      $display("PASS %0s got=%h want=%h", name, got, want);
    end
  endtask

  task check_flag(input got, input want, input [127:0] name);
      if (got !== want) begin
        $display("FAIL %0s got=%b want=%b", name, got, want);
        errors = errors + 1;
      end
      else begin
        $display("PASS %0s got=%b want=%b", name, got, want);
      end
  endtask

  initial begin
    $dumpfile("build/alu_tb.vcd");
    $dumpvars(0, alu_tb);

    // Test cases for the ALU
    // OP: 0 add
    a = 16'h0001; b = 16'h0001; op = 4'd0; #1;
    check(result, 16'h0002, "alu add");
    check_flag(carry, 1'b0, "alu carry");
    check_flag(overflow, 1'b0, "alu overflow");

    // Add with carry
    a = 16'hFFFF; b = 16'h0001; op = 4'd0; #1;
    check(result, 16'h0000, "alu add carry");
    check_flag(carry, 1'b1, "alu carry");
    check_flag(overflow, 1'b0, "alu overflow");

    // Add with overflow
    a = 16'h7FFF; b = 16'h0001; op = 4'd0; #1;
    check(result, 16'h8000, "alu add overflow");
    check_flag(carry, 1'b0, "alu carry");
    check_flag(overflow, 1'b1, "alu overflow");

    // Subtract
    // OP: 1 sub
    
    a = 16'h0002; b = 16'h0001; op = 4'd1; #1;
    check(result, 16'h0001, "alu sub");
    check_flag(carry, 1'b0, "alu carry");
    check_flag(overflow, 1'b0, "alu overflow");

    // Subtract with borrow
    a = 16'h0001; b = 16'h0002; op = 4'd1; #1;
    check(result, 16'hFFFF, "alu sub borrow");
    check_flag(carry, 1'b1, "alu carry");
    check_flag(overflow, 1'b0, "alu overflow");

    // Subtract with overflow
    a = 16'h8000; b = 16'h0001; op = 4'd1; #1;
    check(result, 16'h7FFF, "alu sub overflow");
    check_flag(carry, 1'b0, "alu carry");
    check_flag(overflow, 1'b1, "alu overflow");

    // Compare 
    // OP: 8 cmp
    a = 16'h0001; b = 16'h0001; op = 4'd8; #1;
    check(result, 16'h0000, "alu cmp equal");
    check_flag(zero, 1'b1, "alu cmp equal zero");

    // Compare a > b
    a = 16'h0002; b = 16'h0001; op = 4'd8; #1;
    check_flag(carry, 1'b0, "alu cmp a>b carry");
    check_flag(overflow, 1'b0, "alu cmp a>b overflow");

    // Compare a < b
    a = 16'h0001; b = 16'h0002; op = 4'd8; #1;
    check_flag(carry, 1'b1, "alu cmp a<b carry");
    check_flag(overflow, 1'b0, "alu cmp a<b overflow");

    // And
    // OP: 2 and
    a = 16'hF0F0; b = 16'h0F0F; op = 4'd2; #1;
    check(result, 16'h0000, "alu and");

    // Or
    // OP: 3 or
    a = 16'hF0F0; b = 16'h0F0F; op = 4'd3; #1;
    check(result, 16'hFFFF, "alu or");

    // Xor
    // OP: 4 xor
    a = 16'hffff; b = 16'h0F0F; op = 4'd4; #1;
    check(result, 16'hF0F0, "alu xor");
    
    // Not
    // OP: 5 not
    a = 16'h0f0f; op = 4'd5; #1;
    check(result, 16'hf0f0, "alu not");

    // Shift left
    // OP: 6 shl
    a = 16'h0001; b = 16'd4; op = 4'd6; #1;
    check(result, 16'h0010, "alu shl");

    // Shift right
    // OP: 7 shr
    a = 16'h0010; b = 16'd4; op = 4'd7; #1;
    check(result, 16'h0001, "alu shr");

    // Increment
    // OP: 9 inc
    a = 16'h0001; op = 4'd9; #1;
    check(result, 16'h0002, "alu inc");

    // Increment with overflow
    a = 16'h7FFF; op = 4'd9; #1;
    check(result, 16'h8000, "alu inc overflow");
    check_flag(overflow, 1'b1, "alu inc overflow flag");

    // Decrement
    // OP: 10 dec
    a = 16'h0002; op = 4'd10; #1;
    check(result, 16'h0001, "alu dec");

    // Decrement with overflow
    a = 16'h8000; op = 4'd10; #1;
    check(result, 16'h7FFF, "alu dec overflow");
    check_flag(overflow, 1'b1, "alu dec overflow flag");

    // Decretement to zero flag
    a = 16'h0001; op = 4'd10; #1;
    check(result, 16'h0000, "alu dec to zero");
    check_flag(zero, 1'b1, "alu dec to zero flag");

    if (errors == 0) $display("PASS alu");
    else $display("FAIL alu %0d errors", errors);
    $finish;
  end
endmodule
