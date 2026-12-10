# MS4 LED demo integration

This project is a clone of the Anlogic `demo1_LED_display` project, modified to use the MS4 16-bit GF(2) demonstration. Open `td_project/demo1_LED_ms4b4b5b6.al` in Anlogic TD. The original demo archive is unchanged.

The original top-level module, oscillator and global clock buffer are retained as the starting point. The LED breathing and walking-light instances are replaced by `dmrsg_core`. The original LED helper modules remain in the source but are not instantiated. The three MS4 RTL modules are copied into `user_source/hdl_source`.

The design uses an FPGA-initialized boot counter to hold `load_seed` high for the first four clock edges, loading `0xACE1`; it then advances once per clock. No external reset or seed input is provided. Power-up initialization on the physical target has not been verified.

## Outputs

| Output | Signal |
|---|---|
| `io[15:0]` | Matrix state |
| `io[31:16]` | Reference LFSR state |
| `io[32]` | Combinational match indication, assigned to P37 in the inherited constraints |
| `io[33]` | Nonzero state indication, assigned to P35 in the inherited constraints |
| `io[49:34]` | Step counter; wraps modulo 65,536 |
| `io[72:50]` | Driven low, not floating |
| `led[0]`, `led[1]`, `led[2]`, `led[3]` | Valid, state bit 7, state bit 15, and match, respectively |

`match_flag` is high when the states agree; it is not a periodic pulse. Check LED polarity and actual physical connections before relying on an LED. The state bits change at clock rate and may not produce visible blinking. Synthesis may merge identical paths, so matching does not prove fault independence.

The project inherits `test_led.adc` and its 30 ns timing constraint unchanged. The clock period is a design constraint, not a measured oscillator frequency. Most GPIO entries do not explicitly set an I/O standard; confirm bank voltage, I/O standards, all pin assignments, and attached peripherals against the actual board before programming. Several LED pins are configuration-related. Reserved GPIOs are actively driven low, so do not connect them to externally driven signals without changing and reviewing the design.

The original demo's bitstream and historical build logs were excluded to prevent confusing them with the modified design. `debug.cwc` is retained from the archive for reference but is not included in the project; it is an old ChipWatcher configuration, not verification evidence for this design.

## Simulation and build status

The MS4 core testbench passed a full 65,535-step HDL simulation against the copied project modules. The integrated top-level testbench, `td_project/simulation/tb_design_top_wrapper.sv`, passed startup, 256 state advances, output mapping, and forced mismatch/recovery checks. It uses simple behavioral stubs for the oscillator and clock buffer, so it does not validate the actual oscillator, device primitives, or hardware initialization.

The testbenches can be run with Icarus Verilog from this project directory:

```powershell
iverilog -g2012 -s tb_dmrsg_core -o core_tb.vvp `
  .\user_source\hdl_source\gf2_matvec.v .\user_source\hdl_source\lfsr_ref.v `
  .\user_source\hdl_source\dmrsg_core.v ..\sim\tb_dmrsg_core.sv
vvp .\core_tb.vvp

iverilog -g2012 -s tb_design_top_wrapper -o top_tb.vvp `
  .\user_source\hdl_source\gf2_matvec.v .\user_source\hdl_source\lfsr_ref.v `
  .\user_source\hdl_source\dmrsg_core.v .\user_source\hdl_source\design_top_wrapper.v `
  .\td_project\simulation\tb_design_top_wrapper.sv
vvp .\top_tb.vvp
```

Anlogic TD 4.6.96021 opened the project and elaborated the integrated modules, but `optimize_rtl` failed with `RUN-8418 ERROR: License expired!`. No successful synthesis, placement, timing closure, new bitstream, programming, or board measurement is claimed. Renew the license, rebuild the project, review the reports and electrical constraints, and verify on the board before use.

This is a deterministic functional demo, not a cryptographically secure random-number generator or a PQC public-key authentication implementation.
