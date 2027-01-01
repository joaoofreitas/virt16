// decoder_tb - Check immediate, register and math instruction fields.
//
// Each instruction is driven combinationally, then checked after one time
// unit. A successful run prints PASS decoder; failures and timeouts are fatal.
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

  task automatic check_word(input [15:0] got, input [15:0] want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%h want=%h", name, got, want);
    else $display("PASS %0s got=%h want=%h", name, got, want);
  endtask

  initial begin
    $dumpfile("build/decoder_tb.vcd");
    $dumpvars(0, decoder_tb);

    // Decode LOAD R1, #0x1234.
    instruction = {5'd0, 5'd1, 6'd0, 16'h1234};
    #1;
    check_word(opcode, 5'd0, "LOAD imm opcode");
    check_word(x, 5'd1, "LOAD imm x");
    check_word(imm, 16'h1234, "LOAD imm imm");

    // Decode LOAD R1, R2.
    instruction = {5'd1, 5'd1, 5'd2, 17'd0};
    #1;
    check_word(opcode, 5'd1, "LOAD reg opcode");
    check_word(x, 5'd1, "LOAD reg x");
    check_word(y, 5'd2, "LOAD reg y");

    // Decode ADD R1, R2, R3.
    instruction = {5'd6, 5'd1, 5'd2, 5'd3, 12'd0};
    #1;
    check_word(opcode, 5'd6, "ADD opcode");
    check_word(x, 5'd1, "ADD x");
    check_word(y, 5'd2, "ADD y");
    check_word(z, 5'd3, "ADD z");

    // Decode DIV R1, R2, R3.
    instruction = {5'd31, 5'd1, 5'd2, 5'd3, 12'd3};
    #1;
    check_word(opcode, 5'd31, "math-xt opcode");
    check_word(x, 5'd1, "DIV x");
    check_word(y, 5'd2, "DIV y");
    check_word(z, 5'd3, "DIV z");
    check_word(op_mathxt, 12'd3, "DIV mathxt");

    $display("PASS decoder");
    $finish;
  end

  initial begin
    #100000;
    $fatal(1, "FAIL decoder timeout");
  end
endmodule
