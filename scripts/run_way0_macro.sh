#!/bin/sh
set -e
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/data/runs"
mkdir -p "$OUT"
cd "$ROOT"
RTL="rtl/addr_decoder.v rtl/tag_array.v rtl/data_array.v rtl/repl_lru.v rtl/repl_way0.v rtl/hit_arbiter.v rtl/wb_buffer.v rtl/refill_fsm.v rtl/maint_engine.v rtl/perf_counters.v rtl/bus_watchdog.v rtl/line_checksum.v rtl/waycache_top.v"
# 编译宏路径：整体切到路零钉死策略，验证既有基础激励在该策略下功能仍自洽
iverilog -g2005 -I rtl -DWC_VICTIM_WAY0 -o "$OUT/basic_way0.vvp" $RTL tb/tb_basic_rw.v
vvp "$OUT/basic_way0.vvp" 2>&1 | tee "$OUT/basic_way0.log"
grep -q "SIM_PASS basic_rw" "$OUT/basic_way0.log"
echo "WAY0_MACRO_PASS define_build_verified"
