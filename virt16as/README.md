# Virt16 Assembler

`virt16as` assembles Virt16 programs into ROMs for the VM.

This program substitutes for the original Python assembler, which is now deprecated.

## Build and run

```sh
cargo build
cargo run -- ../programs/hello.asm
```

Alternatively, after `cargo build`, source `../virt16env` in Bash or Zsh to
make `virt16as` and its `assembler` alias available on your `PATH`. Run
`virt16deactivate` to restore your previous `PATH`.

By default, output goes to `build/` in the current working directory. To choose
the binary's path instead:

```sh
cargo run -- ../programs/tests/instructions.asm -o build/instructions.bin
```

`--output` also works in place of `-o`. Use a `.bin` extension for the binary.
The assembler creates the output directory if needed and writes:

| File | Contents |
|------|----------|
| `<name>.bin` | Binary ROM to load into the VM |
| `<name>.debug` | Expanded instructions, one per line, for the VM debug panel |
| `<name>.data` | Human-readable routine addresses and placed-data summary |

Load the `.bin` file in the VM. For `hello.asm`, switch the monitor to Console
mode and run the program.

To run the assembler tests:

```sh
cargo test
```

## Assembly syntax

```asm
; Comments begin with a semicolon.
@define VALUE 0x0042

@macro LOAD_VALUE [reg, value]
    LOAD reg, value
@endmacro

.main:
    @LOAD_VALUE R1, #%VALUE
    JMP .done

.done:
    HLT
```

Instructions belong to routines whose labels start with `.` and end with `:`.
`.main` is required and is placed at word address `0x0000`, even if it appears
later in the source. Other routines follow in source order. Forward references
are supported. Each instruction occupies two 16-bit words.

Registers are `R0`–`R15`, `SP`, and `A`. Immediate operands use `#`, as in
`LOAD R1, #42`; `LOAD R1, R2` loads from the memory address in `R2`. See the
[instruction set](../README.md#instruction-set) for the full list.

Instruction numbers are decimal by default; `0x` and `0b` prefixes specify
hexadecimal and binary. Values must fit in 16 bits.

### Imports, definitions, and macros

```asm
@import "lib/io.asm"
@define COUNT 10

@macro SET [reg, value]
    LOAD reg, value
@endmacro

.main:
    @SET R0, #%COUNT
    HLT
```

Imports are resolved relative to the importing file. Each file is imported
once, and import cycles are reported as errors. Definitions are referenced
with `%NAME`; use `#%NAME` for an immediate. Macro arguments replace matching
parameters in the macro body.

### Placed data

```asm
.PLACE 0x2900 "Hello"
.PLACE 0x3100 [0x1234, 0x5678, .main]
```

`.PLACE` writes data at a 16-bit **word** address. Strings occupy one word per
character and have no automatic terminator. Arrays can span lines and contain
routine labels. Addresses and array numbers are hexadecimal by default, unlike
instruction operands; `0x` and `0b` prefixes are also supported. Unwritten gaps
are zero-filled, and overlapping or out-of-range writes are errors.

## How it works

`src/assembler.rs` keeps the stages in order: load and tokenize source files
while expanding imports, preprocess definitions and macros, parse routines
and data, assign routine addresses, then encode the ROM. `src/main.rs` handles
the command line and writes the output files; tests live in
`src/assembler_tests.rs`.
