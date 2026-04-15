# sim/

ModelSim simulation workspace.

- `run.do` — Simulation script. Usage: `set TB tb_cpu; do run.do` (defaults to `tb_cpu` if `TB` is not set)

Run any testbench by setting `TB` before executing:
```
set TB tb_alu; do run.do
set TB tb_decoder; do run.do
set TB tb_rom; do run.do
```
