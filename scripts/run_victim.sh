#!/bin/sh
set -e
ROOT="$(CDPATH= cd -- "$(dirname "$0")/.." && pwd)"
OUT="$ROOT/data/runs"
mkdir -p "$OUT"
cd "$ROOT"
RTL="rtl/addr_decoder.v rtl/tag_array.v rtl/data_array.v rtl/repl_lru.v rtl/repl_way0.v rtl/hit_arbiter.v rtl/wb_buffer.v rtl/refill_fsm.v rtl/maint_engine.v rtl/perf_counters.v rtl/bus_watchdog.v rtl/line_checksum.v rtl/waycache_top.v"
# 同仿真并置最近少用与路零钉死两实例（策略经 waycache_top 的 WC_VICTIM_POLICY 参数选择）
iverilog -g2005 -I rtl -o "$OUT/victim.vvp" $RTL tb/tb_victim_rule.v
vvp "$OUT/victim.vvp" 2>&1 | tee "$OUT/victim.log"
grep -q "SIM_PASS victim_rule" "$OUT/victim.log"
