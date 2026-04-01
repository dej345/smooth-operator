# run.do - ModelSim simulation script for picoRISC v13

quit -sim

if {[file exists work]} { vdel -all -lib work }
vlib work
vmap work work

file copy -force ../prog/prog.hex prog.hex
file copy -force ../prog/wave.hex wave.hex

vlog -sv +define+MODEL_SIM ../rtl/core/opcodes.sv
vlog -sv +define+MODEL_SIM ../rtl/core/alu.sv
vlog -sv +define+MODEL_SIM ../rtl/core/pc.sv
vlog -sv +define+MODEL_SIM ../rtl/core/prog.sv
vlog -sv +define+MODEL_SIM ../rtl/core/regs.sv
vlog -sv +define+MODEL_SIM ../rtl/core/rom.sv
vlog -sv +define+MODEL_SIM ../rtl/core/multiplier.sv
vlog -sv +define+MODEL_SIM ../rtl/core/decoder.sv

vlog -sv +define+MODEL_SIM ../rtl/top/cpu.sv
vlog -sv +define+MODEL_SIM ../rtl/top/picoMIPS.sv
vlog -sv +define+MODEL_SIM ../rtl/top/counter.sv
vlog -sv +define+MODEL_SIM ../rtl/top/picoMIPS4test.sv
vlog -sv +define+MODEL_SIM ../rtl/top/sevenseg.sv

vlog -sv +define+MODEL_SIM ../tb/tb_cpu.sv

vsim -voptargs=+acc work.tb_cpu

add wave -divider "Testbench"
add wave sim:/tb_cpu/clk
add wave sim:/tb_cpu/SW
add wave sim:/tb_cpu/LED

add wave -divider "CPU"
add wave sim:/tb_cpu/DUT/myDesign/pc_out
add wave -radix hex sim:/tb_cpu/DUT/myDesign/instr
add wave sim:/tb_cpu/DUT/myDesign/opcode
add wave sim:/tb_cpu/DUT/myDesign/dec/is_macw
add wave sim:/tb_cpu/DUT/myDesign/dec/is_clr
add wave -radix decimal sim:/tb_cpu/DUT/myDesign/mac_offset
add wave -radix unsigned sim:/tb_cpu/DUT/myDesign/mac_kernel
add wave -radix decimal sim:/tb_cpu/DUT/myDesign/rom_addr
add wave -radix decimal sim:/tb_cpu/DUT/myDesign/rom_data
add wave -radix decimal sim:/tb_cpu/DUT/myDesign/mul_out
add wave -radix decimal sim:/tb_cpu/DUT/myDesign/acc_plus_mul
add wave -radix decimal sim:/tb_cpu/DUT/myDesign/acc_data

run -all
