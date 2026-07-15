#!/usr/bin/env bash
set -euo pipefail
verilator --lint-only --Wall \
  --top-module apb_sram_top \
  rtl/apb_sram_ctrl.v \
  rtl/sram_1rw_sync.v \
  rtl/apb_sram_top.v
