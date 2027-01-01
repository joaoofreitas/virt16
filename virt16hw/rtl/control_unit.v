// cpu_control - Instruction control and sequencing for the Virt16 CPU.
//
// Fetches two instruction words, selects datapath operations, and advances
// the PC on completion. Loads, pops and returns wait for synchronous reads.
module control_unit (
    input wire clk,
    input wire rst,
    input wire stall,
    input wire [4:0] opcode,
    input wire zero_flag,
    input wire carry_flag,
    input wire equal_flag,
    input wire greater_flag,
    input wire less_flag,
    output wire fetch_first,
    output wire latch_word,
    output wire data_access,
    output wire bus_read,
    output wire bus_load,
    output wire load_result,
    output wire bus_we,
    output wire stack_push,
    output wire stack_pop,
    output wire stack_call,
    output wire pop_result,
    output wire return_result,
    output wire enable_interrupts,
    output wire disable_interrupts,
    output wire read_x,
    output wire read_y,
    output reg [3:0] alu_op,
    output reg reg_we,
    output reg [1:0] reg_source,
    output wire update_zero,
    output wire update_carry,
    output wire update_compare,
    output reg branch_taken,
    output wire update_pc,
    output wire halted
);
  localparam [2:0] FETCH0 = 3'd0, FETCH1 = 3'd1, EXECUTE = 3'd2, LOAD_RESULT = 3'd3, HALTED = 3'd4;
  localparam [4:0]
      OP_LOAD_IMM  = 5'h00, OP_LOAD_ADDR = 5'h01, OP_STORE_ADDR = 5'h02,
      OP_MOV       = 5'h03, OP_INC       = 5'h04, OP_DEC        = 5'h05,
      OP_ADD       = 5'h06, OP_SUB       = 5'h07, OP_AND        = 5'h08,
      OP_OR        = 5'h09, OP_XOR       = 5'h0A, OP_NOT        = 5'h0B,
      OP_SHL       = 5'h0C, OP_SHR       = 5'h0D, OP_CMP        = 5'h0E,
      OP_JMP       = 5'h0F, OP_JZ        = 5'h10, OP_JE         = 5'h11,
      OP_JNE       = 5'h12, OP_JG        = 5'h13, OP_JL         = 5'h14,
      OP_CALL      = 5'h15, OP_RET       = 5'h16, OP_PUSH       = 5'h17,
      OP_POP       = 5'h18, OP_HLT       = 5'h19, OP_NOP        = 5'h1A,
      OP_JC        = 5'h1B, OP_EI        = 5'h1C, OP_DI         = 5'h1D,
      OP_RETI      = 5'h1E, OP_MATHXT    = 5'h1F;

  reg [2:0] state;
  reg is_halt;
  wire executing = state == EXECUTE;

  assign fetch_first = state == FETCH0;
  assign latch_word = state == FETCH1;
  assign stack_push = executing && (opcode == OP_PUSH || opcode == OP_CALL);
  assign stack_pop = executing && (opcode == OP_POP || opcode == OP_RET || opcode == OP_RETI);
  assign stack_call = opcode == OP_CALL;
  assign data_access = (executing && (opcode == OP_LOAD_ADDR || opcode == OP_STORE_ADDR)) ||
                       stack_push || stack_pop;
  assign bus_load = executing && opcode == OP_LOAD_ADDR;
  assign bus_read = state == FETCH0 || state == FETCH1 || bus_load || stack_pop;
  assign load_result = state == LOAD_RESULT;
  assign pop_result = load_result && opcode == OP_POP;
  assign return_result = load_result && (opcode == OP_RET || opcode == OP_RETI);
  assign enable_interrupts = (executing && opcode == OP_EI) || (load_result && opcode == OP_RETI);
  assign disable_interrupts = executing && opcode == OP_DI;
  assign bus_we = ((executing && opcode == OP_STORE_ADDR) || stack_push) && !rst;
  assign read_x = opcode == OP_INC || opcode == OP_DEC ||
                  opcode == OP_CMP || opcode == OP_STORE_ADDR;
  assign read_y = opcode == OP_CMP || opcode == OP_STORE_ADDR;
  assign update_zero = executing && (opcode == OP_INC || opcode == OP_DEC ||
                                      opcode == OP_ADD || opcode == OP_SUB);
  assign update_carry = executing && (opcode == OP_ADD || opcode == OP_SUB);
  assign update_compare = executing && opcode == OP_CMP;
  assign update_pc = (executing && !is_halt && opcode != OP_LOAD_ADDR && !stack_pop) || load_result;
  assign halted = state == HALTED;

  always_comb begin
    case (opcode)
      OP_SUB:  alu_op = 4'd1;
      OP_AND:  alu_op = 4'd2;
      OP_OR:   alu_op = 4'd3;
      OP_XOR:  alu_op = 4'd4;
      OP_NOT:  alu_op = 4'd5;
      OP_SHL:  alu_op = 4'd6;
      OP_SHR:  alu_op = 4'd7;
      OP_CMP:  alu_op = 4'd8;
      OP_INC:  alu_op = 4'd9;
      OP_DEC:  alu_op = 4'd10;
      default: alu_op = 4'd0;
    endcase

    reg_we = 1'b0;
    reg_source = 2'd0;
    if (load_result) begin
      reg_we = !return_result;
      reg_source = 2'd3;
    end else if (stack_push || stack_pop) begin
      reg_we = 1'b1;
    end else if (executing) begin
      case (opcode)
        OP_LOAD_IMM: reg_we = 1'b1;
        OP_MOV: begin
          reg_we = 1'b1;
          reg_source = 2'd1;
        end
        OP_INC, OP_DEC, OP_ADD, OP_SUB, OP_AND, OP_OR, OP_XOR, OP_NOT, OP_SHL, OP_SHR: begin
          reg_we = 1'b1;
          reg_source = 2'd2;
        end
        default: reg_we = 1'b0;
      endcase
    end

    case (opcode)
      OP_JMP, OP_CALL: branch_taken = 1'b1;
      OP_JZ: branch_taken = zero_flag;
      OP_JE: branch_taken = equal_flag;
      OP_JNE: branch_taken = !equal_flag;
      OP_JG: branch_taken = greater_flag;
      OP_JL: branch_taken = less_flag;
      OP_JC: branch_taken = carry_flag;
      default: branch_taken = 1'b0;
    endcase

    case (opcode)
      OP_LOAD_IMM, OP_LOAD_ADDR, OP_STORE_ADDR, OP_MOV, OP_INC, OP_DEC,
      OP_ADD, OP_SUB, OP_AND, OP_OR, OP_XOR, OP_NOT, OP_SHL, OP_SHR,
      OP_CMP, OP_JMP, OP_JZ, OP_JE, OP_JNE, OP_JG, OP_JL, OP_JC,
      OP_CALL, OP_RET, OP_PUSH, OP_POP, OP_NOP, OP_EI, OP_DI, OP_RETI:
      is_halt = 1'b0;
      OP_HLT, OP_MATHXT: is_halt = 1'b1;
      default: is_halt = 1'b1;
    endcase
  end

  always @(posedge clk) begin
    if (rst) state <= FETCH0;
    else if (!stall) begin
      case (state)
        FETCH0: state <= FETCH1;
        FETCH1: state <= EXECUTE;
        EXECUTE: begin
          if (is_halt) state <= HALTED;
          else if (opcode == OP_LOAD_ADDR || stack_pop) state <= LOAD_RESULT;
          else state <= FETCH0;
        end
        LOAD_RESULT: state <= FETCH0;
        HALTED: state <= HALTED;
        default: state <= FETCH0;
      endcase
    end
  end
endmodule
