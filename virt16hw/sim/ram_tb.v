`timescale 1ns / 1ps

module ram_tb;
  reg clk = 0;
  always #5 clk = ~clk;  // 100 MHz clock

  reg [15:0] a_addr, a_wdata, b_addr;
  reg a_we;
  wire [15:0] a_rdata, b_rdata;

  ram dut (
      .clk(clk),
      .a_addr(a_addr),
      .a_wdata(a_wdata),
      .a_we(a_we),
      .a_rdata(a_rdata),
      .b_addr(b_addr),
      .b_rdata(b_rdata)
  );

  integer errors = 0;
  task check(input [15:0] got, input [15:0] want, input [127:0] name);
    if (got !== want) begin
      $display("FAIL %0s got=%h want=%h", name, got, want);
      errors = errors + 1;
    end
  endtask

  initial begin
    $dumpfile("build/ram_tb.vcd");
    $dumpvars(0, ram_tb);

    // write 0x1234 to 0x0100 on port A
    a_addr = 16'h0100;
    a_wdata = 16'h1234;
    a_we = 1;
    b_addr = 0;
    @(posedge clk);
    #1;
    a_we   = 0;

    // read back on both ports (synchronous: valid after next edge)
    b_addr = 16'h0100;
    @(posedge clk);
    #1;
    check(a_rdata, 16'h1234, "ram port a");
    check(b_rdata, 16'h1234, "ram port b");
    if (errors == 0) $display("PASS ram a=%h b=%h", a_rdata, b_rdata);
    $finish;
  end

  initial begin  // watchdog: never hang forever
    #100000;
    $display("FAIL timeout");
    $finish;
  end
endmodule
