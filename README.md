# Virt16 - A 16 bit toy computer

The Virt16 is a virtual 16-bit computer that is designed to be simple and easy to understand.

**3D Cube Rendering Example:**

https://github.com/user-attachments/assets/cc7e20fe-586b-46b8-ade4-8f97befdafab

**Memory Visualizer and Display Output:**
| Memory Map | Console Mode |
| :---: | :---: |
| ![Memory Map](docs/memory.png) | ![Instruction Testbench](docs/test.png) |

## Quick start

Install Rust, a C/C++ toolchain, Meson, Ninja, GLFW and OpenGL development
libraries ([platform instructions](virt16vm/README.md)). From the project root:

```sh
# Dear ImGui is a separate dependency; skip this if already present.
git clone https://github.com/ocornut/imgui.git virt16vm/imgui
git -C virt16vm/imgui switch --detach 5b7feebf
meson setup virt16vm/build virt16vm
meson compile -C virt16vm/build
cargo build --manifest-path virt16as/Cargo.toml

# Assemble an instruction test.
cd programs
../tools/bin/virt16as tests/instructions.asm
cd ..
./virt16vm/build/virt16_vm
```

In the VM, choose **Load ROM**, select `programs/build/instructions.bin`, then open
**Monitor**, switch to **Console** and press **Run**. Reset *before* loading
another ROM. Each test row should say `PASS`.

To compile a C program, initialize the compiler submodule and run:

```sh
git submodule update --init --recursive

# Build the compiler
make -C virt16cc

# Build the assembler
cargo build --manifest-path virt16as/Cargo.toml

# Add them to your PATH
source ./virt16env

# Compile and assemble a C test program
cd programs
virt16cc tests/c_features.c -o c_features_gen.asm
virt16as c_features_gen.asm
```

For Virt16b-M math instructions, pass `-mvirt16b-m` to `virt16cc` when
compiling an existing C program, then assemble it as usual. The default
`-mvirt16b` target keeps compatibility with the original processor.

```sh
virt16cc -mvirt16b-m mandelbrot.c -o mandelbrot.asm
virt16as mandelbrot.asm
```

In Bash or Zsh, `source ./virt16env` adds `chibicc`/`virt16cc`,
`assembler`/`virt16as` and `virt16vm` to your PATH. Both assembler commands
run the Rust assembler built above. Build the VM first, then
run `virt16vm` to open it. Run `virt16deactivate` to restore your PATH.
Load `programs/build/c_features_gen.bin` the same way. The assembler writes its
`.bin`, `.debug` and `.data` files to `build/` in the current directory; use a
simple filename as above. See the [assembler guide](virt16as/README.md) and
[compiler guide](virt16cc/README.md) for details.

## Programs and tests

| Program | Purpose |
|---------|---------|
| `programs/tests/instructions.asm` | Instruction and stack tests |
| `programs/tests/math.asm` | Virt16b-M arithmetic and edge-case tests |
| `programs/tests/io_test.asm` | I/O page, timer and A-register tests |
| `programs/tests/interrupt.asm` | Timer interrupt tests |
| `programs/tests/c_features.c` | C arithmetic, calls, memory and timer tests |
| `programs/hello.asm` | Console example |
| `programs/demo/printf.c` | Formatted output example |
| `programs/demo/strings.c`, `text_manipulation.c` | String manipulation and character classification |
| `programs/demo/allocs.c` | Dynamic memory allocation example |
| `programs/asmcube.asm`, `cube.c` | Animated graphics examples |
| `programs/mandelbrot.c` | Color Mandelbrot explorer |
| `programs/pi.c` | Fixed-point pi approximation |
| `programs/fibonacci.c` | Fibonacci number calculation |
| `programs/demo/long.c` | 32-bit arithmetic example |

For Mandelbrot, compile and assemble `mandelbrot.c` like `c_features.c`, select
Graphics mode, and use the hex keyboard: `2`/`8` pan up/down, `4`/`6` pan
left/right, `5` zooms in, `0` zooms out, and `F` resets the view. Rendering
uses the display's 12-bit RGB colors; zoom stops at a Q10 step of 1, the
smallest representable step.

With the compiler checkout present, `make -C virt16cc test` runs the
compiler tests, examples and assembly tests on the headless VM. The compiler
is a Git submodule: commit and publish its changes separately, then update the
submodule reference in this repository.

## Architecture
- **Word size**: 16 bits (2 bytes)
- **Memory size**: 128KB (65,536 words × 2 bytes)
- **Architecture type**: Von Neumann architecture (program and data share the same memory)

## Memory
- **Words**: 65,536 (2 bytes each)
- **Address range**: 0x0000 - 0xFFFF

## Memory Map
| Range | Purpose |
|-------|---------|
| `0x0000` - `0x28FF` | Program and general data |
| `0x2900` - `0x29FF` | Console character buffer (16x16, default `IO_CON`) |
| `0x3000` - `0x3FFF` | Display memory (default display base) |
| `0x3100` - `0x327F` | Console font (default `IO_FONT`) |
| `0xFF00` - `0xFFFF` | Memory-mapped I/O page |

## Memory-Mapped I/O
Memory-mapped I/O (MMIO) assigns addresses to device registers, so programs
can control peripherals with ordinary `LOAD` and `STORE` instructions. A
device can interpret a write as an action or a read as a request for status.

The table below describes the peripherals implemented by the Virt16 VM; it is
one implementation of the MMIO concept, not a requirement for every possible
device. In assembly, `@import "lib/io.asm"` provides these addresses as
definitions (e.g. `LOAD R0, #%IO_DISP`).

| Address | Name | Description |
|---------|------|-------------|
| `0xFF00` | `IO_DISP` | Display base address (reset: `0x3000`) |
| `0xFF01` | `IO_TIME` | Timer counter, incremented once per instruction |
| `0xFF02` | `IO_TPER` | Timer period; `TIME` resets and the timer fires when `TIME == TPER` (0 = disabled) |
| `0xFF03` | `IO_TVEC` | Timer interrupt vector (address of timer ISR) |
| `0xFF04` | `IO_IVEC` | Input interrupt vector (address of input ISR) |
| `0xFF05` | `IO_IN_DATA` | Input device data; reading it clears `IO_IN_STATUS` and the pending input interrupt |
| `0xFF06` | `IO_IN_STATUS` | Bit 0 set when `IO_IN_DATA` holds unread data |
| `0xFF07` | `IO_UART_TX` | Write the low 8 bits to UART transmit |
| `0xFF08` | `IO_UART_STATUS` | Bit 0: transmit ready (read-only) |
| `0xFF09` | `IO_CON` | Console buffer address (reset: `0x2900`) |
| `0xFF0A` | `IO_FONT` | Console font address (reset: `0x3100`) |

## Registers
- **State Registers**:
  - `PC`: Program Counter (RESERVED)
  - `SP`: Stack Pointer
- **General Purpose Registers**:
  - `R0` - `R15`: General Purpose Registers
  - `A`: General Purpose Register (historically the accumulator)
- **Flag Register**:
  - `Z`: Zero Flag (Set automatically when an arithmetic result is zero)
  - `G`: Greater Than Flag
  - `L`: Less Than Flag
  - `E`: Equal Flag
  - `C`: Carry / Borrow Flag
  - `I`: Interrupt Enable Flag (set by EI, cleared by DI or on interrupt entry)

## Instruction Set
- **OPCODE**: 5 bits (0x00 - 0x1F)
- **REGISTER**: 5 bits (`R0`-`R15` = 0x00 - 0x0F, `SP` = 0x10, `A` = 0x11)
- **IMMEDIATE**: 16 bits (0x0000 - 0xFFFF)
- **Instruction Size**: every instruction is exactly 2 words (32 bits)

### Instructions
- `LOAD X, #imm`: Load immediate value into register X
- `LOAD X, Y`: Load from memory at the address held in Y into X
- `STORE X, Y`: Store register Y into memory at the address held in X
- `MOV X, Y`: Move value from Y to X
- `INC X`: Increment X by 1
- `DEC X`: Decrement X by 1
- `ADD X, Y, Z`: Add Y and Z, store result in register X; sets C on overflow, Z if result is zero
- `SUB X, Y, Z`: Subtract Z from Y, store result in register X; sets C on borrow, Z if result is zero
- `AND X, Y, Z`: Bitwise AND Y and Z and store in X
- `OR X, Y, Z`: Bitwise OR Y and Z and store in X
- `XOR X, Y, Z`: Bitwise XOR Y and Z and store in X
- `NOT X, Y`: Bitwise NOT Y and store in X
- `SHL X, Y, Z`: Shift Y left by Z bits and store in X
- `SHR X, Y, Z`: Shift Y right by Z bits and store in X
- `CMP X, Y`: Compare X and Y; resets E/G/L then sets the appropriate flag
- `JMP addr`: Jump to address
- `JZ addr`: Jump if zero
- `JE addr`: Jump if equal
- `JNE addr`: Jump if not equal
- `JG addr`: Jump if greater
- `JL addr`: Jump if less
- `JC addr`: Jump if carry flag is set
- `CALL addr`: Call subroutine
- `RET`: Return from subroutine
- `PUSH X`: Push value from register onto stack
- `POP X`: Pop value from stack into register
- `HLT`: Halt the program
- `NOP`: No Operation
- `EI`: Enable interrupts (sets I flag)
- `DI`: Disable interrupts (clears I flag)
- `RETI`: Return from interrupt (like RET, but also sets I flag)

### Extended arithmetic (Virt16b-M)

The `MATHXT` opcode `0x1F` encodes register-only operations as
`[opcode:5][X:5][Y:5][Z:5][operation:12]`:

| Instruction | Operation code | Result in X |
|-------------|----------------|-------------|
| `MUL X, Y, Z` | 0 | Low 16 bits of Y × Z |
| `MULH X, Y, Z` | 1 | High 16 bits of signed Y × Z |
| `MULHU X, Y, Z` | 2 | High 16 bits of unsigned Y × Z |
| `DIV X, Y, Z` / `DIVU X, Y, Z` | 3 / 4 | Signed / unsigned quotient |
| `REM X, Y, Z` / `REMU X, Y, Z` | 5 / 6 | Signed / unsigned remainder |

These instructions leave flags unchanged. Signed division rounds toward zero;
the remainder has the dividend's sign. Division by zero yields `0xFFFF` for
the quotient and the dividend for the remainder. Signed `0x8000 / -1` yields
`0x8000` with remainder zero. Other operation codes halt like `HLT`. Load
constants into registers before using these instructions.

## Virtual Machine

#### Graphics
- **Display**: 32x32 each address is a pixel color, 16 bits.
- **Total Pixels**: 32x32 = 1024 pixels
- **VRAM**: 2048 bytes (1024 pixels * 2 bytes per pixel)

#### Console
- **Grid**: 16x16 grid of text
- **Console buffer**: 256 words, one ASCII code each, at the address in `IO_CON` (default `0x2900`)
- **Font**: 4 words per glyph, ASCII 32-127, at the address in `IO_FONT` (default `0x3100`)

The Monitor tab's Toggle button switches between graphics and console views.
This is a VM display choice, not a program-controlled hardware mode.

#### Acknowledgements

This project incorporates portions of the [Dear ImGui](https://github.com/ocornut/imgui) library and the [imgui_memory_editor](https://github.com/ocornut/imgui_club/blob/main/imgui_memory_editor/imgui_memory_editor.h). We would like to express our gratitude to Omar Cornut and all ImGui contributors for providing these excellent tools for the development community.

## Versions
- **virt16a** (tag `virt16a`): the original architecture. The display base, timer, interrupt vectors and peripherals (`DISP`, `TIME`, `TPER`, `TVEC`, `KVEC`, `P1`-`P4`) are special registers inside the CPU register file, and input is delivered through `P1`.
- **virt16b** (current, tag `virt16b`): peripherals move out of the register file into a memory-mapped I/O page at `0xFF00`. The CPU keeps only `R0`-`R15`, `SP` and `A`, which makes the design simpler to implement in hardware (e.g. on an FPGA) and lets new devices be added without changing the CPU. Programs written for virt16a must be updated: register names such as `DISP` or `TPER` are replaced by `LOAD` / `STORE` to the I/O addresses, and `A` is re-encoded as `0x11`.
- **virt16b-m** (in development): extends virt16b with multiplication and division instructions while retaining 32-bit instructions and compatibility with virt16b programs.

virt16a was mostly written by hand in 2023, apart from a few snippets. virt16b was developed with AI assistance.
