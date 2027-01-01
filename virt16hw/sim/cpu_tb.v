// cpu_tb - Exercise the implemented CPU instructions and reset.
//
// Assembled ROMs supply programs to a synchronous-read memory. Checks cover
// arithmetic, logic, branches, memory, stack operations and reset.
// Loads, pops and returns take four clock edges; other instructions take three.
`timescale 1ns / 1ps

module cpu_tb;
  reg clk = 0;
  always #5 clk = ~clk;

  reg rst = 1;
  reg stall = 0;
  wire [15:0] bus_addr, bus_wdata;
  wire bus_we;
  reg [15:0] bus_rdata;
  wire halted;
  wire interrupt_enabled;
  wire [15:0] dbg_pc;
  reg [15:0] memory[0:65535];
  integer bus_writes = 0;
  integer writes_before;
  reg [15:0] main_call_pc, outer_call_pc;

  cpu dut (
      .clk(clk),
      .rst(rst),
      .stall(stall),
      .bus_addr(bus_addr),
      .bus_wdata(bus_wdata),
      .bus_we(bus_we),
      .bus_read(),
      .bus_load(),
      .bus_rdata(bus_rdata),
      .halted(halted),
      .interrupt_enabled(interrupt_enabled),
      .dbg_pc(dbg_pc)
  );

  always @(posedge clk) if (!stall) begin
    if (bus_we) begin
      memory[bus_addr] <= bus_wdata;
      bus_writes <= bus_writes + 1;
    end
    bus_rdata <= memory[bus_addr];
  end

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

  task automatic next_instruction;
    step(dbg_pc + 16'd2);
  endtask

  task automatic check_branch(input expected_taken);
    reg [15:0] address, target;
    begin
      address = dbg_pc;
      target  = memory[address+16'd1];
      check_word(target, address + 16'd4, "branch target");
      step(expected_taken ? target : address + 16'd2);
      if (!expected_taken) step(target);
    end
  endtask

  task automatic exec_load(input [4:0] y);
    reg [15:0] address, source;
    begin
      address = dbg_pc;
      source  = dut.regs.regs[y];
      repeat (3) @(posedge clk);
      #1;
      check_word(dbg_pc, address, "load waits for memory");
      check_word(bus_addr, source, "load address held");
      check_bit(bus_we, 1'b0, "load does not write memory");
      @(posedge clk);
      #1;
      check_word(dbg_pc, address + 16'd2, "load completes");
    end
  endtask

  task automatic exec_return(input [15:0] expected_pc);
    reg [15:0] address, source;
    begin
      address = dbg_pc;
      source  = dut.regs.regs[16];
      repeat (3) @(posedge clk);
      #1;
      check_word(dbg_pc, address, "return waits for memory");
      check_word(bus_addr, source, "return address held");
      check_bit(bus_we, 1'b0, "return does not write memory");
      @(posedge clk);
      #1;
      check_word(dbg_pc, expected_pc, "return completes");
    end
  endtask

  initial begin
    $dumpfile("build/cpu_tb.vcd");
    $dumpvars(0, cpu_tb);

    // Load the program and its odd-address continuation.
    $readmemh("sim/roms/cpu_basic.hex", memory);
    $readmemh("sim/roms/cpu_odd.hex", memory, 17);
    // The assembler cannot name R31, but the CPU must support it.
    memory[6][10:6]  = 5'd31;
    memory[12][10:6] = 5'd31;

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
    $readmemh("sim/roms/cpu_unsupported.hex", memory);
    memory[0][10:6] = 5'd31;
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
    $readmemh("sim/roms/cpu_logic.hex", memory);
    @(negedge clk);
    rst = 0;
    next_instruction;
    next_instruction;
    next_instruction;

    // MOV and logic instructions must preserve zero and carry.
    next_instruction;
    check_word(dut.regs.regs[4], 16'hffff, "MOV");
    next_instruction;
    check_word(dut.regs.regs[4], 16'h0001, "AND");
    next_instruction;
    check_word(dut.regs.regs[4], 16'hffff, "OR");
    next_instruction;
    check_word(dut.regs.regs[4], 16'hfffe, "XOR");
    next_instruction;
    check_word(dut.regs.regs[4], 16'h0000, "NOT");
    next_instruction;
    check_word(dut.regs.regs[4], 16'h0002, "SHL");
    next_instruction;
    check_word(dut.regs.regs[4], 16'h7fff, "SHR");
    next_instruction;
    next_instruction;
    check_word(dut.regs.regs[4], 16'hffff, "SHL by 0");
    next_instruction;
    next_instruction;
    check_word(dut.regs.regs[4], 16'h8000, "SHL by 15");
    next_instruction;
    check_word(dut.regs.regs[4], 16'h0001, "SHR by 15");
    next_instruction;
    next_instruction;
    check_word(dut.regs.regs[4], 16'd0, "SHL by 16");
    next_instruction;
    check_word(dut.regs.regs[4], 16'd0, "SHR by 16");
    next_instruction;
    next_instruction;
    check_word(dut.regs.regs[4], 16'd0, "SHR by large count");
    check_bit(dut.zero_flag, 1'b1, "logic preserves zero");
    check_bit(dut.carry_flag, 1'b1, "logic preserves carry");

    // INC and DEC read their destination, update zero and preserve carry.
    next_instruction;
    check_word(dut.regs.regs[1], 16'd0, "INC wrap");
    check_bit(dut.zero_flag, 1'b1, "INC zero");
    check_bit(dut.carry_flag, 1'b1, "INC preserves carry");
    next_instruction;
    check_word(dut.regs.regs[1], 16'hffff, "DEC wrap");
    check_bit(dut.zero_flag, 1'b0, "DEC zero");
    check_bit(dut.carry_flag, 1'b1, "DEC preserves carry");
    check_branch(1'b0);
    check_branch(1'b1);

    // SUB updates zero and borrow, including when destination aliases input.
    next_instruction;
    check_word(dut.regs.regs[3], 16'hffff, "SUB borrow");
    check_bit(dut.zero_flag, 1'b0, "SUB nonzero");
    check_bit(dut.carry_flag, 1'b1, "SUB borrow flag");
    next_instruction;
    check_word(dut.regs.regs[3], 16'd0, "SUB equal");
    check_bit(dut.zero_flag, 1'b1, "SUB zero");
    check_bit(dut.carry_flag, 1'b0, "SUB clears carry");
    check_branch(1'b1);
    check_branch(1'b0);

    // CMP uses X and Y, changes only comparison flags, and compares unsigned.
    next_instruction;
    check_bit(dut.equal_flag, 1'b1, "CMP equal");
    check_bit(dut.greater_flag, 1'b0, "CMP equal not greater");
    check_bit(dut.less_flag, 1'b0, "CMP equal not less");
    check_bit(dut.zero_flag, 1'b1, "CMP preserves zero");
    check_bit(dut.carry_flag, 1'b0, "CMP preserves carry");
    check_branch(1'b1);
    check_branch(1'b0);
    check_branch(1'b0);
    check_branch(1'b0);

    // Arithmetic changes zero independently of the comparison flags.
    next_instruction;
    check_bit(dut.zero_flag, 1'b0, "ADD clears zero after CMP");
    check_bit(dut.equal_flag, 1'b1, "ADD preserves equal");
    check_branch(1'b0);
    check_branch(1'b1);
    next_instruction;

    next_instruction;
    check_bit(dut.equal_flag, 1'b0, "CMP greater not equal");
    check_bit(dut.greater_flag, 1'b1, "CMP unsigned greater");
    check_bit(dut.less_flag, 1'b0, "CMP greater not less");
    check_branch(1'b0);
    check_branch(1'b1);
    check_branch(1'b1);
    check_branch(1'b0);

    next_instruction;
    check_bit(dut.equal_flag, 1'b0, "CMP less not equal");
    check_bit(dut.greater_flag, 1'b0, "CMP less not greater");
    check_bit(dut.less_flag, 1'b1, "CMP unsigned less");
    check_branch(1'b0);
    check_branch(1'b1);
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
    $readmemh("sim/roms/cpu_memory.hex", memory);

    // Load and store use X and Y in opposite roles and preserve the flags.
    @(negedge clk);
    rst = 0;
    next_instruction;
    next_instruction;
    next_instruction;
    next_instruction;
    next_instruction;
    next_instruction;
    memory[16'h4000] = 16'h1234;
    writes_before = bus_writes;
    next_instruction;
    check_word(memory[16'h4000], 16'hcafe, "STORE X address, Y value");
    if (bus_writes !== writes_before + 1) $fatal(1, "FAIL STORE write count");
    exec_load(5'd10);
    check_word(dut.regs.regs[12], 16'hcafe, "LOAD X from Y address");
    check_word(dut.regs.regs[10], 16'h4000, "LOAD preserves Y");
    check_bit(dut.zero_flag, 1'b1, "memory preserves zero");
    check_bit(dut.carry_flag, 1'b1, "memory preserves carry");
    check_bit(dut.greater_flag, 1'b1, "memory preserves compare");
    check_bit(dut.equal_flag, 1'b0, "memory preserves not equal");
    check_bit(dut.less_flag, 1'b0, "memory preserves not less");

    // The address is captured before a load writes back to the same register.
    exec_load(5'd10);
    check_word(dut.regs.regs[10], 16'hcafe, "LOAD with X equal to Y");
    next_instruction;
    next_instruction;
    check_word(memory[16'h4001], 16'h4001, "STORE with X equal to Y");
    next_instruction;
    next_instruction;
    exec_load(5'd14);
    check_word(dut.regs.regs[14], 16'hcafe, "LOAD at last address");

    // Reset suppresses a pending store rather than writing during reset.
    writes_before = bus_writes;
    repeat (2) @(posedge clk);
    #1;
    check_bit(bus_we, 1'b1, "STORE write pending");
    @(negedge clk);
    rst = 1;
    #1;
    check_bit(bus_we, 1'b0, "reset suppresses STORE");
    @(posedge clk);
    #1;
    check_word(memory[16'h4001], 16'h4001, "reset preserves memory");
    if (bus_writes !== writes_before) $fatal(1, "FAIL reset write count");

    // PUSH SP uses the decremented value, including the initial wrap.
    check_bit(interrupt_enabled, 1'b0, "reset disables interrupts");
    $readmemh("sim/roms/cpu_stack.hex", memory);
    @(negedge clk);
    rst = 0;
    writes_before = bus_writes;
    next_instruction;
    check_word(dut.regs.regs[16], 16'hffff, "PUSH SP wraps");
    check_word(memory[16'hffff], 16'hffff, "PUSH SP stores new SP");
    if (bus_writes !== writes_before + 1) $fatal(1, "FAIL PUSH write count");
    exec_load(5'd16);
    check_word(dut.regs.regs[1], 16'hffff, "POP after wrap");
    check_word(dut.regs.regs[16], 16'd0, "POP SP wraps");

    // Nested pushes and pops are LIFO; POP SP increments the loaded value.
    next_instruction;
    next_instruction;
    next_instruction;
    check_word(memory[16'h3fff], 16'h1234, "PUSH register");
    next_instruction;
    check_word(memory[16'h3ffe], 16'h3ffe, "PUSH SP value");
    exec_load(5'd16);
    check_word(dut.regs.regs[3], 16'h3ffe, "first POP");
    exec_load(5'd16);
    check_word(dut.regs.regs[4], 16'h1234, "second POP");
    check_word(dut.regs.regs[16], 16'h4000, "LIFO restores SP");
    next_instruction;
    next_instruction;
    exec_load(5'd16);
    check_word(dut.regs.regs[16], 16'h2222, "POP SP uses loaded value");

    // NOP, EI and DI preserve arithmetic and comparison flags.
    next_instruction;
    next_instruction;
    next_instruction;
    next_instruction;
    next_instruction;
    next_instruction;
    check_bit(dut.zero_flag, 1'b1, "NOP preserves zero");
    check_bit(dut.carry_flag, 1'b1, "NOP preserves carry");
    check_bit(dut.greater_flag, 1'b1, "NOP preserves compare");
    next_instruction;
    check_bit(interrupt_enabled, 1'b1, "EI enables interrupts");
    next_instruction;
    check_bit(interrupt_enabled, 1'b0, "DI disables interrupts");

    // CALL saves its own PC; RETI and RET restore nested return addresses.
    main_call_pc = dbg_pc;
    step(memory[main_call_pc+16'd1]);
    check_word(dut.regs.regs[16], 16'h3fff, "CALL decrements SP");
    check_word(memory[16'h3fff], main_call_pc, "CALL saves own PC");
    outer_call_pc = dbg_pc;
    step(memory[outer_call_pc+16'd1]);
    check_word(dut.regs.regs[16], 16'h3ffe, "nested CALL SP");
    check_word(memory[16'h3ffe], outer_call_pc, "nested CALL saves PC");
    next_instruction;
    check_bit(interrupt_enabled, 1'b1, "nested EI");
    next_instruction;
    check_bit(interrupt_enabled, 1'b0, "nested DI");
    exec_return(outer_call_pc + 16'd2);
    check_bit(interrupt_enabled, 1'b1, "RETI enables interrupts");
    check_word(dut.regs.regs[16], 16'h3fff, "RETI increments SP");
    exec_return(main_call_pc + 16'd2);
    check_word(dut.regs.regs[16], 16'h4000, "RET increments SP");
    check_bit(interrupt_enabled, 1'b1, "RET preserves interrupts");
    check_bit(dut.zero_flag, 1'b1, "calls preserve zero");
    check_bit(dut.carry_flag, 1'b1, "calls preserve carry");
    check_bit(dut.greater_flag, 1'b1, "calls preserve compare");

    // Return-address addition wraps at the 16-bit boundary.
    next_instruction;
    memory[16'h5000] = 16'hffff;
    exec_return(16'd1);
    check_word(dut.regs.regs[16], 16'h5001, "wrapping RET SP");

    // Reset suppresses a pending stack write.
    @(negedge clk);
    rst = 1;
    $readmemh("sim/roms/cpu_stack.hex", memory);
    @(posedge clk);
    #1;
    @(negedge clk);
    rst = 0;
    writes_before = bus_writes;
    repeat (2) @(posedge clk);
    #1;
    check_bit(bus_we, 1'b1, "PUSH write pending");
    @(negedge clk);
    rst = 1;
    #1;
    check_bit(bus_we, 1'b0, "reset suppresses PUSH");
    @(posedge clk);
    #1;
    check_word(dut.regs.regs[16], 16'd0, "reset clears SP");
    check_bit(interrupt_enabled, 1'b0, "reset clears interrupt flag");
    if (bus_writes !== writes_before) $fatal(1, "FAIL reset PUSH write count");

    // A stalled PUSH must not advance, change SP or write more than once.
    @(negedge clk);
    rst = 0;
    repeat (2) @(posedge clk);
    #1;
    check_bit(bus_we, 1'b1, "PUSH ready to stall");
    @(negedge clk);
    stall = 1;
    repeat (3) @(posedge clk);
    #1;
    check_word(dbg_pc, 16'd0, "stalled PC");
    check_word(dut.regs.regs[16], 16'd0, "stalled SP");
    if (bus_writes !== writes_before) $fatal(1, "FAIL stalled PUSH write count");
    @(negedge clk);
    stall = 0;
    @(posedge clk);
    #1;
    check_word(dbg_pc, 16'd2, "resumed PC");
    check_word(dut.regs.regs[16], 16'hffff, "resumed PUSH SP");
    if (bus_writes !== writes_before + 1) $fatal(1, "FAIL resumed PUSH write count");

    $display("PASS cpu");
    $finish;
  end

  initial begin
    #10000;
    $fatal(1, "FAIL cpu timeout");
  end
endmodule

