# Project execution guide

## Milestone 0 — Understand the baseline

Read:
1. `docs/SPEC.md`
2. `rtl/apb_sram_top.v`
3. `rtl/apb_sram_ctrl.v`
4. `rtl/sram_1rw_sync.v`
5. `tb/tb_apb_sram.v`

Do not change the architecture until the baseline simulation passes.

## Milestone 1 — RTL verification

From the project root:

```bash
make lint
make sim
make wave
```

Expected simulation ending:

```text
ALL TESTS PASSED
```

Inspect:
- APB setup/access phases
- `PREADY` low for the first read access cycle
- `PREADY` high on the next cycle
- `PSLVERR` on invalid accesses
- SRAM `cs`, `we`, `addr`, `wdata`, and `rdata`

## Milestone 2 — Baseline synthesis and P&R

Run OpenLane 2 using the included JSON configuration. Common CLI forms are:

```bash
openlane openlane/config.json
```

or, depending on installation:

```bash
python3 -m openlane openlane/config.json
```

The exact launcher depends on how OpenLane 2 was installed.

Collect:
- synthesis cell count and area
- floorplan utilization
- placement density
- clock insertion delay/skew
- routed wire length
- WNS and TNS
- DRC count
- LVS result
- final GDS screenshot

## Milestone 3 — Design experiments

Run at least three controlled experiments. Change one variable at a time.

### Experiment A: clock period

Try:
- 25 ns
- 20 ns
- 15 ns

Record:
- WNS
- TNS
- area
- runtime
- whether routing completes

### Experiment B: core utilization

Try:
- 35%
- 45%
- 55%

Record:
- die/core area
- congestion
- routed DRCs
- WNS/TNS

### Experiment C: memory depth

Try:
- 32 words
- 64 words
- 128 words

The inferred memory uses standard cells, so this experiment demonstrates why a
hard SRAM macro is needed.

## Milestone 4 — Hard macro integration

Do this only after Phase A is clean.

1. Generate or obtain a SKY130 SRAM macro.
2. Confirm macro port names and active levels.
3. Put views in `macro_template/views/`.
4. Adapt `macro_template/sram_macro_wrapper.v`.
5. Add the macro LEF/GDS/Liberty into OpenLane configuration.
6. Set macro placement manually or with a placement configuration.
7. Re-run floorplan, PDN, placement, CTS, routing, STA, DRC, and LVS.
8. Compare Phase A against Phase B.

OpenLane needs LEF and GDS as essential physical views; Liberty is needed for
timing analysis. Do not claim a genuine macro-based result when only the RTL array
was synthesized.

## Two-week individual schedule

| Day | Output |
|---:|---|
| 1 | Read spec; draw APB timing; run baseline simulation |
| 2 | Understand controller FSM; add assertions/checks |
| 3 | Expand directed tests and random regression |
| 4 | Lint cleanup; synthesis-only run |
| 5 | First complete OpenLane flow |
| 6 | Analyze floorplan, placement, CTS, routing |
| 7 | Timing-path analysis and first timing fix |
| 8 | Utilization experiment |
| 9 | Clock-period experiment |
| 10 | Memory-depth experiment |
| 11 | Start hard-macro integration or document its setup |
| 12 | Collect PPA and verification evidence |
| 13 | Write README and physical-design report |
| 14 | Prepare interview presentation and rehearse explanations |

## Interview questions your project should answer

- Why does a valid read need a wait state?
- Why is the memory array not reset?
- How are byte addresses converted to word addresses?
- How do you prevent invalid writes?
- What is the critical path?
- Why does inferred SRAM produce poor PPA?
- Which views are required for a hard macro?
- Why did you choose the final utilization and clock period?
- What changed after CTS and after routing?
- How would you fix setup, hold, congestion, antenna, DRC, or LVS failures?
