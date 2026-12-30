#!/usr/bin/env python3

"""virt16 .bin (little-endian 16-bit words) -> $readmemh hex text."""
import sys

def main() -> int:
    if len(sys.argv) != 3:
        print("usage: bin2hex.py input.bin output.hex")
        return 2
    data = open(sys.argv[1], "rb").read()
    if len(data) % 2:
        print("error: odd byte count, not whole 16-bit words")
        return 1
    words = [data[i] | (data[i + 1] << 8) for i in range(0, len(data), 2)]
    if len(words) > 65536:
        print(f"error: {len(words)} words > 65536 memory")
        return 1
    with open(sys.argv[2], "w") as f:
        for w in words:
            f.write(f"{w:04x}\n")
    return 0

if __name__ == "__main__":
    sys.exit(main())
