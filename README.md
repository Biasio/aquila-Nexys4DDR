# Aquila RISC-V SoC — Digilent Nexys A7-100T Port

Fork of the [Aquila 32-bit RISC-V (RV32IMA) SoC](https://github.com/eisl-nctu/aquila-cpu-RISCV32) adapted for the **Digilent Nexys A7-100T** (`xc7a100tcsg324-1`).

For core microarchitecture, memory map, and peripheral details, see the upstream repository and [`docs/`](docs/).

## Additions to Upstream

* **`hw/build_xc7a100tcsg324-1.tcl`** — Vivado batch build script targeting `xc7a100tcsg324-1` with an entry-point guard so parent SoC projects can `source` it directly.
* **`hw/Makefile`** — Headless synthesis/implementation, JTAG SRAM programming, and Quad-SPI flash targets.
* **`sw/scripts/uart_upload.py`** — Zero-dependency Python uploader to send compiled `.elf` binaries to `uartboot` over UART (115200 8N1) and stream serial output.

## Hardware Build & Flashing

Requires `vivado` and `openFPGALoader` in your `PATH`. Outputs are written to `hw/build/vivado/aquila_soc.bit`.

```bash
cd hw
make                # Build bitstream (alias for make build)
make rebuild        # Clean build artifacts and regenerate bitstream
make flash          # Load bitstream into FPGA SRAM (volatile)
make flash-persist  # Write bitstream to QSPI flash
make clean          # Remove build directories and Vivado logs

```

Makefile defaults (`VIVADO=vivado`, `BOARD=nexys_a7_100`, `LOADER=openFPGALoader -b $(BOARD)`, `LOADER_FLAGS="--enable-quad -f -r --verify"`) can be overridden on the command line, e.g.:

```bash
make VIVADO="vivado-vm exec vivado"

```

## Building & Uploading Software

Requires a bare-metal `riscv32-unknown-elf` toolchain (`rv32ima` / `ilp32`) pointed to by the env var `RISCV`:

```bash
RISCV=/usr make -C sw/Dhrystone
python3 sw/scripts/uart_upload.py /dev/ttyUSB1 sw/Dhrystone/dhry.elf

```

## License

Retains the upstream BSD-3-Clause LICENSE.

```
