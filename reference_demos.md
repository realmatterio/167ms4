# Applicable Anlogic demo references

The demos below were reviewed in `TSE/potatoPieFPGA/Anlogic/demo_src_code_v2.0`. Original archive contents remain at their source location; this index avoids duplicating vendor-marked source files. Paths are relative to `TSE/ms4`.

| Demo | Relevant source within archive | Milestone application | Reuse notes |
|---|---|---|---|
| `demo1_LED_display.rar` | `user_source/hdl_source/design_top_wrapper.v`, `led_display.v`, `dynamic_display.v` | b5/b6 - visible status and operator feedback | Reuse the board-specific LED wiring pattern only after checking polarity and the actual PCB. The status outputs proposed here need not use the display scan logic. |
| `demo2_test_key_filter.rar` | `user_source/hdl_source/key_fliter.v`, `design_top_wrapper.v` | b5 - optional debounced start/step control | Useful operator-interface example. Review its clock-dependent count before reusing; its delay constant assumes a particular clock rate. |
| `demo7_simple_port_eram_rd_wr.rar` | `user_source/hdl_source/test_eram_rd_wr.v`, `design_top_wrapper.v` | b4/b5 - candidate test-vector or trace buffer | The top level instantiates vendor `ERAM` IP. This is a pattern reference, not a portable drop-in RAM or a verified DMRSG test-vector store. |
| `demo8_test_dsp.rar` | `user_source/hdl_source/dsp_controller.v`, `design_top_wrapper.v` | b6 - arithmetic-accelerator exploration | Demonstrates a vendor signed-DSP primitive. It is not automatically suitable for a PQC field/modular operation; operand widths, signedness, latency, and reduction must be specified and tested first. |
| `demo14_test_uart.rar` | `user_source/hdl_source/uart_tx.v`, `uart_rx.v`, `design_top_wrapper.v` | b5 - optional host telemetry and command channel | The example top fixes its oscillator and UART parameters. Recalculate baud divisors for the actual clock and validate framing before connecting it to a PC. |

## Explicitly not treated as ready-to-use

- The LED, key, ERAM, DSP, and UART examples are independent demos, not a complete combined verification platform.
- A UART echo or LED indication is not a correctness test; compare captured data against a software reference model.
- The DSP demo exercises signed multiplication, not a complete PQC modular arithmetic datapath.
- The ERAM demo uses Anlogic-specific IP and contains demo traffic; it does not store the proposed verification vectors as-is.
- The DNA demo is a device-identification example. Device identity alone does not establish public-key authentication, so it is not included in the proposed b4-b6 starter design.

Archive paths:

- `../potatoPieFPGA/Anlogic/demo_src_code_v2.0/demo1_LED_display.rar`
- `../potatoPieFPGA/Anlogic/demo_src_code_v2.0/demo2_test_key_filter.rar`
- `../potatoPieFPGA/Anlogic/demo_src_code_v2.0/demo7_simple_port_eram_rd_wr.rar`
- `../potatoPieFPGA/Anlogic/demo_src_code_v2.0/demo8_test_dsp.rar`
- `../potatoPieFPGA/Anlogic/demo_src_code_v2.0/demo14_test_uart.rar`
