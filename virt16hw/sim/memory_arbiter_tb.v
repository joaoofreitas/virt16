// memory_arbiter_tb - Check request selection, backpressure and responses.
//
// Three simultaneous clients share a synchronous memory. Responses must return
// to the requester, and the next round starts after the last accepted client.
`timescale 1ns / 1ps

module memory_arbiter_tb;
  reg clk = 0;
  always #5 clk = ~clk;
  reg rst = 1;
  reg [2:0] req_valid = 0, req_write = 0, req_lock = 0;
  reg [47:0] req_addr = 0, req_wdata = 0;
  wire [2:0] req_ready, resp_valid;
  wire [47:0] resp_rdata;
  wire mem_valid, mem_write;
  wire [15:0] mem_addr, mem_wdata;
  reg mem_ready = 0, mem_resp_valid = 0;
  reg [15:0] mem_rdata = 0;
  reg [15:0] memory[0:15];

  memory_arbiter #(.CLIENTS(3)) dut (
      .clk(clk), .rst(rst),
      .req_valid(req_valid), .req_write(req_write), .req_lock(req_lock),
      .req_addr(req_addr), .req_wdata(req_wdata),
      .req_ready(req_ready), .resp_valid(resp_valid), .resp_rdata(resp_rdata),
      .mem_valid(mem_valid), .mem_write(mem_write), .mem_addr(mem_addr),
      .mem_wdata(mem_wdata), .mem_ready(mem_ready),
      .mem_resp_valid(mem_resp_valid), .mem_rdata(mem_rdata)
  );

  always @(posedge clk) begin
    if (rst) mem_resp_valid <= 0;
    else begin
      mem_resp_valid <= mem_valid && mem_ready;
      if (mem_valid && mem_ready) begin
        if (mem_write) memory[mem_addr[3:0]] <= mem_wdata;
        else mem_rdata <= memory[mem_addr[3:0]];
      end
    end
  end

  task automatic check_bits(input [2:0] got, input [2:0] want, input [255:0] name);
    if (got !== want) $fatal(1, "FAIL %0s: got=%b want=%b", name, got, want);
    else $display("PASS %0s", name);
  endtask

  task automatic accept_read(input integer client, input [15:0] value);
    reg [2:0] selected;
    begin
      selected = 3'b001 << client;
      #1;
      check_bits(req_ready, selected, "selected request");
      @(posedge clk);
      #1;
      check_bits(resp_valid, selected, "response owner");
      if (resp_rdata[client*16+:16] !== value) $fatal(1, "FAIL response data");
      @(negedge clk);
      req_valid[client] = 0;
      @(posedge clk);
      #1;
    end
  endtask

  initial begin
    $dumpfile("build/memory_arbiter_tb.vcd");
    $dumpvars(0, memory_arbiter_tb);
    memory[1] = 16'h1111;
    memory[2] = 16'h2222;
    memory[3] = 16'h3333;
    req_addr = {16'd3, 16'd2, 16'd1};

    // A grant remains stable when another client arrives during backpressure.
    repeat (2) @(posedge clk);
    @(negedge clk);
    rst = 0;
    req_valid = 3'b010;
    #1;
    if (!mem_valid || mem_addr !== 16'd2) $fatal(1, "FAIL initial stalled request");
    @(posedge clk);
    @(negedge clk);
    req_valid = 3'b011;
    #1;
    if (!mem_valid || mem_addr !== 16'd2) $fatal(1, "FAIL stalled grant changed");
    mem_ready = 1;
    accept_read(1, 16'h2222);

    // Reset and hold all three requests while memory is unavailable.
    @(negedge clk);
    rst = 1;
    req_valid = 0;
    mem_ready = 0;
    @(posedge clk);
    @(negedge clk);
    rst = 0;
    req_valid = 3'b111;
    #1;
    check_bits(req_ready, 3'b000, "backpressure");
    if (!mem_valid || mem_addr !== 16'd1) $fatal(1, "FAIL held request");
    mem_ready = 1;

    // Round-robin grants each client and routes its response.
    accept_read(0, 16'h1111);
    accept_read(1, 16'h2222);
    accept_read(2, 16'h3333);

    // A write reaches memory and returns to its owner.
    @(negedge clk);
    req_valid = 3'b010;
    req_write = 3'b010;
    req_wdata[31:16] = 16'hbeef;
    #1;
    check_bits(req_ready, 3'b010, "write request");
    @(posedge clk);
    #1;
    check_bits(resp_valid, 3'b010, "write response owner");
    if (memory[2] !== 16'hbeef) $fatal(1, "FAIL peripheral write");

    // A locked sequence excludes other clients until its final request.
    @(negedge clk);
    req_valid = 3'b001;
    req_write = 0;
    req_lock = 3'b001;
    @(posedge clk);
    #1;
    check_bits(req_ready, 3'b001, "locked first request");
    @(posedge clk);
    #1;
    check_bits(resp_valid, 3'b001, "locked first response");
    @(negedge clk);
    req_valid = 3'b110;
    req_lock = 0;
    @(posedge clk);
    #1;
    if (mem_valid || (req_ready & req_valid) != 0) $fatal(1, "FAIL lock not held");
    @(negedge clk);
    req_valid = 3'b111;
    #1;
    check_bits(req_ready, 3'b001, "locked final request");
    @(posedge clk);
    #1;
    check_bits(resp_valid, 3'b001, "locked final response");
    @(negedge clk);
    req_valid = 3'b110;
    @(posedge clk);
    #1;
    check_bits(req_ready, 3'b010, "lock released");

    $display("PASS memory_arbiter");
    $finish;
  end

  initial begin
    #10000;
    $fatal(1, "FAIL memory_arbiter timeout");
  end
endmodule
