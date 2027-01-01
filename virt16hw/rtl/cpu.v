// cpu - Multi-cycle Virt16 CPU.
//
// The control unit sequences instruction fetch, execution and synchronous
// data reads. The CPU holds the PC and flags and connects the decoder,
// register file and ALU to the shared instruction/data bus.
// Stores write in EXECUTE; loads hold their address through the next cycle
// while the synchronous read result is written back.
module cpu (
    input  wire        clk,
    input  wire        rst,
    output reg  [15:0] bus_addr,
    output wire [15:0] bus_wdata,
    output wire        bus_we,
    input  wire [15:0] bus_rdata,
    output wire        halted,
    output wire [15:0] dbg_pc
);
  reg [15:0] pc;
  reg [15:0] word0;
  reg [15:0] data_addr;
  reg zero_flag, carry_flag, equal_flag, greater_flag, less_flag;
  assign dbg_pc = pc;

  // The register fields and opcode are all in the latched first word.
  wire [31:0] instr = {word0, bus_rdata};
  wire [4:0] opcode, x, y, z;
  wire [15:0] imm;
  wire [11:0] unused_op_mathxt;

  decoder decoder_inst (
      .instruction(instr),
      .opcode(opcode),
      .x(x),
      .y(y),
      .z(z),
      .imm(imm),
      .op_mathxt(unused_op_mathxt)
  );

  wire fetch_first, latch_word, data_access, load_result;
  wire read_x, read_y, reg_we;
  wire update_zero, update_carry, update_compare, update_pc, branch_taken;
  wire [3:0] alu_op;
  wire [1:0] reg_source;

  control_unit control (
      .clk(clk),
      .rst(rst),
      .opcode(opcode),
      .zero_flag(zero_flag),
      .carry_flag(carry_flag),
      .equal_flag(equal_flag),
      .greater_flag(greater_flag),
      .less_flag(less_flag),
      .fetch_first(fetch_first),
      .latch_word(latch_word),
      .data_access(data_access),
      .load_result(load_result),
      .bus_we(bus_we),
      .read_x(read_x),
      .read_y(read_y),
      .alu_op(alu_op),
      .reg_we(reg_we),
      .reg_source(reg_source),
      .update_zero(update_zero),
      .update_carry(update_carry),
      .update_compare(update_compare),
      .branch_taken(branch_taken),
      .update_pc(update_pc),
      .halted(halted)
  );

  wire [15:0] rdata1, rdata2;
  reg [15:0] reg_wdata;

  regfile regs (
      .clk(clk),
      .rst(rst),
      .raddr1(read_x ? x : y),
      .raddr2(read_y ? y : z),
      .rdata1(rdata1),
      .rdata2(rdata2),
      .waddr(x),
      .wdata(reg_wdata),
      .we(reg_we)
  );

  wire [15:0] alu_result;
  wire alu_zero, alu_carry, unused_alu_overflow;

  alu alu_inst (
      .a(rdata1),
      .b(rdata2),
      .op(alu_op),
      .result(alu_result),
      .zero(alu_zero),
      .carry(alu_carry),
      .overflow(unused_alu_overflow)
  );

  assign bus_wdata = rdata2;

  // The bus address is either the PC, a register value, or a data address.
  //
  always_comb begin
    if (fetch_first) bus_addr = pc;
    else if (data_access) bus_addr = rdata1;
    else if (load_result) bus_addr = data_addr;
    else bus_addr = pc + 16'd1;

    // Writeback sources: immediate, register, ALU, or memory.
    case (reg_source)
      2'd1: reg_wdata = rdata1;
      2'd2: reg_wdata = alu_result;
      2'd3: reg_wdata = bus_rdata;
      default: reg_wdata = imm;
    endcase
  end

  always @(posedge clk) begin
    if (rst) begin
      pc           <= 16'd0;
      word0        <= 16'd0;
      data_addr    <= 16'd0;
      zero_flag    <= 1'b0;
      carry_flag   <= 1'b0;
      equal_flag   <= 1'b0;
      greater_flag <= 1'b0;
      less_flag    <= 1'b0;
    end else begin
      if (latch_word) word0 <= bus_rdata;
      if (data_access) data_addr <= rdata1;
      if (update_pc) pc <= branch_taken ? imm : pc + 16'd2;
      if (update_zero) zero_flag <= alu_zero;
      if (update_carry) carry_flag <= alu_carry;
      if (update_compare) begin
        equal_flag <= alu_zero;
        greater_flag <= !alu_carry && !alu_zero;
        less_flag <= alu_carry;
      end
    end
  end
endmodule
