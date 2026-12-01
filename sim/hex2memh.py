#!/usr/bin/env python3
"""Convert space/newline-separated hex ciphertext bytes into a 256-byte
length-prefixed .memh file for ct_mem simulation."""

import argparse
import re
import sys
from pathlib import Path


def parse_hex_bytes(text: str) -> list[int]:
    tokens = re.findall(r"[0-9a-fA-F]{1,2}", text.replace("0x", " ").replace("0X", " "))
    return [int(tok, 16) for tok in tokens]


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Convert hex ciphertext bytes to length-prefixed 256-byte .memh"
    )
    parser.add_argument(
        "bytes",
        nargs="*",
        help="Hex bytes (e.g. '56 C1 D4 ...'). If omitted, reads from stdin.",
    )
    parser.add_argument(
        "-o", "--output",
        type=Path,
        default=None,
        help="Output .memh file path (default: stdout)",
    )
    args = parser.parse_args()

    raw = " ".join(args.bytes) if args.bytes else sys.stdin.read()
    data = parse_hex_bytes(raw)
    if not data:
        print("Error: no hex bytes provided.", file=sys.stderr)
        return 1
    if len(data) > 255:
        print(f"Error: ciphertext too long ({len(data)} bytes, max 255).", file=sys.stderr)
        return 1

    mem = [len(data)] + data + [0] * (255 - len(data))
    output_text = "\n".join(f"{b:02X}" for b in mem) + "\n"

    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(output_text, encoding="ascii")
    else:
        sys.stdout.write(output_text)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
