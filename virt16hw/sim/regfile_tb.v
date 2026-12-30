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

  integer errors = 0;
  // Store the results of R1, SP, and R31 for checking after reset
  reg [15:0] r1_val, sp_val, r31_val;

  task check(input [15:0] got, input [15:0] want, input [127:0] name);
    if (got !== want) begin
      $display("FAIL %0s got=%h want=%h", name, got, want);
      errors = errors + 1;
    end
  endtask

  initial begin
    $dumpfile("build/regfile_tb.vcd");
    $dumpvars(0, regfile_tb);

    // Input: write R1=0x00F0, SP=0x1234, reg31=0xBEEF, read back, reset, read.
    // Expected: PASS regfile r1=00f0 sp=1234 r31=beef reset=0000


    rst    = 1'b1;
    we     = 1'b0;
    waddr  = 5'd0;
    wdata  = 16'd0;
    raddr1 = 5'd0;
    raddr2 = 5'd0;

    // Synchronous reset needs a posedge clk
    repeat (2) @(posedge clk);
    @(negedge clk);
    rst = 1'b0;

    @(posedge clk);
    rst = 0;

    // Write the R1, SP, and R31 registers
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
    // read back R1, SP, R31
    raddr1 = 5'd1;  // R1
    raddr2 = 5'd16;  // SP

    // First pair (R1, SP)
    #1;
    r1_val = rdata1;
    sp_val = rdata2;

    // Last register (R31)
    raddr1 = 5'd31;  // R31
    #1;
    r31_val = rdata1;

    #10;
    check(r1_val, 16'h00F0, "regfile R1");
    check(sp_val, 16'h1234, "regfile SP");
    check(r31_val, 16'hBEEF, "regfile R31");

    // TODO  Then reset and check if all registers are cleared 
    if (errors == 0) $display("PASS regfile r1=%h sp=%h r31=%h", r1_val, sp_val, r31_val);
    $finish;
  end

  // Logger
  always @(posedge clk)
    $display(
        "t=%0t rst=%b we=%b waddr=%0d wdata=%h raddr1=%0d rdata1=%h r31=%h",
        $time,
        rst,
        we,
        waddr,
        wdata,
        raddr1,
        rdata1,
        dut.regs[31]
    );

  // Watchdog
  initial begin  // watchdog: never hang forever
    #100000;
    $display("FAIL timeout");
    $finish;
  end
endmodule
