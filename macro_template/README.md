# Hard SRAM macro integration template

Do not use this folder until the baseline RTL flow passes.

Place actual macro views under `views/`:

```text
views/
  my_sram.lef
  my_sram.gds
  my_sram.lib
  my_sram.v
  my_sram.spice
```

Then:

1. Adapt `sram_macro_wrapper.v` to the macro's exact module and pin names.
2. Replace the baseline `sram_1rw_sync` instance in `apb_sram_top.v`.
3. Add macro views to OpenLane configuration using the current OpenLane 2
   macro configuration mechanism.
4. Provide a macro placement.
5. Verify that power pins and signal polarity match.
6. Run STA with the Liberty view and LVS with the transistor/CDL view.

LEF and GDS are the essential physical views for OpenLane macro integration.
A Liberty model is necessary for useful timing analysis.
