# run.do - ModelSim simulation script for picoRISC v14
# Usage: set TB tb_alu; do run.do
# If TB is not set, defaults to tb_cpu

quit -sim

if {![info exists TB]} {
    set TB "tb_cpu"
}

if {[file exists work]} { vdel -all -lib work }
vlib work
vmap work work

# Copy program files
file copy -force ../prog/prog.hex prog.hex
file copy -force ../prog/wave.hex wave.hex

# Compile all RTL
vlog -sv +define+MODEL_SIM ../rtl/core/opcodes.sv
vlog -sv +define+MODEL_SIM ../rtl/core/alu.sv
vlog -sv +define+MODEL_SIM ../rtl/core/pc.sv
vlog -sv +define+MODEL_SIM ../rtl/core/prog.sv
vlog -sv +define+MODEL_SIM ../rtl/core/regs.sv
vlog -sv +define+MODEL_SIM ../rtl/core/rom.sv
vlog -sv +define+MODEL_SIM ../rtl/core/multiplier.sv
vlog -sv +define+MODEL_SIM ../rtl/core/decoder.sv
vlog -sv +define+MODEL_SIM ../rtl/top/cpu.sv
vlog -sv +define+MODEL_SIM ../rtl/top/picoRISC.sv

# Compile testbench and reference model
vlog -sv +define+MODEL_SIM ../tb/model.sv
vlog -sv +define+MODEL_SIM ../tb/${TB}.sv

vsim -voptargs=+acc work.${TB}
log -r /*
add wave -r /*

configure wave -signalnamewidth 1
configure wave -timelineunits ns

# Run simulation
run -all