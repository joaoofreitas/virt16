// soc - CPU and RAM with an external peripheral memory port.
//
// The external controller receives CPU writes (including stack writes) and
// register-addressed LOAD events. It may delay an event or reject a write;
// fetches and stack reads do not generate events. mmio_initialized holds the
// CPU in reset and mmio_run pauses it, preserving a pending RAM read. The
// controller must deassert mmio_ready while mmio_run is low.
//
// Port B accepts mem_valid && mem_ready and returns a one-cycle response for
// every request, including writes. Requests must stay stable until accepted;
// responses cannot be stalled and write-response data is unspecified.
// Conflicting CPU accesses take priority.
// Peripheral arbitration is external.
module soc #(
    parameter ROM_FILE = "sim/roms/instructions.hex"
) (
    input wire clk,
    input wire rst,
    output wire halted,
    output wire [15:0] dbg_pc,

    input wire mmio_initialized,
    input wire mmio_run,
    output wire mmio_valid,
    output wire mmio_write,
    output wire [15:0] mmio_addr,
    output wire [15:0] mmio_wdata,
    input wire mmio_ready,
    input wire mmio_write_allowed,

    input wire mem_valid,
    input wire mem_write,
    input wire [15:0] mem_addr,
    input wire [15:0] mem_wdata,
    output wire mem_ready,
    output reg mem_resp_valid,
    output wire [15:0] mem_rdata
);
  wire [15:0] bus_addr, bus_wdata, bus_rdata;
  wire bus_we, bus_read, bus_load;
  wire unused_interrupt_enabled;
  wire cpu_reset = rst || !mmio_initialized;
  wire cpu_stall = !mmio_run || (mmio_valid && !mmio_ready);
  wire cpu_write = !cpu_reset && !cpu_stall && bus_we && (!mmio_valid || mmio_write_allowed);
  wire cpu_access = !cpu_reset && !cpu_stall && (bus_read || cpu_write);
  wire conflict = cpu_access && mem_valid && bus_addr == mem_addr && (cpu_write || mem_write);

  assign mmio_valid = !cpu_reset && (bus_we || bus_load);
  assign mmio_write = bus_we;
  assign mmio_addr  = bus_addr;
  assign mmio_wdata = bus_wdata;
  assign mem_ready  = !rst && !mem_resp_valid && !conflict;

  cpu cpu_inst (
      .clk(clk),
      .rst(cpu_reset),
      .stall(cpu_stall),
      .bus_addr(bus_addr),
      .bus_wdata(bus_wdata),
      .bus_we(bus_we),
      .bus_read(bus_read),
      .bus_load(bus_load),
      .bus_rdata(bus_rdata),
      .halted(halted),
      .interrupt_enabled(unused_interrupt_enabled),
      .dbg_pc(dbg_pc)
  );

  ram #(
      .ROM_FILE(ROM_FILE)
  ) ram_inst (
      .clk(clk),
      .a_en(cpu_access),
      .a_addr(bus_addr),
      .a_wdata(bus_wdata),
      .a_we(cpu_write),
      .a_rdata(bus_rdata),
      .b_en(mem_valid && mem_ready),
      .b_addr(mem_addr),
      .b_wdata(mem_wdata),
      .b_we(mem_write),
      .b_rdata(mem_rdata)
  );

  always @(posedge clk) begin
    if (rst) mem_resp_valid <= 1'b0;
    else mem_resp_valid <= mem_valid && mem_ready;
  end
endmodule
