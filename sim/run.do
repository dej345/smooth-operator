# run.do - ModelSim simulation script for picoRISC

quit -sim

if {[file exists work]} { vdel -all -lib work }
vlib work
vmap work work

# Copy hex files into sim working directory so $readmemh can find them
file copy -force ../prog/prog.hex prog.hex
file copy -force ../prog/wave.hex wave.hex

# Compile RTL - core
vlog -sv +define+MODEL_SIM ../rtl/core/alucodes.sv
vlog -sv +define+MODEL_SIM ../rtl/core/opcodes.sv
vlog -sv +define+MODEL_SIM ../rtl/core/alu.sv
vlog -sv +define+MODEL_SIM ../rtl/core/pc.sv
vlog -sv +define+MODEL_SIM ../rtl/core/prog.sv
vlog -sv +define+MODEL_SIM ../rtl/core/regs.sv
vlog -sv +define+MODEL_SIM ../rtl/core/rom.sv
vlog -sv +define+MODEL_SIM ../rtl/core/multiplier.sv
vlog -sv +define+MODEL_SIM ../rtl/core/decoder.sv

# Compile RTL - top
vlog -sv +define+MODEL_SIM ../rtl/top/cpu.sv
vlog -sv +define+MODEL_SIM ../rtl/top/picoMIPS.sv
vlog -sv +define+MODEL_SIM ../rtl/top/counter.sv
vlog -sv +define+MODEL_SIM ../rtl/top/picoMIPS4test.sv
vlog -sv +define+MODEL_SIM ../rtl/top/sevenseg.sv

# Compile testbench
vlog -sv +define+MODEL_SIM ../tb/tb_cpu.sv

# Run simulation
vsim -voptargs=+acc work.tb_cpu

# Add key signals to waveform window
add wave -divider "Testbench"
add wave sim:/tb_cpu/clk
add wave sim:/tb_cpu/SW
add wave sim:/tb_cpu/LED

add wave -divider "CPU Internals"
add wave sim:/tb_cpu/DUT/myDesign/pc_out
add wave sim:/tb_cpu/DUT/myDesign/instr
add wave sim:/tb_cpu/DUT/myDesign/opcode
add wave sim:/tb_cpu/DUT/myDesign/rd_addr
add wave sim:/tb_cpu/DUT/myDesign/rs_addr
add wave sim:/tb_cpu/DUT/myDesign/rs_data
add wave sim:/tb_cpu/DUT/myDesign/rd_data
add wave sim:/tb_cpu/DUT/myDesign/alu_result
add wave sim:/tb_cpu/DUT/myDesign/wdata
add wave sim:/tb_cpu/DUT/myDesign/rom_data
add wave sim:/tb_cpu/DUT/myDesign/mul_out

add wave -divider "Control"
add wave sim:/tb_cpu/DUT/myDesign/dec/w
add wave sim:/tb_cpu/DUT/myDesign/dec/rom_load
add wave sim:/tb_cpu/DUT/myDesign/dec/mul_sel
add wave sim:/tb_cpu/DUT/myDesign/dec/imm

# Actually run the simulation
run -all
