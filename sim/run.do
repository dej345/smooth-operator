# run.do - ModelSim simulation script for picoRISC
# Run from the sim/ directory: do run.do

# Quit any existing simulation
quit -sim

# Create and map work library
if {[file exists work]} { vdel -all -lib work }
vlib work
vmap work work

# Copy hex files to sim/ so $readmemh can find them
file copy -force ../prog/prog.hex prog.hex
file copy -force ../prog/wave.hex wave.hex

# Compile RTL - core modules (dependency order)
vlog -sv ../rtl/core/alucodes.sv
vlog -sv ../rtl/core/opcodes.sv
vlog -sv ../rtl/core/alu.sv
vlog -sv ../rtl/core/pc.sv
vlog -sv ../rtl/core/prog.sv
vlog -sv ../rtl/core/regs.sv
vlog -sv ../rtl/core/waverom.sv
vlog -sv ../rtl/core/multiplier.sv
vlog -sv ../rtl/core/decoder.sv

# Compile RTL - top-level modules
# +incdir resolves `include "alucodes.sv" inside cpu.sv to ../rtl/core/alucodes.sv
vlog -sv +incdir+../rtl/core ../rtl/top/cpu.sv
vlog -sv ../rtl/top/picoMIPS.sv
vlog -sv ../rtl/top/counter.sv
vlog -sv ../rtl/top/picoMIPS4test.sv
vlog -sv ../rtl/top/sevenseg.sv

# Compile testbench
vlog -sv ../tb/tb_cpu.sv

# Load testbench
vsim -voptargs=+acc work.tb_cpu

# Add key signals to wave viewer
add wave -divider "CLOCK & RESET"
add wave /tb_cpu/clk
add wave /tb_cpu/SW
add wave /tb_cpu/LED

add wave -divider "PROGRAM COUNTER"
add wave /tb_cpu/DUT/myDesign/pc_out
add wave /tb_cpu/DUT/myDesign/instr

add wave -divider "DECODER"
add wave /tb_cpu/DUT/myDesign/opcode
add wave /tb_cpu/DUT/myDesign/rd_addr
add wave /tb_cpu/DUT/myDesign/rs_addr
add wave /tb_cpu/DUT/myDesign/imm

add wave -divider "REGISTERS"
add wave /tb_cpu/DUT/myDesign/gpr/gpr

add wave -divider "ALU"
add wave /tb_cpu/DUT/myDesign/rs_data
add wave /tb_cpu/DUT/myDesign/rd_data
add wave /tb_cpu/DUT/myDesign/alu_b
add wave /tb_cpu/DUT/myDesign/alu_result
add wave /tb_cpu/DUT/myDesign/zero_flag

add wave -divider "WAVE ROM"
add wave /tb_cpu/DUT/myDesign/wROM/address
add wave /tb_cpu/DUT/myDesign/rom_data

add wave -divider "MULTIPLIER"
add wave /tb_cpu/DUT/myDesign/mul_out
add wave /tb_cpu/DUT/myDesign/mul_sel

add wave -divider "WRITE-BACK"
add wave /tb_cpu/DUT/myDesign/reg_write
add wave /tb_cpu/DUT/myDesign/wdata

# Run simulation
run -all

# Zoom to fit all waveforms
wave zoom full
