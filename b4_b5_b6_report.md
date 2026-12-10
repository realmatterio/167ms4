Milestone 4: Development of FPGA-processor for PQC Public Key Authentication

Period: 01/06/2026 to 30/11/2026

b4) Generate the FPGA-processor verification plan

Objective and scope

The verification plan covers the starter 16-bit GF(2) state-update implementation. Its objective is to compare the implementation against a software model and a sequential Fibonacci LFSR reference, and to check reset, seed loading, state evolution, validity and the match indication before hardware measurement.

This plan does not establish PQC authentication correctness or cryptographic security. When the intended PQC algorithm and its interface are defined, algorithm-specific known-answer tests and a security review should be added as a separate verification phase.

Items under test

The gf2_matvec.v module performs a combinational, one-step companion-matrix transform. The lfsr_ref.v module is a clocked reference LFSR using the same polynomial. The dmrsg_core.v module contains the dual-path state, seed-loading control, nonzero indication and equivalence indication. The tb_dmrsg_core.sv file is a self-checking testbench with a software next-state function.

The selected tap convention shifts the 16-bit state to the right and places the XOR of bits 0, 4, 13 and 15 into bit 15. For the seed 0xACE1, the expected state after the first advance is 0xD670.

Verification stages and acceptance criteria

The static review should confirm the top-level module and module list, reset polarity, signal widths and tap positions, and check that no latches are inferred. The review checklist should be completed and tool warnings should be examined rather than ignored.

The directed simulation should assert reset, load seed 0xACE1, check that the seed is held during loading, and compare both RTL paths against the software model for 64 successive advances. Every cycle should match, and both match_flag and rng_valid should be true for the nonzero seed.

The period simulation should continue through 65,535 advances. It should check that the state does not become zero and does not return to the initial seed early. The test passes if the seed returns after exactly 65,535 advances without an earlier return or mismatch. The simulator log and waveform should be preserved.

The edge-case plan includes asserting reset during operation, reloading a second nonzero seed, and testing the zero seed as an invalid, locked state. Both paths should reset and reload identically. A zero seed should result in rng_valid being low and should remain zero.

Synthesis and timing verification should use the selected EF2L15LG100B project and examine inferred resources, warnings, pin assignments and timing against the actual oscillator. The build should complete, resource and timing reports should be saved, and any mismatch between the oscillator and timing constraints should be resolved.

For the board smoke test, an approved image should be programmed and the reset, seed, state outputs and status signals checked with a logic analyzer. Captured states should match the software sequence, and status-signal polarity and timing should be documented.

Clock frequency and supply current should be measured using identified instruments and settings. The record should include board revision, bitstream hash, probe points, instrument and range, test conditions, raw readings and uncertainty.

Test data and expected results

The initial test seed is 0xACE1 and the first advanced state is expected to be 0xD670. For the selected feedback convention and nonzero seed, the expected recurrence period is 65,535 advances. The testbench is intended to check the return to the seed at the end of that interval. Comparisons should use full 16-bit words rather than LEDs alone.

In this starter design, match_flag is a combinational equality indication. It should remain asserted while the matrix and reference states agree; it is not a periodic pulse.

Failure handling and evidence

If a mismatch occurs, hardware testing should stop. The first failing cycle and neighboring states, simulator and build versions, source revision and test seed should be saved. Failures should not be hidden with a sticky pass indicator, and the expected model should not be changed merely to match the device under test. Following a correction, the test should be rerun from reset, with both failing and passing logs preserved.

The evidence for an eventual sign-off should include simulator transcripts and waveforms for directed and period tests; synthesis and timing reports tied to the exact source and constraint files; the programmed bitstream hash and target board revision; logic-analyzer captures annotated with channel-to-pin mappings; and clock and current readings with instrument details and test conditions.

Current verification status

The supplied Milestone 3 project's behavioral testbench is an empty scaffold. The MS4 core and cloned top-level testbenches have since passed HDL simulation; the top-level test uses behavioral clock stubs. The FPGA board and measurement procedure have not been tested.

b5) Generate the FPGA-processor test and measurement platform

Bench architecture

The proposed bench uses a computer running Anlogic TD, an HDL simulator and Python reference or checking scripts. The computer is used to compile and simulate the design, build the FPGA image and program the EF2L15LG100B board. A logic analyzer is used to probe clock, state and status signals. A USB power meter or other current measurement setup records the supply conditions. An optional UART connection can provide commands and text telemetry between the board and the computer.

Equipment and interfaces

The computer and its Anlogic TD and HDL simulation software provide synthesis, timing analysis, behavioral simulation and programming. The tool versions, project and source version, and build log should be recorded.

The EF2L15LG100B board is the target implementation. Its revision or serial identifier, supply source and programmed image hash should be recorded. A logic analyzer or oscilloscope is used to capture clock and selected state and status signals; its model, sample rate, threshold, probe points and channel mapping should be recorded.

A USB power meter or bench supply with an ammeter is used to characterize input voltage and current. The record should identify the meter and range, voltage, current, cable and board activity. An optional USB-UART adapter can receive telemetry or send controlled commands; its logic voltage, baud rate, framing and pin mapping should be recorded.

The UART, key-filter and ERAM demonstrations are optional building blocks. Initial work should use simulation and direct status and state pins. UART commands or RAM buffering should be added only after their clocking, vendor-IP and pin assumptions have been checked. The UART demonstration is a useful reference, but this package does not copy or integrate its vendor implementation.

Test flow

The proposed test flow begins by preparing a software reference and known-answer vectors. The self-checking RTL simulation should then be run for a 64-cycle smoke test and a 65,535-cycle period test. If a test fails, the failure should be preserved and debugged, and the board should not be programmed.

After simulation passes, the design should be synthesized and its constraints and reports reviewed. An approved image can then be programmed, with the source and bitstream hashes recorded. Clock, state and status signals should be captured and compared with the model. Supply current should then be measured, with the setup and conditions recorded.

Probe strategy

Pins should be selected using the existing board schematic and the actual Anlogic ADC pin-constraint file. Pin numbers copied from prose tables should not be used without verification. Because a 16-bit state may be too wide for a low-channel-count analyzer to capture at once, the clock, match_flag, rng_valid and a selected subset of state bits should first be captured. Other state-bit subsets can then be captured in separate runs while retaining a common clock and status channel.

If UART telemetry is integrated later, it can provide full-word state logs, while at least one hardware status or clock probe is retained for an independent timing check. Each capture should be associated with the exact seed, expected state list, board revision, bitstream hash and tool settings.

The actual clock frequency should be measured rather than inferred from an LED blink or assumed from a demo. Current readings should be recorded separately for idle or reset and active-generator conditions, using the same board, input voltage and peripherals.

Data and safety controls

Testing should start with a current-limited, correctly rated board supply, and voltage and polarity should be confirmed before connection. The analyzer ground should be connected to board ground, and FPGA I/O should not be driven beyond its bank voltage. A PC UART adapter should not be connected until the logic voltage and RX and TX directions have been checked. Raw traces and instrument configuration should be saved before summary values are calculated.

The proposed platform verifies implementation behavior only. It is not a certification or security evaluation of PQC authentication.

b6) Code and program the FPGA-processor

Generated code

The starter source is provided in the rtl and sim folders. The gf2_matvec.v file implements one GF(2) companion-matrix step for the selected 16-bit tap convention. The lfsr_ref.v file implements a sequential Fibonacci reference path. The dmrsg_core.v file provides seed and reset control, both paths, match indication and nonzero validity outputs.

The tb_dmrsg_core.sv file is a self-checking testbench intended to run through a complete 65,535-step cycle. The check_lfsr_sequence.py file provides a Python recurrence sanity check. The generate_simulated_results.py file reproduces the software-model trace and generates the visual and CSV results.

The RTL is a starter demonstration built from the Milestone 3 mathematical intent. It is integrated into the cloned Anlogic LED-demo project, but its inherited board constraints still need electrical verification. The Anlogic demonstrations inform possible future status, key-input, ERAM, DSP and UART extensions. Further details are in reference_demos.md.

Visual model results

The simulated_results.png figure in the sim folder is generated from the Python recurrence model. It is an illustrative, model-based expected trace, not output captured from an HDL simulator, a programmed FPGA or laboratory instruments. The match_model field indicates that both modeled state paths are assigned the same recurrence; it does not demonstrate that the RTL has passed simulation.

The simulated_state_trace.csv file in the sim folder contains the full 65,536-row trace, including the initial seed at cycle 0. Both files can be regenerated from the ms4 folder by running python followed by the path sim\generate_simulated_results.py.

Simulator procedure

The testbench should be run with a SystemVerilog-capable simulator. From the ms4 folder, an Icarus Verilog invocation can use the command iverilog -g2012 -s tb_dmrsg_core -o ms4_dmrsg_tb.vvp, followed by the source paths rtl\gf2_matvec.v, rtl\lfsr_ref.v, rtl\dmrsg_core.v and sim\tb_dmrsg_core.sv. The resulting simulation can then be run with the command vvp ms4_dmrsg_tb.vvp.

The expected success message states that 65,535 steps completed with no divergence, no zero state and a return to the seed. The core testbench passed this check in Icarus Verilog WebAssembly against the copied project RTL. The top-level testbench also passed 256 advances and GPIO, LED and mismatch checks using behavioral clock stubs. The Python check can be run from the ms4 folder by running python followed by the path sim\check_lfsr_sequence.py.

Anlogic TD integration and programming checklist

The cloned EF2L15LG100B LED-demo project contains the three RTL modules and an adapted top-level wrapper. The supplied Milestone 3 project and bitstream remain unchanged. The inherited oscillator, FPGA initialization and reset assumptions must be validated on the board, while behavioral simulation should use appropriate models or stubs for vendor primitives.

The board's actual clock source and its frequency should be verified from the schematic, datasheet or measurement. The timing constraint should use the measured or verified clock rather than blindly reusing the 30 ns example constraint.

All top-level I/O should be reconciled with the actual board schematic and ADC pin-constraint file. Configuration pins, I/O-bank voltages, LED polarity and pin conflicts should be checked. Syntax and elaboration, synthesis, place-and-route and timing analysis should then be performed, with warnings, resource use and critical paths reviewed.

The testbench should be run before programming, and the logs and source revision should be saved. The board should be programmed only after the electrical and pin review. The programmed device or image identity should be read back if the tool supports it. The b5 smoke test should then be performed, and the bitstream hash, capture files, clock and current readings, and any deviations should be archived.

Current completion boundary

RTL and verification harnesses have been generated, and the Anlogic LED demo has been cloned into the demo1_LED_ms4b4b5b6 folder and integrated with the MS4 modules. The core passed a 65,535-step HDL simulation, and the integrated top-level passed startup, GPIO, LED and mismatch tests using simulated clock primitives. Anlogic TD elaborated the design, but synthesis stopped because the installed license had expired.

The inherited pin and timing constraints still require board-level review. No new bitstream, FPGA programming session or hardware measurement is included. These remain follow-on tasks before b6 can be reported as complete.
