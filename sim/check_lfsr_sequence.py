SEED = 0xACE1
PERIOD = 65535
MASK = 0xFFFF


def advance(state: int) -> int:
    feedback = ((state >> 0) ^ (state >> 4) ^ (state >> 13) ^ (state >> 15)) & 1
    return ((state >> 1) | (feedback << 15)) & MASK


def main() -> None:
    state = SEED
    first_states = []
    seen = set()

    for step in range(1, PERIOD + 1):
        state = advance(state)
        if step <= 8:
            first_states.append(state)
        if state == 0:
            raise SystemExit("FAIL: reached the all-zero state")
        if state == SEED and step != PERIOD:
            raise SystemExit("FAIL: returned to the seed before the expected period")
        if state in seen:
            raise SystemExit(f"FAIL: repeated a state at step {step}")
        seen.add(state)

    if state != SEED or len(seen) != PERIOD:
        raise SystemExit("FAIL: sequence did not complete the expected period")

    print("first states: " + " ".join(f"{value:04X}" for value in [SEED] + first_states))
    print(f"PASS: {len(seen)} non-zero states; seed returned after {PERIOD} advances")


if __name__ == "__main__":
    main()
