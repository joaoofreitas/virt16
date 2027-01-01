RTL := $(wildcard rtl/*.v)

.PHONY: diagram-cpu

sim-%:
	iverilog -g2012 -o build/$*_tb.vvp $(RTL) sim/$*_tb.v
	vvp build/$*_tb.vvp

test: sim-ram sim-regfile sim-alu sim-cpu sim-soc
lint:
	verilator --lint-only -Wall $(RTL) --top-module soc
diagram-cpu:
	mkdir -p build
	yosys -p 'read_verilog -sv rtl/cpu.v rtl/decoder.v rtl/regfile.v rtl/alu.v; hierarchy -top cpu; proc; opt; show -format svg -viewer none -prefix build/cpu cpu'
	open build/cpu.svg
wave-%:
	gtkwave build/$*_tb.vcd &
synth-gowin:
	yosys -p 'read_verilog $(RTL); synth_gowin -top soc; stat'
synth-xilinx:
	yosys -p 'read_verilog $(RTL); synth_xilinx -top soc; stat'
