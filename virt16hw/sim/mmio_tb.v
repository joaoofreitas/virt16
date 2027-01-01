// mmio_tb - Check Virt16 MMIO initialization and access side effects.
//
// A synchronous memory model backs the registers. CPU events and input are
// handshaken separately so delayed operations can be checked without a CPU.
`timescale 1ns / 1ps

module mmio_tb;
  reg clk = 0;
  always #5 clk = ~clk;
  reg rst = 1;
  reg event_valid = 0, event_write = 0;
  reg [15:0] event_addr = 0, event_wdata = 0;
  wire event_ready, event_write_allowed, initialized, run;
  reg input_valid = 0;
  reg [15:0] input_data = 0;
  wire input_ready, input_pending, uart_tx_valid;
  wire [7:0] uart_tx_data;
  wire mem_valid, mem_write, mem_lock;
  wire [15:0] mem_addr, mem_wdata;
  reg mem_ready = 1, mem_resp_valid = 0;
  reg [15:0] mem_rdata = 0;
  reg [15:0] memory[0:10];

  mmio dut (
      .clk(clk), .rst(rst), .event_valid(event_valid), .event_write(event_write),
      .event_addr(event_addr), .event_wdata(event_wdata),
      .event_ready(event_ready), .event_write_allowed(event_write_allowed),
      .initialized(initialized), .run(run),
      .input_valid(input_valid), .input_data(input_data), .input_ready(input_ready),
      .input_pending(input_pending), .uart_tx_valid(uart_tx_valid), .uart_tx_data(uart_tx_data),
      .mem_valid(mem_valid), .mem_write(mem_write), .mem_lock(mem_lock), .mem_addr(mem_addr),
      .mem_wdata(mem_wdata), .mem_ready(mem_ready),
      .mem_resp_valid(mem_resp_valid), .mem_rdata(mem_rdata)
  );

  always @(posedge clk) begin
    if (rst) mem_resp_valid <= 0;
    else begin
      mem_resp_valid <= mem_valid && mem_ready;
      if (mem_valid && mem_ready) begin
        if (mem_addr == 16'hff06 && !mem_write && !mem_lock)
          $fatal(1, "FAIL status read is not locked");
        if (mem_write) memory[mem_addr[3:0]] <= mem_wdata;
        else mem_rdata <= memory[mem_addr[3:0]];
      end
    end
  end

  task automatic check_word(input [15:0] got, input [15:0] want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%h want=%h", name, got, want);
    else $display("PASS %0s", name);
  endtask

  initial begin
    $dumpfile("build/mmio_tb.vcd");
    $dumpvars(0, mmio_tb);

    // Reset initializes all VM-visible MMIO words through the memory port.
    repeat (2) @(posedge clk);
    @(negedge clk);
    rst = 0;
    wait (initialized);
    #1;
    check_word(memory[0], 16'h3000, "display reset");
    check_word(memory[5], 16'd0, "input reset");
    check_word(memory[8], 16'd1, "UART status reset");
    check_word(memory[9], 16'h2900, "console reset");
    check_word(memory[10], 16'h3100, "font reset");

    // Input updates RAM and preserves the other status bits.
    @(negedge clk);
    memory[6] = 16'ha5a4;
    input_data = 16'hbeef;
    input_valid = 1;
    if (!input_ready) $fatal(1, "FAIL input not ready");
    @(posedge clk);
    #1;
    if (run) $fatal(1, "FAIL CPU not paused for input");
    @(negedge clk);
    input_valid = 0;
    wait (run);
    #1;
    check_word(memory[5], 16'hbeef, "input data");
    check_word(memory[6], 16'ha5a5, "input status set");
    if (!input_pending) $fatal(1, "FAIL input pending");

    // LOAD of input data clears only status bit zero and the pending flag.
    @(negedge clk);
    event_valid = 1;
    event_write = 0;
    event_addr = 16'hff05;
    #1;
    if (event_ready) $fatal(1, "FAIL input LOAD did not wait");
    wait (event_ready);
    check_word(memory[6], 16'ha5a4, "input status cleared");
    @(posedge clk);
    #1;
    if (input_pending) $fatal(1, "FAIL pending not cleared");
    @(negedge clk);
    event_valid = 0;

    // UART status rejects writes, and repeated TX writes generate two events.
    event_addr = 16'hff08;
    event_write = 1;
    #1;
    if (event_write_allowed) $fatal(1, "FAIL UART status write allowed");
    event_addr = 16'hff07;
    event_wdata = 16'h0141;
    event_valid = 1;
    @(posedge clk);
    #1;
    if (!uart_tx_valid || uart_tx_data !== 8'h41) $fatal(1, "FAIL first UART event");
    @(negedge clk);
    event_valid = 0;
    @(posedge clk);
    #1;
    if (uart_tx_valid) $fatal(1, "FAIL UART event did not clear");
    @(negedge clk);
    event_valid = 1;
    @(posedge clk);
    #1;
    if (!uart_tx_valid || uart_tx_data !== 8'h41) $fatal(1, "FAIL repeated UART event");

    $display("PASS mmio");
    $finish;
  end

  initial begin
    #10000;
    $fatal(1, "FAIL mmio timeout");
  end
endmodule
