# SDSEC Setup Demo

This repository demonstrates the setup for SDSEC using the following submodules:
- `riscv-openocd-security`
- `riscv-isa-sim-sdsec`
- `riscv-pk`

## Setup

To clone the repository and initialize submodules:

```bash
git clone --recurse-submodules <repository-url>
```

Or if you have already cloned the repository:

```bash
git submodule update --init --recursive
```

## Prerequisites

Ensure you have the RISC-V GNU Toolchain installed and the `RISCV` environment variable set to your toolchain installation path.

```bash
export RISCV=/path/to/riscv/toolchain
export PATH=$PATH:$RISCV/bin
```

You will also need:
- Standard build tools (autoconf, automake, libtool, make, etc.).
- `riscv64-unknown-elf-gdb` (usually part of the RISC-V GNU Toolchain).

## Build Instructions

### 1. Build OpenOCD (`riscv-openocd-security`)

```bash
cd riscv-openocd-security
./bootstrap
./configure --prefix=$RISCV --enable-remote-bitbang --enable-jtag_vpi
make
make install
cd ..
```

### 2. Build Spike (`riscv-isa-sim-sdsec`)

```bash
cd riscv-isa-sim-sdsec
mkdir build
cd build
../configure --prefix=$RISCV
make
make install
cd ../..
```

### 3. Build Proxy Kernel (`riscv-pk`)

```bash
cd riscv-pk
mkdir build
cd build
../configure --prefix=$RISCV --host=riscv64-unknown-elf
make
make install
cd ../..
```

### 4. Build Test Application

Navigate to the test application directory:

```bash
cd tests/application
```

The application can be built in two modes:

1.  **Bare-metal (M-mode)**:
    ```bash
    make all
    ```
    This generates `a.out`.

2.  **User-mode (U-mode) with Proxy Kernel**:
    ```bash
    make pk_elf
    ```
    This generates `a.pk.out`.
    
    cd ../..

## Running the Demo

This demo involves running the Spike simulator (as a target), OpenOCD (as a debug server), and a GDB client or other debug tools.

### 1. Launch Spike Simulator

Start Spike in debug mode, listening for remote bit-bang connections on port 2345 (default).

**For Bare-metal (M-mode):**

```bash
spike --rbb-port=2345 --isa=rv64g_sdsec tests/application/a.out
```

**For User-mode (with pk):**

```bash
spike --rbb-port=2345 --isa=rv64g_sdsec pk tests/application/a.pk.out
```

*   `--rbb-port=2345`: Sets the remote bit-bang port to 2345.
*   `--isa=rv64g_sdsec`: Sets the ISA string to include the `sdsec` extension.

#### Configuring SDSEC controls

Before launching Spike, you can set environment variables to initialize the `MDBGEN` and `msdcfg` CSRs for testing purposes.

The `msdcfg` register uses the following temporary field allocation:
- `MSDCFG_SDETRCALW` (0x80)
- `MSDCFG_VSDEDBGALW`(0x100)
- `MSDCFG_UDEDBGALW` (0x200)

**Example Configuration:**

To enable Supervisor debug allow bits:

```bash
export RISCV_MSDCFG_INIT=0x80  
```

### 2. Launch OpenOCD

Open a new terminal window and launch OpenOCD using the provided configuration file.

```bash
openocd -f tests/config/spike.cfg
```

### 3. Connect GDB

You can now connect a RISC-V GDB client to OpenOCD. Select the ELF file corresponding to your build mode (`a.out` or `a.pk.out`).

**For Bare-metal:**

```bash
riscv64-unknown-elf-gdb tests/application/a.out -ex "target remote localhost:3333"
```

**For User-mode (with pk):**

```bash
riscv64-unknown-elf-gdb tests/application/a.pk.out -ex "target remote localhost:3333"
```

## Supported GDB Commands

Once connected via GDB, you can perform standard debug operations.

**Read/Write General Purpose Registers (GPR):**

```gdb
info registers      # List all integer registers
p $t0               # Print value of register t0
set $t0 = 0x123     # Set register t0 to 0x123
```

**Get PC and Privilege Mode:**

```gdb
p $pc               # Print current Program Counter
p $priv             # Print current privilege mode 
```

**Read/Write CSRs (with debug access privilege):**

```gdb
p $mstatus           # Print mstatus CSR
set $mstatus = 0x... # Write mstatus CSR
```

**Read/Write Memory (Virtual Address):**

```gdb
p var_name          # Print value of variable 'var_name'
set var_name = 10   # Set value of variable 'var_name'
```

**Execution Control:**

```gdb
si                  # Single step instruction
s                   # Single step a line
c                   # Continue execution
monitor halt        # Issue halt request via OpenOCD
```

**Hardware Breakpoints:**

If M-mode is debug allowed:

```gdb
hbreak func_name  # Set hardware breakpoint at func_name
```

**Security Status Check:**

```gdb
monitor riscv security [status|faults|ack_faults]  # Check SDSEC security status/reported faults and acknowledge the faults
```

## Demo

![Demo](images/demo.gif)
