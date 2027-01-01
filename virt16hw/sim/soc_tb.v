// soc_tb - Exercise CPU memory and stack operations through RAM and MMIO.
//
// Loads and stores use the real synchronous RAM. Checks cover MMIO reset
// values, writable registers, read-only UART status and unmapped high RAM.
`timescale 1ns / 1ps

module soc_tb;
  reg clk = 0;
  always #5 clk = ~clk;

  reg rst = 1;
  wire halted;
  wire [15:0] dbg_pc;

  soc #(
      .ROM_FILE("sim/roms/soc_memory.hex")
  ) dut (
      .clk(clk),
      .rst(rst),
      .halted(halted),
      .dbg_pc(dbg_pc)
  );

  task automatic check_word(input [15:0] got, input [15:0] want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%h want=%h", name, got, want);
    else $display("PASS %0s got=%h want=%h", name, got, want);
  endtask

  task automatic step(input integer cycles, input [15:0] expected_pc);
    begin
      repeat (cycles) @(posedge clk);
      #1;
      check_word(dbg_pc, expected_pc, "instruction PC");
    end
  endtask

  initial begin
    $dumpfile("build/soc_tb.vcd");
    $dumpvars(0, soc_tb);

    // Seed backing RAM behind the MMIO page after the ROM load.
    #1;
    dut.ram_inst.mem[16'hff00] = 16'h5678;

    repeat (2) @(posedge clk);
    #1;
    @(negedge clk);
    rst = 0;

    // Ordinary stores and loads pass through the synchronous RAM.
    step(3, 16'd2);
    step(3, 16'd4);
    step(3, 16'd6);
    check_word(dut.ram_inst.mem[16'h0200], 16'hbeef, "RAM store");
    step(4, 16'd8);
    check_word(dut.cpu_inst.regs.regs[3], 16'hbeef, "RAM load");

    // MMIO resets to the specified values and is separate from RAM.
    step(3, 16'd10);
    step(4, 16'd12);
    check_word(dut.cpu_inst.regs.regs[5], 16'h3000, "display reset value");
    step(3, 16'd14);
    step(3, 16'd16);
    check_word(dut.ram_inst.mem[16'hff00], 16'h5678, "MMIO does not write RAM");
    step(4, 16'd18);
    check_word(dut.cpu_inst.regs.regs[7], 16'hcafe, "MMIO store and load");

    // Unmapped addresses in the FF page remain RAM.
    step(3, 16'd20);
    step(3, 16'd22);
    step(4, 16'd24);
    check_word(dut.cpu_inst.regs.regs[9], 16'hbeef, "unmapped high RAM");

    // UART status is read-only and initially reports ready.
    step(3, 16'd26);
    step(3, 16'd28);
    step(3, 16'd30);
    step(4, 16'd32);
    check_word(dut.cpu_inst.regs.regs[12], 16'h0001, "read-only UART status");
    step(3, 16'd32);
    if (halted !== 1'b1) $fatal(1, "FAIL HLT");

    // Stack writes use MMIO, and stack reads see the mapped register values.
    @(negedge clk);
    rst = 1;
    $readmemh("sim/roms/soc_stack.hex", dut.ram_inst.mem);
    dut.ram_inst.mem[16'hff05] = 16'h1111;
    @(posedge clk);
    #1;
    @(negedge clk);
    rst = 0;
    step(3, 16'd2);
    step(3, 16'd4);
    step(3, 16'd6);
    check_word(dut.io_regs[0], 16'h1234, "PUSH writes display MMIO");
    check_word(dut.ram_inst.mem[16'hff00], 16'h5678, "PUSH bypasses RAM");
    step(4, 16'd8);
    check_word(dut.cpu_inst.regs.regs[2], 16'h1234, "POP reads display MMIO");
    step(3, 16'd10);
    step(3, 16'd12);
    step(3, 16'd14);
    step(3, 16'd16);
    step(3, 16'd18);
    step(3, 16'd20);
    step(3, 16'd22);
    step(4, 16'd24);
    check_word(dut.cpu_inst.regs.regs[5], 16'hbeef, "POP reads input MMIO");
    check_word(dut.io_regs[6], 16'd1, "POP preserves input status");
    check_word(dut.ram_inst.mem[16'hff05], 16'h1111, "POP uses MMIO not RAM");
    step(3, 16'd24);
    if (halted !== 1'b1) $fatal(1, "FAIL stack HLT");

    $display("PASS soc");
    $finish;
  end

  initial begin
    #10000;
    $fatal(1, "FAIL soc timeout");
  end
endmodule
