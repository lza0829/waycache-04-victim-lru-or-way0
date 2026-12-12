# 牺牲路策略：最近少用（victim_lru）

## 规则口径

- 组内尚有空闲路时，优先装入无效空路，**绝不无故触发替换淘汰**。
- 同组两路皆有效又遇缺失时，牺牲路号严格跟随该组最近少用位
  （`repl_lru.lru_next[set]`），被挤出路的原有效位在回填落定时清除。
- 被挤出路若为脏，先经写回缓冲把整行四字写回下级主存，黄金主存对读以该路数据为准。

## 硬件落点

- 决策模块：`rtl/repl_lru.v`
- 顶层选择：`rtl/waycache_top.v` 参数 `WC_VICTIM_POLICY=0`（缺省）
- 观测钩：`dbg_victim_comb / dbg_victim_lru / dbg_victim_valid / dbg_lookup_set`
  与写回对读钩 `dbg_wb_fire / dbg_wb_addr / dbg_wb_data / dbg_wb_way`

## 验证样本

`tb/tb_victim_rule.v` 通道 L：两路皆脏、仅路零脏、仅路一脏三档双路皆满样本上
牺牲路恒为路一；单路空闲对照装入空闲路且零写回。
