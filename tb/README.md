# tb/

ModelSim testbenches. Each tests a single module or the full system.

| File | Tests |
|------|-------|
| `tb_cpu.sv` | Full system: every index 2..253 checked against `model.sv` |
| `model.sv` | Reference model of the smoothing algorithm (mirrors `prog/c/smooth.c`) |
| `tb_alu.sv` | ALU: signed addition, overflow, ROM address calculations |
| `tb_decoder.sv` | Decoder: all opcode/handshake combinations |
| `tb_multiplier.sv` | Multiplier: kernel values 4, 16, 22 with positive/negative samples |
| `tb_pc.sv` | PC: increment, absolute branch, wrap-around, reset |
| `tb_prog.sv` | Program ROM: all 8 instruction encodings |
| `tb_regs.sv` | Accumulator: write-enable gating and value retention |
| `tb_rom.sv` | Waveform ROM: all 256 addresses vs `wave.hex` |

Run with: `set TB tb_alu; do run.do` from the `sim/` directory.
