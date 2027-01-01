// soc - Connect the CPU to synchronous RAM and memory-mapped registers.
//
// Addresses FF00-FF0A select MMIO storage; all other addresses select RAM.
// Peripheral behavior and MMIO read side effects are added in milestone 7.
module soc #(
    parameter ROM_FILE = "sim/roms/instructions.hex"
) (
    input wire clk,
    input wire rst,
    output wire halted,
    output wire [15:0] dbg_pc
);
  wire [15:0] bus_addr, bus_wdata, bus_rdata;
  wire bus_we;
  wire unused_interrupt_enabled;
  wire [15:0] ram_rdata;
  wire [15:0] unused_ram_b_rdata;
  wire mmio_hit = bus_addr[15:8] == 8'hff && bus_addr[7:0] <= 8'h0a;
  reg mmio_selected;
  reg [15:0] mmio_rdata;
  reg [15:0] io_regs[0:10];
  integer i;

  cpu cpu_inst (
      .clk(clk),
      .rst(rst),
      .bus_addr(bus_addr),
      .bus_wdata(bus_wdata),
      .bus_we(bus_we),
      .bus_rdata(bus_rdata),
      .halted(halted),
      .interrupt_enabled(unused_interrupt_enabled),
      .dbg_pc(dbg_pc)
  );

  ram #(
      .ROM_FILE(ROM_FILE)
  ) ram_inst (
      .clk(clk),
      .a_addr(bus_addr),
      .a_wdata(bus_wdata),
      .a_we(bus_we && !mmio_hit),
      .a_rdata(ram_rdata),
      .b_addr(16'd0),
      .b_rdata(unused_ram_b_rdata)
  );

  assign bus_rdata = mmio_selected ? mmio_rdata : ram_rdata;

  always @(posedge clk) begin
    mmio_selected <= mmio_hit;
    if (mmio_hit) mmio_rdata <= io_regs[bus_addr[3:0]];

    if (rst) begin
      for (i = 0; i < 11; i = i + 1) io_regs[i] <= 16'd0;
      io_regs[0]  <= 16'h3000;
      io_regs[8]  <= 16'h0001;
      io_regs[9]  <= 16'h2900;
      io_regs[10] <= 16'h3100;
    end else if (bus_we && mmio_hit && bus_addr != 16'hff08) begin
      io_regs[bus_addr[3:0]] <= bus_wdata;
    end
  end
endmodule
