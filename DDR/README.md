# DDR Memory Controller Using Verilog

## Overview

This project implements a simplified **DDR Memory Controller** using Verilog HDL.

The controller provides an interface between a user logic system and a DDR-style memory device. It manages initialization, read operations, write operations, memory addressing, and basic timing control.

This project is intended for educational purposes and demonstrates the fundamental concepts used in DDR memory controllers.

## Features

* Verilog HDL implementation
* Synchronous design
* DDR memory initialization
* Read operation
* Write operation
* Row and column address handling
* Busy signal
* Read-data-valid signal
* Finite State Machine (FSM) based controller
* Testbench included
* Simulation expected output included

## Controller Architecture

```text
             User Logic
                 |
        +------------------+
        | DDR Controller   |
        |                  |
        |  Initialization  |
        |  Read Control    |
        |  Write Control   |
        |  Address Control |
        +------------------+
          |      |      |
        ADDR    DATA   CTRL
          |      |      |
        +------------------+
        |    DDR Memory    |
        +------------------+
```

## Controller Interface

| Signal     | Direction | Description              |
| ---------- | --------- | ------------------------ |
| clk        | Input     | System clock             |
| reset      | Input     | Active-high reset        |
| init_done  | Output    | Initialization completed |
| write_req  | Input     | Write request            |
| read_req   | Input     | Read request             |
| address    | Input     | Memory address           |
| write_data | Input     | Data to be written       |
| read_data  | Output    | Data read from memory    |
| ready      | Output    | Controller ready         |
| busy       | Output    | Controller busy          |
| read_valid | Output    | Read data is valid       |

## FSM States

The controller uses the following states:

```text
RESET
  |
  v
INIT
  |
  v
IDLE
 /  \
v    v
WRITE READ
 |     |
 v     v
WAIT  WAIT
  \   /
   v v
  IDLE
```

## Memory Organization

For this educational implementation, the memory is modeled internally using a Verilog array.

```text
Address
   |
   +---- Row Address
   |
   +---- Column Address
```

The design uses a small memory array so that it can easily be simulated using tools such as Icarus Verilog, ModelSim, QuestaSim, or Vivado.

## Write Operation

A write transaction follows these basic steps:

1. User asserts `write_req`.
2. Controller accepts the address and write data.
3. Controller enters the WRITE state.
4. Data is stored in the simulated DDR memory.
5. Controller returns to IDLE.
6. `busy` is deasserted.

## Read Operation

A read transaction follows these steps:

1. User asserts `read_req`.
2. Controller accepts the address.
3. Controller enters the READ state.
4. Memory data is retrieved.
5. `read_data` is updated.
6. `read_valid` is asserted.
7. Controller returns to IDLE.

## Example

A testbench performs:

```text
WRITE address 10 = 0xA5A5A5A5
READ  address 10
```

Expected result:

```text
Read Data = 0xA5A5A5A5
```

## Simulation

### Using Icarus Verilog

Compile:

```bash
iverilog -o ddr_sim src/ddr_memory_controller.v tb/tb_ddr_memory_controller.v
```

Run:

```bash
vvp ddr_sim
```

### GTKWave

If waveform dumping is enabled:

```bash
gtkwave ddr_controller.vcd
```

## Expected Simulation Result

```text
DDR Memory Controller Simulation Started
Initialization Complete
WRITE: Address = 10, Data = A5A5A5A5
WRITE Completed
READ: Address = 10
READ Completed
READ DATA = A5A5A5A5
TEST PASSED
Simulation Completed
```

## Applications

DDR memory controllers are used in:

* CPUs
* GPUs
* FPGAs
* Embedded systems
* Networking devices
* High-performance computing systems
* SoCs

## Future Improvements

This educational controller can be extended with:

* DDR2/DDR3/DDR4 command protocols
* Burst transfers
* Row activation and precharge
* Refresh management
* Read/write turnaround timing
* Bank management
* AXI interface
* ECC support
* Multiple memory banks
* DQS generation and capture
* PHY interface
* FPGA implementation

## Conclusion

This project demonstrates the basic architecture and operation of a DDR memory controller using Verilog HDL. The FSM-based implementation provides a simple platform for learning memory-controller design, RTL coding, and simulation based verification.