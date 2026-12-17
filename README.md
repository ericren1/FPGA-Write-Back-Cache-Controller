# FPGA Write-Back Cache Controller

A direct-mapped, write-back cache controller designed in VHDL and implemented on a Xilinx Spartan-3E FPGA as part of the **COE 758 – Digital Systems Engineering** course.

The project explores memory hierarchy design, hardware control logic, cache replacement policies, and FPGA-based verification.

[View Project Report](docs/COE758-Project-1.docx)

## Overview

The cache controller acts as an intermediary between a CPU and main memory, managing read and write requests while maintaining data consistency through a write-back and write-allocate policy.

The design incorporates a 21-state finite state machine (FSM) to coordinate cache lookups, memory transfers, dirty block eviction, and transaction completion.

## Technical Specifications

| Parameter | Specification |
|---|---|
| Hardware Description Language | VHDL |
| FPGA | Xilinx Spartan-3E |
| Development Environment | Xilinx ISE |
| Hardware Verification | Xilinx ChipScope |
| Cache Architecture | Direct-Mapped |
| Write Policy | Write-Back, Write-Allocate |
| Cache Capacity | 256 Bytes |
| Cache Lines | 8 |
| Block Size | 32 Bytes |
| Address Width | 16 Bits |
| Data Width | 8 Bits |
| Controller FSM | 21 States |
| Main Memory Model | 2 KB |

## System Architecture

The system consists of five primary components.

| Module | Function |
|---|---|
| `cache_top` | Integrates the CPU, cache controller, memory modules, and debugging interfaces |
| `CPU_gen` | Generates predefined CPU read and write transactions |
| `cache_controller` | Manages cache operations, metadata, and memory transfers |
| `SRAM` | Implements cache data storage using FPGA Block RAM |
| `SDRAMController` | Models main memory for cache fills and write-back operations |

## Address Organization

Each 16-bit CPU address is divided into three fields.

| Field | Address Bits | Width | Purpose |
|---|---|---|---|
| Tag | [15:8] | 8 bits | Identifies the stored memory block |
| Index | [7:5] | 3 bits | Selects one of eight cache lines |
| Offset | [4:0] | 5 bits | Selects a byte within a cache block |

Each cache line maintains a tag, valid bit, and dirty bit to determine cache availability and replacement requirements.

## Cache Operations

### Read Hit
- Validates the stored tag and valid bit.
- Retrieves the requested byte from Block RAM.
- Returns data to the CPU without accessing main memory.

### Write Hit
- Updates the requested byte in Block RAM.
- Sets the dirty bit to indicate modified data.
- Defers main memory updates until eviction.

### Clean Miss
- Retrieves the requested 32-byte block from main memory.
- Updates the cache tag and metadata.
- Completes the original CPU request.

### Dirty Miss
- Writes the modified 32-byte block back to main memory.
- Retrieves the newly requested block.
- Updates cache metadata and completes the CPU request.

## Finite State Machine

The controller implements 21 internal states grouped into eight observable operational phases.

| Debug Code | Operation |
|---|---|
| 0 | Idle |
| 1 | Cache Lookup |
| 2 | Read Hit |
| 3 | Write Hit |
| 4 | Miss Handling |
| 5 | Dirty Block Write-Back |
| 6 | Cache Block Fill |
| 7 | Transaction Completion |

Dedicated setup and wait states accommodate synchronous memory access latency and coordinate data transfers between memory components.

## Hardware Verification

The design was synthesized and implemented on a Xilinx Spartan-3E FPGA. Hardware behavior was verified using Xilinx ChipScope Integrated Logic Analyzer (ILA).

The verification process covered:

- Read and write cache hits
- Clean and dirty cache misses
- Tag comparison and metadata updates
- 32-byte block transfers
- Memory read and write sequencing
- CPU request and ready handshaking

### Memory Transfer Analysis

| Operation | Main Memory Reads | Main Memory Writes | Total Transfers |
|---|---:|---:|---:|
| Read Hit | 0 | 0 | 0 |
| Write Hit | 0 | 0 | 0 |
| Clean Miss | 32 | 0 | 32 |
| Dirty Miss | 32 | 32 | 64 |

ChipScope waveform captures confirmed the expected transaction ordering, with cache hits requiring no main memory transfers and dirty misses requiring both write-back and block replacement.

Detailed waveform captures, state diagrams, and verification results are available in the project report.

## Repository Structure

    fpga-cache-controller/
    ├── README.md
    ├── rtl/
    │   ├── cache_top.vhd
    │   ├── cache_controller.vhd
    │   ├── SRAM.vhd
    │   └── SDRAMController.vhd
    └── docs/
        └── COE758-Project-1.docx

## Tools and Technologies

- VHDL
- Xilinx ISE
- Xilinx Spartan-3E FPGA
- Xilinx ChipScope ILA
- FPGA Block RAM

## Implementation Notes

The repository contains the core VHDL source modules and project documentation. Reproducing the original FPGA implementation requires the corresponding CPU stimulus generator, Xilinx-generated Block RAM and ChipScope IP cores, and board-specific constraints.

The main memory subsystem uses a synchronous memory model for evaluating cache controller behavior.

## Engineering Concepts

- RTL Design
- Computer Architecture
- Memory Hierarchy
- Finite State Machines
- Cache Coherency Metadata
- Synchronous Digital Logic
- FPGA Implementation
- Hardware Debugging and Verification
