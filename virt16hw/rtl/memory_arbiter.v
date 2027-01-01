// memory_arbiter - Share one memory port among independent peripherals.
//
// Requests remain valid and stable until accepted. A stalled grant is held;
// one request is outstanding at a time and its response returns to its owner.
// req_lock retains the bus for that client's next request; its final request
// must clear req_lock. Round-robin resumes after the transaction ends; a
// client that never releases its lock blocks all other clients.
module memory_arbiter #(
    parameter CLIENTS = 2
) (
    input wire clk,
    input wire rst,
    input wire [CLIENTS-1:0] req_valid,
    input wire [CLIENTS-1:0] req_write,
    input wire [CLIENTS-1:0] req_lock,
    input wire [CLIENTS*16-1:0] req_addr,
    input wire [CLIENTS*16-1:0] req_wdata,
    output reg [CLIENTS-1:0] req_ready,
    output reg [CLIENTS-1:0] resp_valid,
    output reg [CLIENTS*16-1:0] resp_rdata,
    output reg mem_valid,
    output reg mem_write,
    output reg [15:0] mem_addr,
    output reg [15:0] mem_wdata,
    input wire mem_ready,
    input wire mem_resp_valid,
    input wire [15:0] mem_rdata
);
  integer next_client, owner, chosen, candidate, i;
  reg busy, locked, transaction_locked;

  always_comb begin
    req_ready = 0;
    resp_valid = 0;
    resp_rdata = 0;
    mem_valid = 0;
    mem_write = 0;
    mem_addr = 0;
    mem_wdata = 0;
    chosen = -1;
    candidate = 0;

    if (!rst && !busy) begin
      if (locked || transaction_locked) chosen = owner;
      else
        for (i = 0; i < CLIENTS; i = i + 1) begin
          candidate = next_client + i;
          if (candidate >= CLIENTS) candidate = candidate - CLIENTS;
          if (chosen == -1 && req_valid[candidate]) chosen = candidate;
        end
      if (chosen != -1) begin
        mem_valid = req_valid[chosen];
        mem_write = req_write[chosen];
        mem_addr = req_addr[chosen*16+:16];
        mem_wdata = req_wdata[chosen*16+:16];
        req_ready[chosen] = mem_ready;
      end
    end
    if (!rst && busy && mem_resp_valid) begin
      resp_valid[owner] = 1'b1;
      resp_rdata[owner*16+:16] = mem_rdata;
    end
  end

  always @(posedge clk) begin
    if (rst) begin
      busy <= 1'b0;
      locked <= 1'b0;
      transaction_locked <= 1'b0;
      next_client <= 0;
      owner <= 0;
    end else if (!busy && mem_valid && mem_ready) begin
      busy <= 1'b1;
      locked <= 1'b0;
      transaction_locked <= req_lock[chosen];
      owner <= chosen;
      next_client <= chosen == CLIENTS - 1 ? 0 : chosen + 1;
    end else if (!busy && mem_valid && !mem_ready) begin
      locked <= 1'b1;
      owner  <= chosen;
    end else if (busy && mem_resp_valid) begin
      busy <= 1'b0;
    end
  end
endmodule
