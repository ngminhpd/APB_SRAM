# APB SRAM Controller IP — Functional Specification

## 1. Project identification

- **Design name:** `apb_sram_top`
- **Version:** 1.0
- **Bus:** AMBA APB3-compatible slave
- **Memory organization (baseline):** 64 words × 32 bits = 256 bytes
- **Clock:** single rising-edge clock `PCLK`
- **Reset:** asynchronous active-low `PRESETn`
- **Target flow:** Verilog → Icarus/Verilator → Yosys/OpenLane 2 → GDSII
- **Target PDK:** SkyWater SKY130A

The baseline memory is a synthesizable behavioral model so the complete RTL-to-GDS
flow can run without external macro files. A later project phase replaces it with a
hard SRAM macro.

## 2. Scope

The IP accepts APB read/write transfers and converts them into accesses to a
single-port synchronous SRAM.

Included:
- 32-bit aligned reads and writes
- APB wait-state handling
- address-range checking
- alignment checking
- APB error response (`PSLVERR`)
- synchronous SRAM read behavior
- parameterized memory depth

Not included in version 1.0:
- byte write strobes
- ECC
- MBIST
- low-power modes
- multiple clock domains
- burst transfers (APB does not support bursts)

## 3. Interface

| Signal | Dir | Width | Description |
|---|---:|---:|---|
| `PCLK` | Input | 1 | APB clock |
| `PRESETn` | Input | 1 | Active-low asynchronous reset |
| `PADDR` | Input | 32 | Byte address |
| `PSEL` | Input | 1 | Slave select |
| `PENABLE` | Input | 1 | APB access-phase indicator |
| `PWRITE` | Input | 1 | 1: write, 0: read |
| `PWDATA` | Input | 32 | Write data |
| `PRDATA` | Output | 32 | Read data |
| `PREADY` | Output | 1 | Transfer completion |
| `PSLVERR` | Output | 1 | Transfer error |

## 4. Address map

Default parameters:

- `BASE_ADDR = 0x0000_0000`
- `DEPTH = 64`
- word width = 4 bytes
- valid range = `0x0000_0000` through `0x0000_00FF`

Word address conversion:

```text
word_index = (PADDR - BASE_ADDR) >> 2
```

Examples:

| APB address | SRAM word |
|---:|---:|
| `0x0000_0000` | 0 |
| `0x0000_0004` | 1 |
| `0x0000_00FC` | 63 |

An address is invalid when:
- it is outside the configured memory range, or
- `PADDR[1:0] != 2'b00`.

Invalid transfers complete with `PREADY=1`, `PSLVERR=1`, and do not modify SRAM.

## 5. APB transaction behavior

### 5.1 Write

1. Setup phase: master asserts `PSEL=1`, `PENABLE=0`, and presents address/data.
2. The controller captures the request.
3. Access phase: master asserts `PENABLE=1`.
4. For a valid write, SRAM is written on the rising edge and `PREADY=1`.
5. The transfer completes at that edge.

A valid write has no inserted wait state beyond the normal APB setup/access phases.

### 5.2 Read

The SRAM model is synchronous-read:

1. Setup phase captures address/control.
2. First access cycle launches the SRAM read; `PREADY=0`.
3. SRAM output becomes valid after the rising edge.
4. Next access cycle returns `PRDATA` with `PREADY=1`.

Therefore a valid read inserts one APB wait state.

### 5.3 Error transfer

An invalid or misaligned transfer completes in the first access cycle with
`PREADY=1` and `PSLVERR=1`.

## 6. Reset behavior

When `PRESETn=0`:
- controller state returns to idle,
- captured request registers are cleared,
- `PREADY`, `PSLVERR`, and `PRDATA` return inactive/zero values.

SRAM contents are unspecified after reset. The memory array is intentionally not
reset because real SRAM macros normally do not provide array reset.

## 7. Timing intent

Baseline target:
- clock period: 20 ns (50 MHz)
- input delay: 2 ns
- output delay: 2 ns
- clock uncertainty: 0.2 ns

The target should later be tightened experimentally after the first clean flow.

## 8. Verification requirements

Mandatory directed tests:
1. reset
2. write/read address 0
3. write/read final valid address
4. multiple addresses with distinct data
5. overwrite existing word
6. misaligned read
7. misaligned write
8. out-of-range read
9. out-of-range write
10. confirm invalid write does not corrupt valid memory
11. random valid read/write regression

Pass criteria:
- all scoreboard comparisons pass,
- no protocol timeout,
- invalid transfers assert `PSLVERR`,
- lint has no errors,
- OpenLane completes GDS, DRC, LVS, and timing reports.

## 9. Physical-design phases

### Phase A — synthesizable memory model

The RTL array is synthesized into standard cells. This is not area-efficient SRAM,
but it allows immediate practice with the full OpenLane flow.

### Phase B — hard SRAM macro integration

Replace `sram_1rw_sync.v` with a wrapper around a generated or provided SRAM macro.
OpenLane macro integration requires, at minimum:
- Verilog black-box/functional model
- LEF physical abstract
- GDSII layout
- Liberty timing model for STA

SPICE/CDL is also needed for meaningful LVS integration.

## 10. Future extensions

Recommended order:
1. hard macro integration
2. APB4 byte strobes (`PSTRB`)
3. MBIST using March C-
4. SECDED ECC
5. power-down and retention controls
6. comparison of macro locations, utilization, WNS/TNS, congestion, and power
