// cpu - Multi-cycle Virt16 CPU.
//
// Fetches two 16-bit words through a synchronous read bus, then decodes and
// executes the instruction. LOAD immediate, register arithmetic, logic,
// comparisons and branches are implemented. HLT and unimplemented opcodes
// halt with PC unchanged. Synchronous reset clears registers and flags.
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

  /// Program Counter Register
  reg [15:0] pc;

  /// State Register
  reg [ 1:0] state;

  /// Flags
  reg        zero_flag;
  reg        carry_flag;
  reg        equal_flag;
  reg        greater_flag;
  reg        less_flag;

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
      .raddr1((opcode == OP_INC || opcode == OP_DEC || opcode == OP_CMP) ? x : y),
      .raddr2((opcode == OP_CMP) ? y : z),
      .rdata1(rdata1),
      .rdata2(rdata2),
      .waddr(x),
      .wdata(reg_wdata),
      .we(reg_we)
  );

  /// ALU operation codes are defined by alu.v.
  wire [15:0] alu_result;
  wire alu_zero, alu_carry, alu_overflow;
  reg [3:0] alu_op;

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
  end

  alu alu_inst (
      .a(rdata1),
      .b(rdata2),
      .op(alu_op),
      .result(alu_result),
      .zero(alu_zero),
      .carry(alu_carry),
      .overflow(alu_overflow)
  );

  /// Combinational control: bus address and regfile write
  always_comb begin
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
        OP_MOV: begin
          reg_we = 1'b1;
          reg_wdata = rdata1;
        end
        OP_INC, OP_DEC, OP_ADD, OP_SUB, OP_AND, OP_OR, OP_XOR, OP_NOT, OP_SHL, OP_SHR: begin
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

  reg branch_taken;
  reg is_halt;

  always_comb begin
    branch_taken = 1'b0;
    case (opcode)
      OP_JMP:  branch_taken = 1'b1;
      OP_JZ:   branch_taken = zero_flag;
      OP_JE:   branch_taken = equal_flag;
      OP_JNE:  branch_taken = !equal_flag;
      OP_JG:   branch_taken = greater_flag;
      OP_JL:   branch_taken = less_flag;
      OP_JC:   branch_taken = carry_flag;
      default: branch_taken = 1'b0;
    endcase

    case (opcode)
      OP_LOAD_IMM, OP_MOV, OP_INC, OP_DEC, OP_ADD, OP_SUB,
      OP_AND, OP_OR, OP_XOR, OP_NOT, OP_SHL, OP_SHR, OP_CMP,
      OP_JMP, OP_JZ, OP_JE, OP_JNE, OP_JG, OP_JL, OP_JC:
      is_halt = 1'b0;
      default: is_halt = 1'b1;
    endcase
  end

  wire [15:0] next_pc = branch_taken ? imm : pc + 16'd2;

  /// Sequential state
  always @(posedge clk) begin
    if (rst) begin
      pc           <= 16'd0;
      state        <= FETCH0;
      zero_flag    <= 1'b0;
      carry_flag   <= 1'b0;
      equal_flag   <= 1'b0;
      greater_flag <= 1'b0;
      less_flag    <= 1'b0;
      word0        <= 16'd0;
      halted_r     <= 1'b0;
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
            if (opcode == OP_ADD || opcode == OP_SUB) begin
              zero_flag  <= alu_zero;
              carry_flag <= alu_carry;
            end else if (opcode == OP_INC || opcode == OP_DEC) begin
              zero_flag <= alu_zero;
            end else if (opcode == OP_CMP) begin
              equal_flag <= alu_zero;
              greater_flag <= !alu_carry && !alu_zero;
              less_flag <= alu_carry;
            end
          end
        end
        HALTED:  state <= HALTED;
        default: state <= FETCH0;
      endcase
    end
  end
endmodule
