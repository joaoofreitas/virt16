// soc_tb - Exercise CPU, RAM-backed MMIO and an external memory arbiter.
//
// The MMIO controller and a second peripheral share the SoC memory port.
// Assembled programs check RAM, stack accesses, input and UART events.
`timescale 1ns / 1ps

module soc_tb;
  reg clk = 0;
  always #5 clk = ~clk;
  reg rst = 1;
  wire halted;
  wire [15:0] dbg_pc;

  wire mmio_initialized, mmio_run, event_valid, event_write, event_ready;
  wire event_write_allowed;
  wire [15:0] event_addr, event_wdata;
  reg input_valid = 0;
  reg [15:0] input_data = 0;
  wire input_ready, input_pending, uart_tx_valid;
  wire [7:0] uart_tx_data;
  integer tx_count = 0;

  wire controller_valid, controller_write, controller_lock, controller_ready, controller_response;
  wire [15:0] controller_addr, controller_wdata, controller_rdata;
  reg peripheral_valid = 0, peripheral_write = 0;
  reg [15:0] peripheral_addr = 0, peripheral_wdata = 0;
  wire [1:0] req_ready, resp_valid;
  wire [31:0] resp_rdata;
  wire mem_valid, mem_write, mem_ready, mem_resp_valid;
  wire [15:0] mem_addr, mem_wdata, mem_rdata;

  soc #(.ROM_FILE("sim/roms/soc_memory.hex")) dut (
      .clk(clk), .rst(rst), .halted(halted), .dbg_pc(dbg_pc),
      .mmio_initialized(mmio_initialized), .mmio_run(mmio_run),
      .mmio_valid(event_valid), .mmio_write(event_write),
      .mmio_addr(event_addr), .mmio_wdata(event_wdata),
      .mmio_ready(event_ready), .mmio_write_allowed(event_write_allowed),
      .mem_valid(mem_valid), .mem_write(mem_write), .mem_addr(mem_addr),
      .mem_wdata(mem_wdata), .mem_ready(mem_ready),
      .mem_resp_valid(mem_resp_valid), .mem_rdata(mem_rdata)
  );

  mmio controller (
      .clk(clk), .rst(rst),
      .event_valid(event_valid), .event_write(event_write), .event_addr(event_addr),
      .event_wdata(event_wdata), .event_ready(event_ready),
      .event_write_allowed(event_write_allowed), .initialized(mmio_initialized), .run(mmio_run),
      .input_valid(input_valid), .input_data(input_data), .input_ready(input_ready),
      .input_pending(input_pending), .uart_tx_valid(uart_tx_valid), .uart_tx_data(uart_tx_data),
      .mem_valid(controller_valid), .mem_write(controller_write), .mem_lock(controller_lock),
      .mem_addr(controller_addr), .mem_wdata(controller_wdata), .mem_ready(controller_ready),
      .mem_resp_valid(controller_response), .mem_rdata(controller_rdata)
  );

  memory_arbiter #(.CLIENTS(2)) arbiter (
      .clk(clk), .rst(rst),
      .req_valid({peripheral_valid, controller_valid}),
      .req_write({peripheral_write, controller_write}),
      .req_lock({1'b0, controller_lock}),
      .req_addr({peripheral_addr, controller_addr}),
      .req_wdata({peripheral_wdata, controller_wdata}),
      .req_ready(req_ready), .resp_valid(resp_valid), .resp_rdata(resp_rdata),
      .mem_valid(mem_valid), .mem_write(mem_write), .mem_addr(mem_addr),
      .mem_wdata(mem_wdata), .mem_ready(mem_ready),
      .mem_resp_valid(mem_resp_valid), .mem_rdata(mem_rdata)
  );
  assign controller_ready = req_ready[0];
  assign controller_response = resp_valid[0];
  assign controller_rdata = resp_rdata[15:0];

  always @(posedge clk) begin
    if (uart_tx_valid) begin
      tx_count <= tx_count + 1;
      if (uart_tx_data !== 8'h41) $fatal(1, "FAIL UART byte");
    end
  end

  task automatic check_word(input [15:0] got, input [15:0] want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%h want=%h", name, got, want);
    else $display("PASS %0s got=%h want=%h", name, got, want);
  endtask

  task automatic wait_pc(input [15:0] expected_pc);
    begin
      while (dbg_pc !== expected_pc) begin
        @(posedge clk);
        #1;
      end
    end
  endtask

  task automatic start_after_reset;
    begin
      @(negedge clk);
      rst = 0;
      wait (mmio_initialized);
      @(negedge clk);
    end
  endtask

  initial begin
    $dumpfile("build/soc_tb.vcd");
    $dumpvars(0, soc_tb);

    // Reset initializes RAM-backed MMIO before the CPU begins.
    repeat (2) @(posedge clk);
    start_after_reset;
    check_word(dut.ram_inst.mem[16'hff00], 16'h3000, "display reset in RAM");
    check_word(dut.ram_inst.mem[16'hff08], 16'h0001, "UART reset in RAM");

    // CPU writes take priority over a conflicting peripheral read.
    wait_pc(16'd4);
    wait (dut.bus_we && dut.bus_addr == 16'h0200);
    @(negedge clk);
    peripheral_valid = 1;
    peripheral_addr = 16'h0200;
    peripheral_write = 0;
    #1;
    if (req_ready[1]) $fatal(1, "FAIL conflicting read accepted");
    @(posedge clk);
    #1;
    check_word(dut.ram_inst.mem[16'h0200], 16'hbeef, "CPU RAM store");
    @(posedge clk);
    #1;
    if (!resp_valid[1]) $fatal(1, "FAIL peripheral read response");
    check_word(resp_rdata[31:16], 16'hbeef, "peripheral reads CPU write");
    @(negedge clk);
    peripheral_valid = 0;
    wait_pc(16'd8);
    check_word(dut.cpu_inst.regs.regs[3], 16'hbeef, "CPU RAM load");

    // MMIO values are ordinary RAM words with VM-defined access behavior.
    wait_pc(16'd12);
    check_word(dut.cpu_inst.regs.regs[5], 16'h3000, "display reset value");
    wait_pc(16'd16);
    check_word(dut.ram_inst.mem[16'hff00], 16'hcafe, "MMIO store reaches RAM");
    wait_pc(16'd18);
    check_word(dut.cpu_inst.regs.regs[7], 16'hcafe, "MMIO load");
    wait_pc(16'd24);
    check_word(dut.cpu_inst.regs.regs[9], 16'hbeef, "unmapped high RAM");
    wait_pc(16'd32);
    check_word(dut.cpu_inst.regs.regs[12], 16'h0001, "read-only UART status");
    wait (halted);

    // Stack accesses use RAM; POP from input does not clear input status.
    @(negedge clk);
    rst = 1;
    $readmemh("sim/roms/soc_stack.hex", dut.ram_inst.mem);
    @(posedge clk);
    #1;
    start_after_reset;
    wait_pc(16'd6);
    check_word(dut.ram_inst.mem[16'hff00], 16'h1234, "PUSH writes display");
    wait_pc(16'd8);
    check_word(dut.cpu_inst.regs.regs[2], 16'h1234, "POP reads display");
    wait_pc(16'd24);
    check_word(dut.cpu_inst.regs.regs[5], 16'hbeef, "POP reads input");
    check_word(dut.ram_inst.mem[16'hff06], 16'd1, "POP preserves status");
    wait (halted);

    // Repeated TX writes produce events while their full word stays in RAM.
    @(negedge clk);
    rst = 1;
    $readmemh("sim/roms/soc_mmio.hex", dut.ram_inst.mem);
    @(posedge clk);
    #1;
    start_after_reset;
    wait_pc(16'd24);
    check_word(dut.cpu_inst.regs.regs[3], 16'h0141, "UART TX readback");
    check_word(dut.cpu_inst.regs.regs[4], 16'd1, "UART status protected");
    if (tx_count !== 2) $fatal(1, "FAIL repeated UART writes");

    // Input pauses the CPU until data and status are both in RAM.
    @(negedge clk);
    input_data = 16'hbeef;
    input_valid = 1;
    #1;
    if (!input_ready) $fatal(1, "FAIL input not ready");
    @(posedge clk);
    #1;
    if (mmio_run) $fatal(1, "FAIL input did not pause CPU");
    @(negedge clk);
    input_valid = 0;
    wait (mmio_run);
    #1;
    check_word(dut.ram_inst.mem[16'hff05], 16'hbeef, "input reaches RAM");
    check_word(dut.ram_inst.mem[16'hff06], 16'hffff, "input sets status");
    if (!input_pending) $fatal(1, "FAIL input pending");

    // LOAD reads the input value and clears only the unread bit and pending.
    wait_pc(16'd28);
    check_word(dut.cpu_inst.regs.regs[5], 16'hbeef, "LOAD reads input");
    check_word(dut.ram_inst.mem[16'hff06], 16'hfffe, "LOAD clears status");
    if (input_pending) $fatal(1, "FAIL LOAD did not clear pending");
    wait_pc(16'd32);
    check_word(dut.cpu_inst.regs.regs[6], 16'hfffe, "status readback");
    wait (halted);

    $display("PASS soc");
    $finish;
  end

  initial begin
    #20000;
    $fatal(1, "FAIL soc timeout");
  end
endmodule
