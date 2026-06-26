## What this project does

Implements a complete APB (Advanced Peripheral Bus) system from scratch — master, slave, address decoder, and response multiplexer — and integrates them into a top-level with 2 slaves. This is the bus protocol used in AMBA SoCs to connect low-speed peripherals.

APB protocol — how it works

Every APB transfer has exactly two phases:

Setup phase: Master asserts PSEL, puts address on PADDR, sets PWRITE, puts data on PWDATA (for writes). PENABLE stays LOW.

Enable (Access) phase: Master asserts PENABLE. The slave performs the operation (write to memory, or return read data on PRDATA). Slave asserts PREADY when done.

Clock:     __|‾|__|‾|__|‾|__

PSEL:      ___|‾‾‾‾‾‾‾‾‾|__

PENABLE:   _________|‾‾‾|__

PREADY:    _________|‾‾‾|__   (slave asserts when ready)

## Master (master.v and master_rw.v)

Two master implementations are provided:

master.v — Write-only master. 3-state FSM: IDLE → SETUP → ACCESS.

master_rw.v — Full read/write master. Same 3-state FSM but also:

Captures prdata into rdata_out on the ACCESS clock edge when pready=1 and it's a read

Latches sel in the SETUP state to hold the correct slave select through ACCESS

Returns rdata_out as a registered output

## slave

Contains a 1024-word 32-bit memory (mem[1023:0]). In the ACCESS phase:

Write: mem[addr_lat] <= pwdata

Read: prdata <= mem[addr_lat] (registered, available next cycle)

addr_lat captures paddr during the SETUP phase so it remains stable through ACCESS.

## decoder

Takes pselx from the master and routes it to either psel_1 or psel_2:

pselx=0 → Slave 1 selected

pselx=1 → Slave 2 selected

## multiplexer
Routes prdata and pready from the selected slave back to the master based on pselx.

Top-level (apb_top.v)

Connects master_rw, decoder, multiplexer, and 2 slave instances.

## File structure

master.v        — Write-only APB master (3-state FSM)

master_rw.v     — Full read/write APB master with prdata capture

master_tb.v     — Testbench for master-only operation

slave.v         — APB slave with 1024-word memory

slave_tb.v      — Testbench for slave-only operation

decoder.v       — 1-to-2 slave select decoder

multiplexer.v   — 2-to-1 response mux

apb_top.v       — Full system: master + decoder + mux + 2 slaves

apb_top_tb.v    — End-to-end testbench
