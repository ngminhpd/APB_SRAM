#!/usr/bin/env bash
set -euo pipefail
mkdir -p build
iverilog -g2012 -Wall \
  -s tb_apb_sram \
  -o build/tb_apb_sram.vvp \
  rtl/apb_sram_ctrl.v \
  rtl/sram_1rw_sync.v \
  rtl/apb_sram_top.v \
  tb/tb_apb_sram.v
vvp build/tb_apb_sram.vvp
