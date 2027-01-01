// ram_tb - Check synchronous RAM writes and reads on both ports.
//
// Writes a word through port A, then reads it from both ports on the next
// clock edge. A successful run prints PASS ram; failures and timeouts are fatal.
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

  task automatic check_word(input [15:0] got, input [15:0] want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%h want=%h", name, got, want);
    else $display("PASS %0s got=%h want=%h", name, got, want);
  endtask

  initial begin
    $dumpfile("build/ram_tb.vcd");
    $dumpvars(0, ram_tb);

    // Write 0x1234 to address 0x0100 on port A.
    a_addr = 16'h0100;
    a_wdata = 16'h1234;
    a_we = 1;
    b_addr = 0;
    @(posedge clk);
    #1;
    a_we   = 0;

    // Read the word on both ports after the next clock edge.
    b_addr = 16'h0100;
    @(posedge clk);
    #1;
    check_word(a_rdata, 16'h1234, "ram port a");
    check_word(b_rdata, 16'h1234, "ram port b");
    $display("PASS ram");
    $finish;
  end

  initial begin
    #100000;
    $fatal(1, "FAIL ram timeout");
  end
endmodule
