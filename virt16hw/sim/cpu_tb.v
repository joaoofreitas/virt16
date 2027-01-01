// cpu_tb - Exercise the implemented CPU instructions and reset.
//
// A synchronous-read memory supplies a small instruction program. Checks
// cover arithmetic, logic, comparisons, branches, halting and reset.
// Each instruction is allowed three clock edges to complete.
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

  task automatic exec_imm(input [4:0] op, input [4:0] x, input [15:0] value);
    reg [15:0] address;
    begin
      address = dbg_pc;
      write_imm(address, op, x, value);
      step(address + 16'd2);
    end
  endtask

  task automatic exec_reg(input [4:0] op, input [4:0] x, input [4:0] y, input [4:0] z);
    reg [15:0] address;
    reg [31:0] instruction;
    begin
      address = dbg_pc;
      instruction = {op, x, y, z, 12'd0};
      memory[address] = instruction[31:16];
      memory[address + 16'd1] = instruction[15:0];
      step(address + 16'd2);
    end
  endtask

  task automatic check_branch(input [4:0] op, input expected_taken);
    reg [15:0] address;
    begin
      address = dbg_pc;
      write_imm(address, op, 5'd0, address + 16'd6);
      step(address + (expected_taken ? 16'd6 : 16'd2));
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

    // Restart for the milestone 6a register and branch instructions.
    @(negedge clk);
    rst = 1;
    @(posedge clk);
    #1;
    check_bit(dut.equal_flag, 1'b0, "reset equal");
    check_bit(dut.greater_flag, 1'b0, "reset greater");
    check_bit(dut.less_flag, 1'b0, "reset less");
    @(negedge clk);
    rst = 0;
    exec_imm(5'h00, 5'd1, 16'hffff);
    exec_imm(5'h00, 5'd2, 16'h0001);
    exec_reg(5'h06, 5'd3, 5'd1, 5'd2);

    // MOV and logic instructions must preserve zero and carry.
    exec_reg(5'h03, 5'd4, 5'd1, 5'd0);
    check_word(dut.regs.regs[4], 16'hffff, "MOV");
    exec_reg(5'h08, 5'd4, 5'd1, 5'd2);
    check_word(dut.regs.regs[4], 16'h0001, "AND");
    exec_reg(5'h09, 5'd4, 5'd1, 5'd2);
    check_word(dut.regs.regs[4], 16'hffff, "OR");
    exec_reg(5'h0a, 5'd4, 5'd1, 5'd2);
    check_word(dut.regs.regs[4], 16'hfffe, "XOR");
    exec_reg(5'h0b, 5'd4, 5'd1, 5'd0);
    check_word(dut.regs.regs[4], 16'h0000, "NOT");
    exec_reg(5'h0c, 5'd4, 5'd2, 5'd2);
    check_word(dut.regs.regs[4], 16'h0002, "SHL");
    exec_reg(5'h0d, 5'd4, 5'd1, 5'd2);
    check_word(dut.regs.regs[4], 16'h7fff, "SHR");
    exec_imm(5'h00, 5'd5, 16'd0);
    exec_reg(5'h0c, 5'd4, 5'd1, 5'd5);
    check_word(dut.regs.regs[4], 16'hffff, "SHL by 0");
    exec_imm(5'h00, 5'd5, 16'd15);
    exec_reg(5'h0c, 5'd4, 5'd2, 5'd5);
    check_word(dut.regs.regs[4], 16'h8000, "SHL by 15");
    exec_reg(5'h0d, 5'd4, 5'd1, 5'd5);
    check_word(dut.regs.regs[4], 16'h0001, "SHR by 15");
    exec_imm(5'h00, 5'd5, 16'd16);
    exec_reg(5'h0c, 5'd4, 5'd1, 5'd5);
    check_word(dut.regs.regs[4], 16'd0, "SHL by 16");
    exec_reg(5'h0d, 5'd4, 5'd1, 5'd5);
    check_word(dut.regs.regs[4], 16'd0, "SHR by 16");
    exec_imm(5'h00, 5'd5, 16'h8000);
    exec_reg(5'h0d, 5'd4, 5'd1, 5'd5);
    check_word(dut.regs.regs[4], 16'd0, "SHR by large count");
    check_bit(dut.zero_flag, 1'b1, "logic preserves zero");
    check_bit(dut.carry_flag, 1'b1, "logic preserves carry");

    // INC and DEC read their destination, update zero and preserve carry.
    exec_reg(5'h04, 5'd1, 5'd0, 5'd0);
    check_word(dut.regs.regs[1], 16'd0, "INC wrap");
    check_bit(dut.zero_flag, 1'b1, "INC zero");
    check_bit(dut.carry_flag, 1'b1, "INC preserves carry");
    exec_reg(5'h05, 5'd1, 5'd0, 5'd0);
    check_word(dut.regs.regs[1], 16'hffff, "DEC wrap");
    check_bit(dut.zero_flag, 1'b0, "DEC zero");
    check_bit(dut.carry_flag, 1'b1, "DEC preserves carry");
    check_branch(5'h10, 1'b0);
    check_branch(5'h1b, 1'b1);

    // SUB updates zero and borrow, including when destination aliases input.
    exec_reg(5'h07, 5'd3, 5'd3, 5'd2);
    check_word(dut.regs.regs[3], 16'hffff, "SUB borrow");
    check_bit(dut.zero_flag, 1'b0, "SUB nonzero");
    check_bit(dut.carry_flag, 1'b1, "SUB borrow flag");
    exec_reg(5'h07, 5'd3, 5'd2, 5'd2);
    check_word(dut.regs.regs[3], 16'd0, "SUB equal");
    check_bit(dut.zero_flag, 1'b1, "SUB zero");
    check_bit(dut.carry_flag, 1'b0, "SUB clears carry");
    check_branch(5'h10, 1'b1);
    check_branch(5'h1b, 1'b0);

    // CMP uses X and Y, changes only comparison flags, and compares unsigned.
    exec_reg(5'h0e, 5'd2, 5'd2, 5'd0);
    check_bit(dut.equal_flag, 1'b1, "CMP equal");
    check_bit(dut.greater_flag, 1'b0, "CMP equal not greater");
    check_bit(dut.less_flag, 1'b0, "CMP equal not less");
    check_bit(dut.zero_flag, 1'b1, "CMP preserves zero");
    check_bit(dut.carry_flag, 1'b0, "CMP preserves carry");
    check_branch(5'h11, 1'b1);
    check_branch(5'h12, 1'b0);
    check_branch(5'h13, 1'b0);
    check_branch(5'h14, 1'b0);

    // Arithmetic changes zero independently of the comparison flags.
    exec_reg(5'h06, 5'd4, 5'd2, 5'd2);
    check_bit(dut.zero_flag, 1'b0, "ADD clears zero after CMP");
    check_bit(dut.equal_flag, 1'b1, "ADD preserves equal");
    check_branch(5'h10, 1'b0);
    check_branch(5'h11, 1'b1);
    exec_reg(5'h07, 5'd3, 5'd2, 5'd2);

    exec_reg(5'h0e, 5'd1, 5'd2, 5'd0);
    check_bit(dut.equal_flag, 1'b0, "CMP greater not equal");
    check_bit(dut.greater_flag, 1'b1, "CMP unsigned greater");
    check_bit(dut.less_flag, 1'b0, "CMP greater not less");
    check_branch(5'h11, 1'b0);
    check_branch(5'h12, 1'b1);
    check_branch(5'h13, 1'b1);
    check_branch(5'h14, 1'b0);

    exec_reg(5'h0e, 5'd2, 5'd1, 5'd0);
    check_bit(dut.equal_flag, 1'b0, "CMP less not equal");
    check_bit(dut.greater_flag, 1'b0, "CMP less not greater");
    check_bit(dut.less_flag, 1'b1, "CMP unsigned less");
    check_branch(5'h13, 1'b0);
    check_branch(5'h14, 1'b1);
    check_bit(dut.zero_flag, 1'b1, "branches preserve zero");
    check_bit(dut.carry_flag, 1'b0, "branches preserve carry");

    // Reset clears comparison flags after CMP has set one.
    @(negedge clk);
    rst = 1;
    @(posedge clk);
    #1;
    check_bit(dut.equal_flag, 1'b0, "reset clears equal");
    check_bit(dut.greater_flag, 1'b0, "reset clears greater");
    check_bit(dut.less_flag, 1'b0, "reset clears less");

    $display("PASS cpu");
    $finish;
  end

  initial begin
    #10000;
    $fatal(1, "FAIL cpu timeout");
  end
endmodule

