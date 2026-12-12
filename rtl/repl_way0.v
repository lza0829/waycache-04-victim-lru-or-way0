`include "waycache_defs.vh"

// 组内替换决策器（路零钉死版）：优先复用无效空路，双路有效时牺牲路恒为路零，
// 与最近少用历史完全无关；保留与 repl_lru 完全一致的端口表，便于顶层无感互换。
module repl_way0 (
    input  wire                 clk,
    input  wire                 rst_n,

    input  wire [`WC_IDX_W-1:0] qry_set_idx,
    input  wire                 way0_valid,
    input  wire                 way1_valid,
    output reg                  victim_way,

    input  wire                 touch_en,
    input  wire [`WC_IDX_W-1:0] touch_set_idx,
    input  wire                 touch_way,

    // 观测钩：路零钉死策略不保存最近少用历史，恒回零以对齐 repl_lru 端口表
    output wire                 lru_ptr_way
);
    // 路零钉死策略不维护任何历史位：触摸端口仅为对齐 repl_lru 接口而保留，
    // 显式悬空避免综合工具推断无用锁存器。
    wire _unused_touch_en;
    wire [`WC_IDX_W-1:0] _unused_touch_set;
    wire _unused_touch_way;
    wire [`WC_IDX_W-1:0] _unused_qry_set;

    assign _unused_touch_en  = touch_en;
    assign _unused_touch_set = touch_set_idx;
    assign _unused_touch_way = touch_way;
    assign _unused_qry_set   = qry_set_idx;
    assign lru_ptr_way       = 1'b0;

    always @(*) begin
        if (!way0_valid) begin
            // 路零空闲：先填路零，空路场景绝不触发淘汰
            victim_way = 1'b0;
        end else if (!way1_valid) begin
            // 仅路零占用：装入路一，同样不触发替换
            victim_way = 1'b1;
        end else begin
            // 双路皆满：无视访问历史，牺牲路一律锁定路零，路一绝不被挤出
            victim_way = 1'b0;
        end
    end
endmodule
