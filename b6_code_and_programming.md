# b6 - starter RTL and FPGA programming workflow

## 1. Generated code

The new source is under `rtl/` and `sim/`:

- `gf2_matvec.v`: one GF(2) companion-matrix step for the selected 16-bit tap convention.
- `lfsr_ref.v`: sequential Fibonacci reference path.
- `dmrsg_core.v`: seed/reset control, both paths, match, and nonzero validity outputs.
- `tb_dmrsg_core.sv`: self-checking simulation through a complete 65,535-step cycle.
- `check_lfsr_sequence.py`: independent Python recurrence sanity check.
- `generate_simulated_results.py`: reproduces the software-model trace and generates the visual and CSV below.

The RTL is a starter demonstration built from the MS3 mathematical intent. A clone of the LED demo now integrates the MS4 modules; see [demo1_LED_ms4b4b5b6](./demo1_LED_ms4b4b5b6/README.md). Its inherited board constraints still require electrical verification. Other Anlogic demos inform optional status, key-input, ERAM, DSP, and UART extensions; see [reference_demos.md](./reference_demos.md).

## 2. Visual model results

The following figure is generated from the Python recurrence model. It is an illustrative, model-based expected trace, not output captured from an HDL simulator, a programmed FPGA, or lab instruments. `match_model` means both modeled state paths are assigned the same recurrence; it does not demonstrate that the RTL has passed simulation.

![Software recurrence model results; not HDL or FPGA measurements](./sim/simulated_results.png)

The full 65,536-row trace, including the initial seed at cycle 0, is in [simulated_state_trace.csv](./sim/simulated_state_trace.csv). Regenerate both files with:

```powershell
python .\sim\generate_simulated_results.py
```

## 3. Simulator procedure

Run the testbench with a SystemVerilog-capable simulator. Example for Icarus Verilog:

```powershell
iverilog -g2012 -s tb_dmrsg_core -o ms4_dmrsg_tb.vvp `
  .\rtl\gf2_matvec.v .\rtl\lfsr_ref.v .\rtl\dmrsg_core.v .\sim\tb_dmrsg_core.sv
vvp .\ms4_dmrsg_tb.vvp
```

Expected terminal summary:

```text
PASS: 65535 steps, no divergence, no zero state, returned to seed
```

The core testbench passed this full-period check in Icarus Verilog WebAssembly against the copied project RTL. The top-level testbench also passed 256 advances and GPIO, LED and mismatch checks with behavioral clock stubs. The Python check can be run with:

```powershell
python .\sim\check_lfsr_sequence.py
```

## 4. Anlogic TD integration checklist

1. Open the cloned EF2L15LG100B LED demo project; preserve the supplied MS3 project and bitstream unchanged.
2. Verify the copied RTL modules and adapted top-level wrapper, including the board's oscillator and startup assumptions. Keep vendor primitives out of behavioral simulation or provide appropriate models.
3. Select the board's actual clock source and verify its frequency from the schematic/datasheet or measurement. Set the timing constraint to the measured/verified clock; do not blindly reuse the unrelated 30 ns example constraint.
4. Reconcile all top-level I/O against the actual board schematic and `.adc` file. Check configuration pins, I/O-bank voltages, LED polarity, and pin conflicts.
5. Run syntax/elaboration, synthesis, place-and-route, and timing analysis. Review warnings, resource use, and critical paths.
6. Run the testbench before programming. Save logs and the source revision.
7. Program the board only after the electrical and pin review. Read back the programmed device/image identity if the tool supports it.
8. Perform the b5 smoke test; archive bitstream hash, capture files, clock/current readings, and any deviations.

## 5. Current completion boundary

RTL, verification harnesses, and a cloned Anlogic LED-demo project have been prepared. Anlogic TD successfully elaborated the integrated design, but synthesis stopped because the license was expired. The inherited constraints and real oscillator still require verification; no new bitstream, programming session or hardware measurement is included. Treat these as follow-on tasks before reporting b6 as complete.
