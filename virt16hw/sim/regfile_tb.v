// regfile_tb - Check writes and asynchronous reads for R1, SP and R31.
//
// Resets the register file, writes three registers on clock edges, then reads
// them through both ports. Post-write reset checking remains a TODO.
`timescale 1ns / 1ps

module regfile_tb;
  reg clk = 0;
  always #5 clk = ~clk;  // 100 MHz clock
  reg         rst;
  reg  [ 4:0] raddr1;
  reg  [ 4:0] raddr2;
  wire [15:0] rdata1;
  wire [15:0] rdata2;
  reg  [ 4:0] waddr;
  reg  [15:0] wdata;
  reg         we;

  regfile dut (
      .clk(clk),
      .rst(rst),
      .raddr1(raddr1),
      .raddr2(raddr2),
      .rdata1(rdata1),
      .rdata2(rdata2),
      .waddr(waddr),
      .wdata(wdata),
      .we(we)
  );

  reg [15:0] r1_val, sp_val, r31_val;

  task automatic check_word(input [15:0] got, input [15:0] want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%h want=%h", name, got, want);
    else $display("PASS %0s got=%h want=%h", name, got, want);
  endtask

  initial begin
    $dumpfile("build/regfile_tb.vcd");
    $dumpvars(0, regfile_tb);

    // Initialize inputs and assert synchronous reset.
    rst    = 1'b1;
    we     = 1'b0;
    waddr  = 5'd0;
    wdata  = 16'd0;
    raddr1 = 5'd0;
    raddr2 = 5'd0;

    repeat (2) @(posedge clk);
    @(negedge clk);
    rst = 1'b0;

    @(posedge clk);
    rst = 0;

    // Write R1, SP and R31.
    @(posedge clk);
    #1;
    we = 1;
    waddr = 5'd1;  // R1
    wdata = 16'h00F0;

    @(posedge clk);
    #1;
    waddr = 5'd16;  // SP
    wdata = 16'h1234;

    @(posedge clk);
    #1;
    waddr = 5'd31;  // R31
    wdata = 16'hBEEF;

    @(posedge clk);
    #1;
    we = 0;
    // Read R1 and SP, then R31.
    raddr1 = 5'd1;  // R1
    raddr2 = 5'd16;  // SP

    #1;
    r1_val = rdata1;
    sp_val = rdata2;

    raddr1 = 5'd31;  // R31
    #1;
    r31_val = rdata1;

    #10;
    check_word(r1_val, 16'h00F0, "regfile R1");
    check_word(sp_val, 16'h1234, "regfile SP");
    check_word(r31_val, 16'hBEEF, "regfile R31");

    // TODO: Check that reset clears the registers after writes.
    $display("PASS regfile");
    $finish;
  end

  initial begin
    #100000;
    $fatal(1, "FAIL regfile timeout");
  end
endmodule
