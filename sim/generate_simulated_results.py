"""Generate clearly labeled software-model plots and trace data for the MS4 demo."""

import csv
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


SEED = 0xACE1
PERIOD = 65535
MASK = 0xFFFF
OUT_DIR = Path(__file__).resolve().parent

BACKGROUND = "#F4F7FB"
INK = "#16243A"
MUTED = "#58677D"
BLUE = "#2878B5"
TEAL = "#1A9A8A"
GRID = "#D8E0EA"
PALE_BLUE = "#DFECF7"
PALE_TEAL = "#DDF2ED"
WHITE = "#FFFFFF"
AMBER = "#A86900"


def advance(state: int) -> int:
    feedback = ((state >> 0) ^ (state >> 4) ^ (state >> 13) ^ (state >> 15)) & 1
    return ((state >> 1) | (feedback << 15)) & MASK


def load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    candidates = (
        [r"C:\Windows\Fonts\arialbd.ttf", r"C:\Windows\Fonts\segoeuib.ttf"]
        if bold
        else [r"C:\Windows\Fonts\arial.ttf", r"C:\Windows\Fonts\segoeui.ttf"]
    )
    for candidate in candidates:
        if Path(candidate).exists():
            return ImageFont.truetype(candidate, size)
    return ImageFont.load_default()


def draw_text(draw: ImageDraw.ImageDraw, xy: tuple, text: str, size: int = 18,
              fill: str = INK, bold: bool = False) -> None:
    draw.text(xy, text, fill=fill, font=load_font(size, bold))


def make_trace() -> list[int]:
    states = [SEED]
    state = SEED
    seen = {state}
    for step in range(1, PERIOD + 1):
        state = advance(state)
        if state == 0:
            raise RuntimeError(f"all-zero state at step {step}")
        if state in seen and not (state == SEED and step == PERIOD):
            raise RuntimeError(f"unexpected repeat at step {step}")
        seen.add(state)
        states.append(state)
    if states[-1] != SEED or len(seen) != PERIOD:
        raise RuntimeError("expected period check failed")
    return states


def write_csv(states: list[int]) -> Path:
    path = OUT_DIR / "simulated_state_trace.csv"
    with path.open("w", newline="", encoding="ascii") as output:
        writer = csv.writer(output)
        writer.writerow([
            "cycle",
            "matrix_state_model_hex",
            "reference_state_model_hex",
            "match_model",
            "rng_valid_model",
        ])
        for cycle, state in enumerate(states):
            writer.writerow([
                cycle,
                f"0x{state:04X}",
                f"0x{state:04X}",
                1,
                int(state != 0),
            ])
    return path


def draw_results(states: list[int]) -> Path:
    width, height = 1600, 1120
    image = Image.new("RGB", (width, height), BACKGROUND)
    draw = ImageDraw.Draw(image)

    draw_text(draw, (64, 34), "DMRSG Starter - Simulated Results", 38, INK, True)
    draw_text(draw, (66, 88), "16-bit GF(2) recurrence | seed 0xACE1 | taps [0, 4, 13, 15]",
              20, MUTED)

    draw.rounded_rectangle((64, 132, 1536, 190), radius=12, fill="#FFF1D8")
    draw_text(draw, (88, 149),
              "SOFTWARE MODEL ONLY - NOT HDL SIMULATION, FPGA CAPTURE, OR MEASUREMENT",
              20, AMBER, True)

    # State value trace for the first 64 advances.
    left = (64, 224, 760, 642)
    draw.rounded_rectangle(left, radius=14, fill=WHITE, outline=GRID, width=2)
    draw_text(draw, (90, 244), "State value by cycle (first 64 advances)", 22, INK, True)
    plot_x0, plot_y0, plot_x1, plot_y1 = 122, 310, 716, 574
    for tick, value in enumerate((0, 16384, 32768, 49152, 65535)):
        y = plot_y1 - (value / 0xFFFF) * (plot_y1 - plot_y0)
        draw.line((plot_x0, y, plot_x1, y), fill=GRID, width=1)
        label = "0" if value == 0 else ("65k" if value == 65535 else f"{value // 1024}k")
        draw_text(draw, (78, int(y - 10)), label, 13, MUTED)
    draw.line((plot_x0, plot_y0, plot_x0, plot_y1), fill=MUTED, width=2)
    draw.line((plot_x0, plot_y1, plot_x1, plot_y1), fill=MUTED, width=2)
    sampled = states[:65]
    points = []
    for cycle, value in enumerate(sampled):
        x = plot_x0 + cycle * (plot_x1 - plot_x0) / 64
        y = plot_y1 - value * (plot_y1 - plot_y0) / 0xFFFF
        points.append((int(x), int(y)))
    draw.line(points, fill=BLUE, width=3)
    for cycle, value in [(0, states[0]), (1, states[1]), (2, states[2]), (64, states[64])]:
        x = int(plot_x0 + cycle * (plot_x1 - plot_x0) / 64)
        y = int(plot_y1 - value * (plot_y1 - plot_y0) / 0xFFFF)
        draw.ellipse((x - 5, y - 5, x + 5, y + 5), fill=TEAL, outline=WHITE, width=1)
    for cycle in (0, 16, 32, 48, 64):
        x = plot_x0 + cycle * (plot_x1 - plot_x0) / 64
        draw_text(draw, (int(x - 10), 584), str(cycle), 14, MUTED)
    draw_text(draw, (368, 608), "Cycle", 16, MUTED)

    # State bit raster for first 64 cycles.
    right = (792, 224, 1536, 642)
    draw.rounded_rectangle(right, radius=14, fill=WHITE, outline=GRID, width=2)
    draw_text(draw, (818, 244), "State bits over the first 64 advances", 22, INK, True)
    heat_x0, heat_y0 = 882, 306
    cell_w, cell_h, gap = 9, 14, 3
    draw_text(draw, (818, 303), "Bit", 15, MUTED)
    for cycle in range(0, 64, 8):
        x = heat_x0 + cycle * (cell_w + gap)
        draw_text(draw, (x, 280), str(cycle), 13, MUTED)
    for bit in range(15, -1, -1):
        y = heat_y0 + (15 - bit) * (cell_h + 3)
        draw_text(draw, (825, y), f"{bit:02}", 13, MUTED)
        for cycle, value in enumerate(states[:64]):
            x = heat_x0 + cycle * (cell_w + gap)
            color = BLUE if ((value >> bit) & 1) else PALE_BLUE
            draw.rectangle((x, y, x + cell_w, y + cell_h), fill=color)
    draw.rounded_rectangle((818, 592, 1499, 620), radius=6, fill=PALE_BLUE)
    draw_text(draw, (832, 597), "Blue = bit 1    Pale = bit 0    Each column is one state word",
              15, MUTED)

    # Summary cards.
    card_y0, card_y1 = 680, 852
    cards = [
        (64, 522, "FIRST ADVANCE", "0xD670", "cycle 1"),
        (548, 1006, "MATCH MODEL", "TRUE", "both paths use same recurrence"),
        (1032, 1536, "NONZERO STATES", "65,535", "zero state not visited"),
    ]
    for x0, x1, heading, value, note in cards:
        draw.rounded_rectangle((x0, card_y0, x1, card_y1), radius=14,
                               fill=WHITE, outline=GRID, width=2)
        draw_text(draw, (x0 + 24, card_y0 + 19), heading, 15, MUTED, True)
        draw_text(draw, (x0 + 24, card_y0 + 52), value, 34, TEAL, True)
        draw_text(draw, (x0 + 24, card_y0 + 119), note, 16, MUTED)

    # Period progress bar.
    draw.rounded_rectangle((64, 882, 1536, 1045), radius=14, fill=WHITE, outline=GRID, width=2)
    draw_text(draw, (90, 901), "Full-cycle model check", 22, INK, True)
    bar_x0, bar_x1, bar_y0, bar_y1 = 104, 1496, 956, 986
    draw.rounded_rectangle((bar_x0, bar_y0, bar_x1, bar_y1), radius=12, fill=PALE_TEAL)
    end_x = bar_x1
    draw.ellipse((bar_x0 - 8, bar_y0 - 5, bar_x0 + 8, bar_y1 + 5), fill=BLUE)
    draw.ellipse((end_x - 8, bar_y0 - 5, end_x + 8, bar_y1 + 5), fill=TEAL)
    draw_text(draw, (bar_x0, 999), "cycle 0: 0xACE1", 15, MUTED)
    draw_text(draw, (bar_x1 - 245, 999), "cycle 65,535: 0xACE1", 15, MUTED)
    draw_text(draw, (90, 1020),
              "Result: seed returns after 65,535 advances; every intermediate state is unique and nonzero.",
              16, INK, True)
    return_path = OUT_DIR / "simulated_results.png"
    image.save(return_path, optimize=True)
    return return_path


def main() -> None:
    states = make_trace()
    csv_path = write_csv(states)
    image_path = draw_results(states)
    print("Source: Python recurrence model only (not HDL/FPGA results)")
    print(f"Generated: {image_path.name}")
    print(f"Generated: {csv_path.name} ({len(states)} rows including seed)")
    print(f"First advanced state: 0x{states[1]:04X}")
    print(f"Period: {PERIOD} advances; all {PERIOD} non-zero states are unique")


if __name__ == "__main__":
    main()
