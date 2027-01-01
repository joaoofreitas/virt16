// cpu - Multi-cycle Virt16 CPU.
//
// Fetches two 16-bit words through a synchronous read bus, then decodes and
// executes the instruction. LOAD immediate, ADD and JMP are implemented;
// HLT and all other opcodes halt with PC unchanged. ADD updates zero and
// carry. Synchronous reset clears PC, flags, registers and halted state.
module cpu (
    input  wire        clk,
    input  wire        rst,
    output reg  [15:0] bus_addr,
    input  wire [15:0] bus_rdata,
    output wire        halted,
    output wire [15:0] dbg_pc
);
  /// FSM states: fetch takes 2 cycles, synchronous RAM latency
  localparam [1:0] FETCH0 = 2'd0, FETCH1 = 2'd1, EXECUTE = 2'd2, HALTED = 2'd3;
  /// Milestone 5 opcodes
  localparam [4:0] OP_LOAD_IMM = 5'h00, OP_ADD = 5'h06, OP_JMP = 5'h0F, OP_HLT = 5'h19;

  /// Program Counter Register
  reg [15:0] pc;

  /// State Register
  reg [ 1:0] state;

  /// Flags
  reg        zero_flag;
  reg        carry_flag;

  /// First instruction word, latched in FETCH1
  reg [15:0] word0;
  reg        halted_r;
  assign halted = halted_r;
  assign dbg_pc = pc;

  /// Decoded instruction, valid in EXECUTE
  wire [31:0] instr = {word0, bus_rdata};
  wire [4:0] opcode, x, y, z;
  wire [15:0] imm;
  wire [11:0] op_mathxt;

  decoder decoder_inst (
      .instruction(instr),
      .opcode(opcode),
      .x(x),
      .y(y),
      .z(z),
      .imm(imm),
      .op_mathxt(op_mathxt)
  );

  /// Regfile connections
  wire [15:0] rdata1, rdata2;
  reg        reg_we;
  reg [15:0] reg_wdata;

  regfile regs (
      .clk(clk),
      .rst(rst),
      .raddr1(y),
      .raddr2(z),
      .rdata1(rdata1),
      .rdata2(rdata2),
      .waddr(x),
      .wdata(reg_wdata),
      .we(reg_we)
  );

  /// ALU connections, op 0 = add
  wire [15:0] alu_result;
  wire alu_zero, alu_carry, alu_overflow;

  alu alu_inst (
      .a(rdata1),
      .b(rdata2),
      .op(4'd0),
      .result(alu_result),
      .zero(alu_zero),
      .carry(alu_carry),
      .overflow(alu_overflow)
  );

  /// Combinational control: bus address and regfile write
  always @* begin
    case (state)
      FETCH0:  bus_addr = pc;
      default: bus_addr = pc + 16'd1;
    endcase

    reg_we    = 1'b0;
    reg_wdata = imm;
    if (state == EXECUTE) begin
      case (opcode)
        OP_LOAD_IMM: begin
          reg_we = 1'b1;
          reg_wdata = imm;
        end
        OP_ADD: begin
          reg_we = 1'b1;
          reg_wdata = alu_result;
        end
        default: begin
          reg_we = 1'b0;
          reg_wdata = imm;
        end
      endcase
    end
  end

  wire [15:0] next_pc = (opcode == OP_JMP) ? imm : pc + 16'd2;
  wire        is_halt = (opcode != OP_LOAD_IMM) && (opcode != OP_ADD) && (opcode != OP_JMP);

  /// Sequential state
  always @(posedge clk) begin
    if (rst) begin
      pc         <= 16'd0;
      state      <= FETCH0;
      zero_flag  <= 1'b0;
      carry_flag <= 1'b0;
      word0      <= 16'd0;
      halted_r   <= 1'b0;
    end else begin
      case (state)
        FETCH0:  state <= FETCH1;
        FETCH1: begin
          word0 <= bus_rdata;
          state <= EXECUTE;
        end
        EXECUTE: begin
          if (is_halt) begin
            halted_r <= 1'b1;
            state    <= HALTED;
          end else begin
            pc    <= next_pc;
            state <= FETCH0;
            if (opcode == OP_ADD) begin
              zero_flag  <= alu_zero;
              carry_flag <= alu_carry;
            end
          end
        end
        HALTED:  state <= HALTED;
        default: state <= FETCH0;
      endcase
    end
  end
endmodule
