// ram_tb - Check synchronous RAM writes and reads on both ports.
//
// Writes a word through port A, then reads it from both ports on the next
// clock edge. A successful run prints PASS ram; failures and timeouts are fatal.
`timescale 1ns / 1ps

module ram_tb;
  reg clk = 0;
  always #5 clk = ~clk;  // 100 MHz clock

  reg [15:0] a_addr, a_wdata, b_addr, b_wdata;
  reg a_en, a_we, b_en, b_we;
  wire [15:0] a_rdata, b_rdata;

  ram dut (
      .clk(clk),
      .a_en(a_en),
      .a_addr(a_addr),
      .a_wdata(a_wdata),
      .a_we(a_we),
      .a_rdata(a_rdata),
      .b_en(b_en),
      .b_addr(b_addr),
      .b_wdata(b_wdata),
      .b_we(b_we),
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
    a_en = 1;
    a_we = 1;
    b_en = 1;
    b_we = 0;
    b_wdata = 0;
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

    // Port B holds its previous read output during a write.
    @(negedge clk);
    a_en = 0;
    b_addr = 16'h0101;
    b_wdata = 16'h5555;
    b_we = 1;
    @(posedge clk);
    @(negedge clk);
    b_we = 0;
    @(posedge clk);
    #1;
    check_word(b_rdata, 16'h5555, "port b previous read");
    @(negedge clk);
    b_addr = 16'h0100;
    b_wdata = 16'hbeef;
    b_we = 1;
    @(posedge clk);
    #1;
    check_word(b_rdata, 16'h5555, "port b holds output during write");
    @(negedge clk);
    b_we = 0;
    a_en = 1;
    @(posedge clk);
    #1;
    check_word(a_rdata, 16'hbeef, "port b write on port a");
    check_word(b_rdata, 16'hbeef, "port b write on port b");
    $display("PASS ram");
    $finish;
  end

  initial begin
    #100000;
    $fatal(1, "FAIL ram timeout");
  end
endmodule
