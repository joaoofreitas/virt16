#pragma once

namespace Virt16
{

constexpr int MEMORY_SIZE = 65536;

/// Human-readable names for each register, indexed by Registers enum value.
constexpr const char* register_names[] = {
    "R0", "R1", "R2", "R3", "R4", "R5", "R6", "R7", "R8", "R9", "R10", "R11", "R12", "R13", "R14", "R15", "SP", "A"};

/// Reset values for memory-mapped I/O registers. (VM Specific)
constexpr unsigned short DISP_RESET = 0x3000;
constexpr unsigned short CON_RESET = 0x2900;
constexpr unsigned short FONT_RESET = 0x3100;

/// CPU register indices used to address the registers array.
enum Registers
{
    R0,  // general purpose
    R1,  // general purpose
    R2,  // general purpose
    R3,  // general purpose
    R4,  // general purpose
    R5,  // general purpose
    R6,  // general purpose
    R7,  // general purpose
    R8,  // general purpose
    R9,  // general purpose
    R10, // general purpose
    R11, // general purpose
    R12, // general purpose
    R13, // general purpose
    R14, // general purpose
    R15, // general purpose
    SP,  // stack pointer
    A,   // general purpose (historically the accumulator)
    REGISTER_COUNT
};

/// Memory-mapped I/O addresses. Peripherals live in the I/O page at 0xFF00-0xFFFF.
enum IoAddress : unsigned short
{
    IO_DISP = 0xFF00,        // display base address in VRAM (reset: 0x3000)
    IO_TIME = 0xFF01,        // timer counter, incremented once per instruction
    IO_TPER = 0xFF02,        // timer period: TIME resets and fires when TIME == TPER; 0 = disabled
    IO_TVEC = 0xFF03,        // timer interrupt service routine address
    IO_IVEC = 0xFF04,        // input interrupt service routine address
    IO_IN_DATA = 0xFF05,     // input device data; a LOAD from here clears IO_IN_STATUS and the pending interrupt
    IO_IN_STATUS = 0xFF06,   // bit 0 set when IO_IN_DATA holds unread data
    IO_UART_TX = 0xFF07,     // write low byte to UART
    IO_UART_STATUS = 0xFF08, // bit 0: transmit ready (read-only)
    IO_CON = 0xFF09,         // console character buffer address (reset: 0x2900)
    IO_FONT = 0xFF0A,        // console font address (reset: 0x3100)
};

/// 5-bit opcode values packed into bits 31–27 of each 32-bit instruction.
/// Instruction layout: [OPCODE:5][X:5][Y:5][Z:5][IMM/ADDR:16] - big-endian, MSB first.
enum Opcode : unsigned char
{
    LOAD_IMM = 0x00,
    LOAD_ADDR = 0x01,
    STORE_ADDR = 0x02,
    MOV = 0x03,
    INC = 0x04,
    DEC = 0x05,
    ADD = 0x06,
    SUB = 0x07,
    AND = 0x08,
    OR = 0x09,
    XOR = 0x0A,
    NOT = 0x0B,
    SHL = 0x0C,
    SHR = 0x0D,
    CMP = 0x0E,
    JMP = 0x0F,
    JZ = 0x10,
    JE = 0x11,
    JNE = 0x12,
    JG = 0x13,
    JL = 0x14,
    CALL = 0x15,
    RET = 0x16,
    PUSH = 0x17,
    POP = 0x18,
    HLT = 0x19,
    NOP = 0x1A,
    JC = 0x1B,
    EI = 0x1C,
    DI = 0x1D,
    RETI = 0x1E,
    MATHXT = 0x1F
};

enum MathXtOpcode : unsigned char
{
    MATHXT_MUL = 0x00,
    MATHXT_MULH = 0x01,
    MATHXT_MULHU = 0x02,
    MATHXT_DIV = 0x03,
    MATHXT_DIVU = 0x04,
    MATHXT_REM = 0x05,
    MATHXT_REMU = 0x06,
    MATHXT_LEN
};

class virt16
{
  public:
    unsigned short memory[MEMORY_SIZE]{};
    unsigned short registers[32]{}; // sized to the 5-bit register field; only REGISTER_COUNT are defined
    unsigned short pc = 0;

    // CPU flags — z is auto-set by arithmetic ops (INC, DEC, ADD, SUB)
    bool z = false; // zero
    bool g = false; // greater
    bool l = false; // less
    bool e = false; // equal
    bool c = false; // carry / borrow
    bool i = false; // interrupts enabled

    bool timer_pending = false;
    bool input_pending = false;

    /// Constructs the VM in its reset state.
    virt16()
    {
        reset();
    }
    ~virt16() = default;

    /// Resets the VM: zeroes all memory, registers, PC, and flags, then sets I/O reset values.
    void reset();

    /// Fetches and executes the 32-bit instruction at PC, then advances PC by 2.
    void step();

    /// Loads a flat binary program from disk into VM memory starting at address 0.
    /// @param program path to the .bin file
    void load_program(const char* program) noexcept;

    /// Starts continuous execution mode without blocking the caller.
    void start();

    /// Executes up to max_steps while in continuous execution mode.
    /// @param max_steps maximum instructions to execute this call
    void run_for_steps(unsigned int max_steps);

    /// Returns whether continuous execution mode is active.
    /// @return true if the VM is currently running
    bool is_running() const;

    /// Signals the VM to stop after the current step completes.
    void stop();

    /// Latches a value from the input device and raises the input interrupt.
    /// @param value data word made visible at IO_IN_DATA
    void input(unsigned short value);

  private:
    /// Writes a CPU word, including memory-mapped peripheral side effects.
    /// @param address word address
    /// @param value word to write
    void write_word(unsigned short address, unsigned short value);

    bool running = false;
};

} // namespace Virt16
