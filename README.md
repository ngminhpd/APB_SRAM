# APB SRAM Controller — RTL-to-GDS Learning Project

A single-person ASIC portfolio project implementing an APB3-compatible SRAM
controller and taking it through verification and OpenLane 2.

## Baseline architecture

```text
APB3 master
    |
    v
APB request capture + range/alignment checking
    |
    v
Synchronous SRAM controller
    |
    v
64 x 32 synthesizable SRAM model
```

## Start here

```bash
make sim
make lint
```

Then read:
- `docs/SPEC.md`
- `docs/PROJECT_GUIDE.md`

Run OpenLane 2 with:

```bash
openlane openlane/config.json
```

The exact launcher may differ by installation.

## Important engineering distinction

The baseline array is an RTL model and will generally become standard cells,
not a true dense SRAM macro. It exists so you can run and debug the complete
flow immediately.

The portfolio-grade second phase replaces it with a real hard SRAM macro and
its LEF/GDS/Liberty/SPICE views. See `macro_template/`.

## Evidence to save

- waveform
- lint log
- synthesis area/cell count
- floorplan screenshot
- placement screenshot
- CTS report
- routing/congestion screenshot
- WNS/TNS and critical path
- power report
- DRC/LVS result
- final GDS screenshot
- experiment comparison table
