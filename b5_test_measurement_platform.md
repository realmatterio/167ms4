# b5 - test and measurement platform proposal

## 1. Bench architecture

```mermaid
flowchart LR
    HOST["PC\nAnlogic TD + HDL simulator\nPython reference/check scripts"]
    FPGA["EF2L15LG100B board\nDMRSG prototype bitstream"]
    LA["Logic analyzer\nclock/status/state probes"]
    PSU["USB / current meter\nsupply and current record"]
    UART["Optional UART\ncommands / text telemetry"]

    HOST -->|"compile, simulate, build"| FPGA
    HOST <-->|"optional UART data"| UART
    UART --- FPGA
    LA <-->|"CLK, state, match, valid"| FPGA
    PSU -->|"power"| FPGA
```

## 2. Equipment and interfaces

| Item | Purpose | Minimum record |
|---|---|---|
| PC with Anlogic TD and a supported HDL simulator | Synthesis, timing, behavioral simulation, programming | Tool and version; project/source version; build log |
| EF2L15LG100B board | Target implementation | Board revision/serial; supply source; programmed image hash |
| Logic analyzer or oscilloscope | Clock and selected state/status capture | Model, sample rate, threshold, probe point, channel mapping |
| USB power meter or bench supply + ammeter | Input voltage/current characterization | Meter model/range, voltage, current, cable, board activity |
| Optional USB-UART adapter | Receive telemetry or send controlled commands | UART voltage level, baud, framing, pin mapping |

The UART, key-filter, and ERAM examples are optional building blocks. Start with simulation and direct status/state pins; only add UART commands or RAM buffering after their clocking, vendor-IP, and pin assumptions have been checked. The UART example provides a reference for potential future integration; its vendor implementation remains separate from this package.

## 3. Test flow

```text
Build software reference and known-answer vectors
                  |
                  v
Run self-checking RTL simulation (64-cycle smoke + 65,535-cycle period)
                  |
          PASS? --+-- NO --> preserve failure; debug; do not program
                  |
                 YES
                  v
Synthesize and review constraints / reports
                  |
                  v
Program approved image; record source + bitstream hashes
                  |
                  v
Capture clock and state/status signals; compare to model
                  |
                  v
Measure supply current; record setup and conditions
```

## 4. Probe strategy

Use the existing board schematic and actual Anlogic `.adc` constraints to select pins; do not use pin numbers copied from prose tables without checking them. For analyzers with limited channel counts, capture the 16-bit state in subsets. Recommended sequence:

1. Capture clock, `match_flag`, `rng_valid`, and a selected subset of `state[15:0]`.
2. Repeat with other state-bit subsets, retaining a common clock and status channel.
3. If an integrated UART telemetry path is later added, use it for full-word state logs, and retain at least one hardware status/clock probe for independent timing checks.
4. Tie each capture to the exact seed, expected state list, board revision, bitstream hash, and tool settings.

Measure the actual clock; do not infer frequency from an LED blink or assume an oscillator value from an example. For current, record idle/reset and active-generator readings separately, with the same board, input voltage, and peripherals.

## 5. Data and safety controls

- Start with a current-limited, correctly rated board supply; confirm voltage and polarity before connection.
- Connect analyzer ground to board ground and avoid driving FPGA I/O beyond its bank voltage.
- Do not connect a PC UART adapter until logic voltage and RX/TX direction have been checked.
- Save raw traces and instrument configuration before calculating summary values.
- This platform verifies implementation behavior only; it is not a certification or security evaluation of PQC authentication.
