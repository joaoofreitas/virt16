RTL := $(wildcard rtl/*.v)

sim-%:
	iverilog -g2012 -o build/$*_tb.vvp $(RTL) sim/$*_tb.v
	vvp build/$*_tb.vvp

test: sim-ram sim-regfile sim-alu sim-cpu sim-soc
lint:
	verilator --lint-only -Wall $(RTL) --top-module soc
wave-%:
	gtkwave build/$*_tb.vcd &
synth-gowin:
	yosys -p 'read_verilog $(RTL); synth_gowin -top soc; stat'
synth-xilinx:
	yosys -p 'read_verilog $(RTL); synth_xilinx -top soc; stat'
