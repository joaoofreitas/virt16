RTL := $(wildcard rtl/*.v)

.PHONY: diagram-cpu

sim-%:
	mkdir -p build
	iverilog -g2012 -o build/$*_tb.vvp $(RTL) sim/$*_tb.v
	vvp build/$*_tb.vvp

test: sim-ram sim-regfile sim-alu sim-cpu sim-memory_arbiter sim-mmio sim-soc

# Rebuild a ROM after editing its source:
# ../tools/bin/virt16as sim/roms/src/NAME.asm -o build/NAME.bin
# python3 tools/bin2hex.py build/NAME.bin sim/roms/NAME.hex

sim-cpu: sim/roms/cpu_basic.hex sim/roms/cpu_odd.hex sim/roms/cpu_unsupported.hex \
	sim/roms/cpu_logic.hex sim/roms/cpu_memory.hex sim/roms/cpu_stack.hex

sim-soc: sim/roms/soc_memory.hex sim/roms/soc_stack.hex sim/roms/soc_mmio.hex

lint:
	verilator --lint-only -Wall $(RTL) --top-module soc

diagram-cpu:
	mkdir -p build
	yosys -p 'read_verilog -sv rtl/cpu.v rtl/control_unit.v rtl/decoder.v rtl/regfile.v rtl/alu.v; hierarchy -top cpu; proc; opt; show -format svg -viewer none -prefix build/cpu cpu'
	open build/cpu.svg

wave-%:
	gtkwave build/$*_tb.vcd &

synth-gowin:
	yosys -p 'read_verilog -sv $(RTL); synth_gowin -top soc; stat'

synth-xilinx:
	yosys -p 'read_verilog -sv $(RTL); synth_xilinx -top soc; stat'
