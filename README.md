# TSE Milestone 4 - FPGA verification, test platform, and starter code

This folder assembles a practical, partial response to Milestone 4. It uses the project material in `TSE/ms3/TSE_potatoPieFPGA` and relevant Anlogic demos as design references.

## Milestone 4 work products

| Item | Work product | Status / boundary |
|---|---|---|
| b4 - verification plan | [b4_verification_plan.md](./b4_verification_plan.md) | Draft plan with simulation, FPGA, and measurement checks and explicit pass criteria. |
| b5 - test and measurement platform | [b5_test_measurement_platform.md](./b5_test_measurement_platform.md) | Proposed bench setup and readout flow; does not claim that instruments or a board were operated. |
| b6 - code and programming | [b6_code_and_programming.md](./b6_code_and_programming.md) | New, synthesizable LFSR-equivalence demo RTL, a self-checking SystemVerilog testbench, and a board-programming checklist. No bitstream is claimed as generated or programmed by this work. |

The original milestone wording is copied to [task_plan_milestone4.md](./task_plan_milestone4.md). The original demos remain in their supplied archives; [reference_demos.md](./reference_demos.md) points to the applicable examples. New starter RTL and simulation material are under [rtl/](./rtl) and [sim/](./sim). The [cloned LED demo project](./demo1_LED_ms4b4b5b6/README.md) integrates those RTL modules into the original demo's top-level structure.

## Scope and evidence

The starter design checks that a 16-bit companion-matrix state update and an independent sequential Fibonacci LFSR follow the same recurrence. It is an FPGA functional demonstration, not a cryptographic random-number generator, a PQC public-key authentication implementation, or evidence of cryptographic security.

The cloned project passed HDL simulation of the core and its top-level wrapper using Icarus Verilog WebAssembly, with behavioral clock stubs for the top-level test. Anlogic TD elaborated the integrated design but synthesis was blocked by an expired license. No FPGA programming, external logic-analyzer capture or current measurement has been performed. The separate Python sequence check is a recurrence sanity check, not an HDL simulation.

The supplied Milestone 3 testbench is an empty shell, and its report contains inconsistent sequence examples. This package therefore gives a corrected, self-checking testbench rather than relying on the earlier claimed PASS count. The feedback taps used here match the supplied MS3 RTL: bits 0, 4, 13, and 15; for seed `16'hACE1`, the first advanced state is `16'hD670`.
