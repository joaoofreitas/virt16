`timescale 1ns / 1ps

module decoder_tb;
  reg [31:0] instruction;
  reg [ 4:0] opcode;
  reg [ 4:0] x;
  reg [ 4:0] y;
  reg [ 4:0] z;
  reg [15:0] imm;
  reg [11:0] op_mathxt;

  decoder dut (
      .instruction(instruction),
      .opcode(opcode),
      .x(x),
      .y(y),
      .z(z),
      .imm(imm),
      .op_mathxt(op_mathxt)
  );

  integer errors = 0;

  task automatic check(input [15:0] got, input [15:0] want, input [255:0] name);
    if (got !== want) begin
      $display("FAIL %0s got=%h want=%h", name, got, want);
      errors = errors + 1;
    end else begin
      $display("PASS %0s got=%h want=%h", name, got, want);
    end
  endtask

  initial begin
    $dumpfile("build/decoder_tb.vcd");
    $dumpvars(0, decoder_tb);

    // Test cases for the decoder
    // LOAD R1, #0x1234 -> opcode=0x0, x=0x1, imm=0x1234
    instruction = {5'd0, 5'd1, 6'd0, 16'h1234};
    #1;
    check(opcode, 5'd0, "LOAD imm opcode");
    check(x, 5'd1, "LOAD imm x");
    check(imm, 16'h1234, "LOAD imm imm");

    // LOAD R1, R2 -> opcode=0x1, x=0x1, y=0x2
    instruction = {5'd1, 5'd1, 5'd2, 17'd0};
    #1;
    check(opcode, 5'd1, "LOAD reg opcode");
    check(x, 5'd1, "LOAD reg x");
    check(y, 5'd2, "LOAD reg y");

    // ADD R1, R2, R3 -> opcode=0x7, x=0x1, y=0x2, z=0x3
    instruction = {5'd7, 5'd1, 5'd2, 5'd3, 12'd0};
    #1;
    check(opcode, 5'd7, "ADD opcode");
    check(x, 5'd1, "ADD x");
    check(y, 5'd2, "ADD y");
    check(z, 5'd3, "ADD z");


    // DIV R1, R2, R3 -> opcode=0x1f, x=0x1, y=0x2, z=0x3 mathxt=0x3
    instruction = {5'd31, 5'd1, 5'd2, 5'd3, 12'd3};
    #1;
    check(opcode, 5'd31, "math-xt opcode");
    check(x, 5'd1, "DIV x");
    check(y, 5'd2, "DIV y");
    check(z, 5'd3, "DIV z");
    check(op_mathxt, 12'd3, "DIV mathxt");

    if (errors == 0) $display("PASS decoder");
    else $display("FAIL decoder %0d errors", errors);
    $finish;
  end
endmodule
