// cpu_tb - Exercise the implemented CPU instructions and reset.
//
// A synchronous-read memory supplies a small instruction program. Checks
// cover register and flag results, jumps, halting, reset and an unsupported
// opcode. Each instruction is allowed three clock edges to complete.
`timescale 1ns / 1ps

module cpu_tb;
  reg clk = 0;
  always #5 clk = ~clk;

  reg rst = 1;
  wire [15:0] bus_addr;
  reg [15:0] bus_rdata;
  wire halted;
  wire [15:0] dbg_pc;
  reg [15:0] memory[0:65535];

  cpu dut (
      .clk(clk),
      .rst(rst),
      .bus_addr(bus_addr),
      .bus_rdata(bus_rdata),
      .halted(halted),
      .dbg_pc(dbg_pc)
  );

  always @(posedge clk) bus_rdata <= memory[bus_addr];

  task automatic write_imm(input [15:0] addr, input [4:0] op, input [4:0] x, input [15:0] imm);
    reg [31:0] instruction;
    begin
      instruction = {op, x, 6'd0, imm};
      memory[addr] = instruction[31:16];
      memory[addr+16'd1] = instruction[15:0];
    end
  endtask

  task automatic write_add(input [15:0] addr, input [4:0] x, input [4:0] y, input [4:0] z);
    reg [31:0] instruction;
    begin
      instruction = {5'h06, x, y, z, 12'd0};
      memory[addr] = instruction[31:16];
      memory[addr+16'd1] = instruction[15:0];
    end
  endtask

  task automatic check_word(input [15:0] got, input [15:0] want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%h want=%h", name, got, want);
    else $display("PASS %0s got=%h want=%h", name, got, want);
  endtask

  task automatic check_bit(input got, input want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%b want=%b", name, got, want);
    else $display("PASS %0s got=%b want=%b", name, got, want);
  endtask

  task automatic step(input [15:0] expected_pc);
    begin
      repeat (3) @(posedge clk);
      #1;
      check_word(dbg_pc, expected_pc, "instruction PC");
    end
  endtask

  initial begin
    $dumpfile("build/cpu_tb.vcd");
    $dumpvars(0, cpu_tb);

    // Load a program that exercises the implemented instructions.
    write_imm(16'd0, 5'h00, 5'd1, 16'hffff);
    write_imm(16'd2, 5'h00, 5'd2, 16'h0001);
    write_add(16'd4, 5'd3, 5'd1, 5'd2);
    write_imm(16'd6, 5'h00, 5'd31, 16'hbeef);
    write_add(16'd8, 5'd1, 5'd2, 5'd2);
    write_imm(16'd10, 5'h0f, 5'd0, 16'd17);
    write_imm(16'd12, 5'h00, 5'd31, 16'hdead);
    write_add(16'd17, 5'd0, 5'd1, 5'd2);
    write_imm(16'd19, 5'h00, 5'd1, 16'hffff);
    write_add(16'd21, 5'd4, 5'd1, 5'd2);
    write_imm(16'd23, 5'h19, 5'd0, 16'd0);

    // Reset clears the program counter, flags and registers.
    repeat (2) @(posedge clk);
    #1;
    check_word(dbg_pc, 16'd0, "reset PC");
    check_bit(halted, 1'b0, "reset halted");
    check_word(dut.regs.regs[1], 16'd0, "reset register");
    check_bit(dut.zero_flag, 1'b0, "reset zero");
    check_bit(dut.carry_flag, 1'b0, "reset carry");
    @(negedge clk);
    rst = 0;

    // Load operands into R1 and R2.
    step(16'd2);
    check_word(dut.regs.regs[1], 16'hffff, "load R1");
    step(16'd4);
    check_word(dut.regs.regs[2], 16'h0001, "load R2");
    // Addition wraps and sets zero and carry.
    step(16'd6);
    check_word(dut.regs.regs[3], 16'h0000, "add wrap");
    check_bit(dut.zero_flag, 1'b1, "add zero");
    check_bit(dut.carry_flag, 1'b1, "add carry");
    // Loading R31 preserves the flags.
    step(16'd8);
    check_word(dut.regs.regs[31], 16'hbeef, "load R31");
    check_bit(dut.zero_flag, 1'b1, "load preserves zero");
    check_bit(dut.carry_flag, 1'b1, "load preserves carry");
    // Addition without wrap clears zero and carry.
    step(16'd10);
    check_word(dut.regs.regs[1], 16'h0002, "add result");
    check_bit(dut.zero_flag, 1'b0, "add clears zero");
    check_bit(dut.carry_flag, 1'b0, "add clears carry");
    // Jump over an instruction to an odd address.
    step(16'd17);
    check_word(dut.regs.regs[31], 16'hbeef, "jump skips instruction");
    // ADD can write to R0 at the jump target.
    step(16'd19);
    check_word(dut.regs.regs[0], 16'h0003, "add to R0 at odd PC");
    // Set flags before halting, then check halted state remains stable.
    step(16'd21);
    step(16'd23);
    check_bit(dut.zero_flag, 1'b1, "zero before reset");
    check_bit(dut.carry_flag, 1'b1, "carry before reset");
    step(16'd23);
    check_bit(halted, 1'b1, "HLT");
    repeat (3) @(posedge clk);
    #1;
    check_word(dbg_pc, 16'd23, "halted PC");
    check_word(dut.regs.regs[0], 16'h0003, "halted register");

    // Reset must restart the CPU and clear registers and flags after halt.
    @(negedge clk);
    rst = 1;
    write_imm(16'd0, 5'h01, 5'd31, 16'h1234);
    @(posedge clk);
    #1;
    check_word(dbg_pc, 16'd0, "restart PC");
    check_bit(halted, 1'b0, "restart halted");
    check_word(dut.regs.regs[0], 16'd0, "restart R0");
    check_word(dut.regs.regs[31], 16'd0, "restart R31");
    check_bit(dut.zero_flag, 1'b0, "restart zero");
    check_bit(dut.carry_flag, 1'b0, "restart carry");
    @(negedge clk);
    rst = 0;
    // Unsupported instructions halt without writing their destination.
    step(16'd0);
    check_bit(halted, 1'b1, "unsupported opcode halts");
    check_word(dut.regs.regs[31], 16'd0, "unsupported opcode does not write");

    $display("PASS cpu");
    $finish;
  end

  initial begin
    #10000;
    $fatal(1, "FAIL cpu timeout");
  end
endmodule

