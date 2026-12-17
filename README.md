# FPGA Write-Back Cache Controller

**COE 758 – Digital Systems Engineering · Project 1 · Toronto Metropolitan University**

I built this direct-mapped cache controller in VHDL for the Xilinx Spartan-3E FPGA as part of COE 758. Its 21-state controller handles byte reads and writes through a 256-byte Block RAM cache. On a conflict, it preserves modified data by writing back the old line before loading its replacement.

[Download the project report (Word)](docs/COE758-Project-1.docx) · [View the controller RTL](rtl/cache_controller.vhd)

The report includes the design diagrams, ChipScope waveforms and VHDL appendix. The four files in [rtl/](rtl/) are the source listings extracted from that appendix. This repository documents the course implementation. The original CPU stimulus generator, generated Xilinx cores and board constraints are required to rebuild it.

## Architecture

`CPU_gen` issues eight predetermined requests. `cache_top` connects the request generator to `cache_controller`, the `SRAM` wrapper around Block RAM, the `SDRAMController` memory model and ChipScope debug cores.

| Address field | Bits | Purpose |
| --- | --- | --- |
| Tag | 15–8 | Identifies the memory block held in the selected line |
| Index | 7–5 | Selects one of eight lines |
| Offset | 4–0 | Selects one of 32 bytes in the line |

Each line stores a tag, a valid bit and a dirty bit. A hit requires a valid line and a matching tag. The dirty bit determines whether eviction requires a write-back.

## Request handling

The 21-state finite state machine latches the CPU request, lowers `CPU_RDY` and checks the selected line. Separate setup and wait states account for synchronous memory reads. On a miss, the controller fills the line before completing the original operation, including on a write miss.

| Request | Controller action | Backing memory transfers |
| --- | --- | --- |
| Read hit | Return the selected byte from Block RAM | 0 |
| Write hit | Update the byte and mark the line dirty | 0 |
| Invalid or clean miss | Fetch the requested line | 32 reads |
| Dirty miss | Write back the old line, then fetch the new line | 32 writes + 32 reads |

The interface transfers one byte per strobe. The counts above measure transfers, not clock cycles.

### Why the stored tag matters

Addresses `0x0024` and `0x0124` both select line 1, byte 4. If a write to `0x0024` leaves that line dirty, a subsequent read of `0x0124` must first preserve the modified data. The controller uses the **stored tag** to write back `0x0020–0x003F`, then uses the **requested tag** to load `0x0120–0x013F`.

## Hardware verification

ChipScope ILA captures documented read hits, write hits, clean write misses and dirty read misses. The controller groups its 21 internal states into eight debug codes for waveform inspection.

| Code | Phase | Signal to inspect |
| --- | --- | --- |
| 0–1 | Idle and lookup | CPU address, `CPU_CS`, `CPU_WR_RD` |
| 2–3 | Read or write hit | `SRAM_WEN` distinguishes writes |
| 4 | Miss check | Next phase selects write-back or fill |
| 5 | Write-back | `MEM_STRB` pulses with `MEM_WR_RD = 1` |
| 6 | Fill | `MEM_STRB` pulses with `MEM_WR_RD = 0` and repeated `SRAM_WEN` activity |
| 7 | Finish | `CPU_RDY` returns high |

To inspect a dirty eviction, trigger on debug code 5 and capture through code 7. Check that all 32 write strobes precede the 32 read strobes. A clean miss skips code 5.

## Reproduction and scope

The original hardware setup uses Xilinx ISE, Spartan-3E and ChipScope. A complete build requires the VHDL modules above, the CPU stimulus generator, matching Block RAM and ICON/ILA/VIO cores, and board constraints. Select `cache_top` as the implementation top level. The report's VHDL appendix alone is insufficient for a standalone board build.

The backing store is a 2 KiB synchronous memory model initialized to `0xAA`. It uses address bits 10–0, so addresses separated by 2 KiB alias. Use addresses within the first 2 KiB for distinct test locations. The design exercises cache protocol behavior without implementing a physical SDRAM interface.
