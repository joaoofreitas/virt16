// mmio - Virt16 memory-mapped device behavior, outside the SoC.
//
// Registers are stored in RAM. The controller initializes them before releasing
// the CPU, observes CPU writes and LOADs, and uses the peripheral memory port
// for input updates. Input and LOAD side effects pause the CPU until their RAM
// updates complete. Status updates require an arbiter that honors mem_lock.
// Each UART TX write produces a byte event, not serial output.
module mmio (
    input wire clk,
    input wire rst,

    input wire event_valid,
    input wire event_write,
    input wire [15:0] event_addr,
    input wire [15:0] event_wdata,
    output wire event_ready,
    output wire event_write_allowed,
    output reg initialized,
    output wire run,

    input wire input_valid,
    input wire [15:0] input_data,
    output wire input_ready,
    output reg input_pending,
    output reg uart_tx_valid,
    output reg [7:0] uart_tx_data,

    output reg mem_valid,
    output reg mem_write,
    output reg mem_lock,
    output reg [15:0] mem_addr,
    output reg [15:0] mem_wdata,
    input wire mem_ready,
    input wire mem_resp_valid,
    input wire [15:0] mem_rdata
);
  localparam [3:0]
      INIT_REQ = 0, INIT_WAIT = 1, IDLE = 2,
      INPUT_REQ = 3, INPUT_WAIT = 4,
      STATUS_READ_REQ = 5, STATUS_READ_WAIT = 6,
      STATUS_WRITE_REQ = 7, STATUS_WRITE_WAIT = 8, LOAD_DONE = 9;

  localparam [15:0] IO_IN_DATA = 16'hff05, IO_IN_STATUS = 16'hff06,
                    IO_UART_TX = 16'hff07, IO_UART_STATUS = 16'hff08;

  reg [3:0] state, init_index;
  reg input_operation;
  reg [15:0] saved_input, status_value;
  reg  [15:0] init_value;
  wire [ 7:0] unused_event_wdata = event_wdata[15:8];

  assign event_ready = !rst && initialized &&
                       ((state == IDLE && !(event_valid && !event_write &&
                                             event_addr == IO_IN_DATA)) ||
                        state == LOAD_DONE);
  assign event_write_allowed = event_addr != IO_UART_STATUS;
  assign run = initialized && (state == IDLE || !input_operation);
  assign input_ready = !rst && initialized && state == IDLE && !event_valid;

  always_comb begin
    case (init_index)
      0: init_value = 16'h3000;
      8: init_value = 16'h0001;
      9: init_value = 16'h2900;
      10: init_value = 16'h3100;
      default: init_value = 16'd0;
    endcase

    mem_valid = 1'b0;
    mem_write = 1'b0;
    mem_lock  = 1'b0;
    mem_addr  = 16'd0;
    mem_wdata = 16'd0;
    if (!rst) begin
      case (state)
        INIT_REQ: begin
          mem_valid = 1'b1;
          mem_write = 1'b1;
          mem_addr  = 16'hff00 + {12'd0, init_index};
          mem_wdata = init_value;
        end
        INPUT_REQ: begin
          mem_valid = 1'b1;
          mem_write = 1'b1;
          mem_lock  = 1'b1;
          mem_addr  = IO_IN_DATA;
          mem_wdata = saved_input;
        end
        STATUS_READ_REQ: begin
          mem_valid = 1'b1;
          mem_lock  = 1'b1;
          mem_addr  = IO_IN_STATUS;
        end
        STATUS_WRITE_REQ: begin
          mem_valid = 1'b1;
          mem_write = 1'b1;
          mem_addr  = IO_IN_STATUS;
          mem_wdata = status_value;
        end
        default: begin
        end
      endcase
    end
  end

  always @(posedge clk) begin
    if (rst) begin
      state <= INIT_REQ;
      init_index <= 0;
      initialized <= 1'b0;
      input_operation <= 1'b0;
      saved_input <= 0;
      status_value <= 0;
      input_pending <= 1'b0;
      uart_tx_valid <= 1'b0;
      uart_tx_data <= 0;
    end else begin
      uart_tx_valid <= 1'b0;
      case (state)
        INIT_REQ: if (mem_ready) state <= INIT_WAIT;
        INIT_WAIT:
        if (mem_resp_valid) begin
          if (init_index == 10) begin
            initialized <= 1'b1;
            state <= IDLE;
          end else begin
            init_index <= init_index + 1'b1;
            state <= INIT_REQ;
          end
        end
        IDLE: begin
          if (event_valid && !event_write && event_addr == IO_IN_DATA) begin
            input_operation <= 1'b0;
            state <= STATUS_READ_REQ;
          end else if (event_valid && event_ready && event_write && event_addr == IO_UART_TX) begin
            uart_tx_valid <= 1'b1;
            uart_tx_data  <= event_wdata[7:0];
          end else if (input_valid && input_ready) begin
            saved_input <= input_data;
            input_operation <= 1'b1;
            input_pending <= 1'b1;
            state <= INPUT_REQ;
          end
        end
        INPUT_REQ: if (mem_ready) state <= INPUT_WAIT;
        INPUT_WAIT: if (mem_resp_valid) state <= STATUS_READ_REQ;
        STATUS_READ_REQ: if (mem_ready) state <= STATUS_READ_WAIT;
        STATUS_READ_WAIT:
        if (mem_resp_valid) begin
          status_value <= input_operation ? (mem_rdata | 16'd1) : (mem_rdata & 16'hfffe);
          state <= STATUS_WRITE_REQ;
        end
        STATUS_WRITE_REQ: if (mem_ready) state <= STATUS_WRITE_WAIT;
        STATUS_WRITE_WAIT:
        if (mem_resp_valid) begin
          if (input_operation) state <= IDLE;
          else state <= LOAD_DONE;
        end
        LOAD_DONE:
        if (event_valid && event_ready) begin
          input_pending <= 1'b0;
          state <= IDLE;
        end
        default: state <= INIT_REQ;
      endcase
    end
  end
endmodule
