# b4 - FPGA-processor verification plan

## 1. Objective and scope

Verify the starter 16-bit GF(2) state-update implementation against an independent software model and a sequential Fibonacci LFSR reference. Confirm reset, seed load, state evolution, validity, and match indication before any hardware measurement.

This plan does not establish PQC authentication correctness or cryptographic security. When the intended PQC algorithm and its interface are defined, add algorithm-specific known-answer tests and security review as a separate verification phase.

## 2. Items under test

- `rtl/gf2_matvec.v`: combinational one-step companion-matrix transform.
- `rtl/lfsr_ref.v`: clocked reference LFSR with the same polynomial.
- `rtl/dmrsg_core.v`: dual-path state, seed loading, nonzero indication, and equivalence indication.
- `sim/tb_dmrsg_core.sv`: self-checking testbench with an independent next-state function.

Polynomial/tap convention in this starter: shift right, feedback `s[0] ^ s[4] ^ s[13] ^ s[15]` into bit 15. For seed `16'hACE1`, the expected first advanced state is `16'hD670`.

## 3. Verification stages and acceptance criteria

| Stage | Checks | Pass criteria / evidence |
|---|---|---|
| Static review | Confirm top/module list, reset polarity, widths, tap positions, and no inferred latches. | Review checklist completed; tool warnings reviewed rather than ignored. |
| Directed simulation | Assert reset; load `16'hACE1`; test the load hold, then compare both RTL paths against the software model for 64 successive advances. | Every cycle matches; `match_flag` is true; `rng_valid` is true for the nonzero seed. |
| Period simulation | Continue through one full claimed cycle of 65,535 states; check no zero state and no early return to the initial seed. | Seed returns after exactly 65,535 advances; no earlier return or mismatch. Preserve simulator log/waveform. |
| Edge cases | Reset during activity; reload a second nonzero seed; exercise zero seed as a documented invalid/locked state. | Both paths reset and reload identically; zero seed produces `rng_valid=0` and stays zero. |
| Synthesis / timing | Build with the selected EF2L15LG100B project, inspect inferred resources, warnings, pin assignments, and timing against the actual oscillator. | Build completes; resource/timing reports are saved; all mismatches between oscillator and constraints are resolved. |
| Board smoke test | Program approved image; verify reset/seed, state outputs, and status signals with a logic analyzer. | Captured states match the software sequence; status pins have documented polarity and timing. |
| Measurement | Measure clock frequency and supply current using identified instruments and settings. | Record board revision, bitstream hash, probe points, instrument/range, conditions, raw readings, and uncertainty. |

## 4. Test data and expected results

- Initial seed: `16'hACE1`.
- First step: `16'hD670`.
- Recurrence period for this chosen feedback convention and nonzero seed: expected 65,535 advances; the testbench checks return to seed at the end of that interval.
- Compare values as full 16-bit words, not only LEDs.
- The matrix/reference `match_flag` in this starter is a combinational equality indication. It should remain asserted while their states agree; it is not a periodic pulse.

## 5. Failure handling and evidence

On any mismatch, stop hardware testing, save the first failing cycle and neighboring states, simulator/build version, source revision, and test seed. Do not mask failures with a sticky "pass" indicator or change the expected model to match the DUT. Re-run after a correction from reset and preserve both failing and passing logs.

Evidence package for an eventual sign-off:

1. Simulator transcript and waveform for directed and period tests.
2. Synthesis and timing reports tied to the exact source and constraint files.
3. Programmed bitstream hash and target board revision.
4. Logic-analyzer captures annotated with channel-to-pin mapping.
5. Clock/current readings with instrument details and test conditions.

## 6. Not yet verified

The supplied MS3 project's behavioral testbench is an empty scaffold. The MS4 core and cloned top-level testbenches have since passed HDL simulation; the top-level test uses behavioral clock stubs. The FPGA board and measurement procedure have not been tested.
