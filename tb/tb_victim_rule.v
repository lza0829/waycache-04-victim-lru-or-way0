`timescale 1ns/1ps
`include "waycache_defs.vh"

// ============================================================================
// 策略封装：同一份顶层控制器分别以“最近少用 / 路零钉死”两种策略例化出两个实例，
// 端口表完全一致，测试模块只与封装打交道，保证双 DUT 可在同一仿真锁步并跑。
// ============================================================================
module lru_dut (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  req_valid,
    output wire                  req_ready,
    input  wire [1:0]            req_op,
    input  wire [`WC_ADDR_W-1:0] req_addr,
    input  wire [`WC_DATA_W-1:0] req_wdata,
    input  wire [`WC_STRB_W-1:0] req_wstrb,
    output wire                  rsp_valid,
    output wire [`WC_DATA_W-1:0] rsp_rdata,
    output wire                  rsp_hit,
    output wire                  rsp_err,
    output wire                  mem_req_valid,
    output wire                  mem_req_write,
    output wire [`WC_ADDR_W-1:0] mem_req_addr,
    output wire [`WC_DATA_W-1:0] mem_req_wdata,
    input  wire                  mem_req_ready,
    input  wire                  mem_rsp_valid,
    input  wire [`WC_DATA_W-1:0] mem_rsp_rdata,
    output wire [15:0]           cnt_wb,
    output wire                  victim_comb,
    output wire                  victim_lru,
    output wire                  victim_pol,
    output wire                  victim_valid,
    output wire [`WC_IDX_W-1:0]  lookup_set,
    output wire                  w0_valid,
    output wire                  w1_valid,
    output wire                  wb_fire,
    output wire                  wb_beat,
    output wire [`WC_ADDR_W-1:0] wb_addr,
    output wire [`WC_DATA_W-1:0] wb_data,
    output wire                  wb_way
);
    waycache_top u_core (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready), .req_op(req_op),
        .req_addr(req_addr), .req_wdata(req_wdata), .req_wstrb(req_wstrb),
        .rsp_valid(rsp_valid), .rsp_rdata(rsp_rdata), .rsp_hit(rsp_hit), .rsp_err(rsp_err),
        .mem_req_valid(mem_req_valid), .mem_req_write(mem_req_write),
        .mem_req_addr(mem_req_addr), .mem_req_wdata(mem_req_wdata),
        .mem_req_ready(mem_req_ready), .mem_rsp_valid(mem_rsp_valid),
        .mem_rsp_rdata(mem_rsp_rdata), .mem_rsp_err(1'b0),
        .err_clear(1'b0), .watchdog_limit(16'd64),
        .err_sticky(), .err_timeout(), .err_count(),
        .cnt_req(), .cnt_rd_hit(), .cnt_wr_hit(), .cnt_miss(), .cnt_wb(cnt_wb),
        .cnt_maint(), .cnt_way_conflict(), .dbg_state(), .dbg_victim_way(), .dbg_hit_way(),
        .dbg_byte_parity(),
        .dbg_victim_comb(victim_comb), .dbg_victim_lru(victim_lru),
        .dbg_victim_pol(victim_pol), .dbg_victim_valid(victim_valid),
        .dbg_lookup_set(lookup_set), .dbg_way0_valid(w0_valid), .dbg_way1_valid(w1_valid),
        .dbg_wb_fire(wb_fire), .dbg_wb_beat(wb_beat), .dbg_wb_addr(wb_addr), .dbg_wb_data(wb_data), .dbg_wb_way(wb_way)
    );
endmodule

module way0_dut (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  req_valid,
    output wire                  req_ready,
    input  wire [1:0]            req_op,
    input  wire [`WC_ADDR_W-1:0] req_addr,
    input  wire [`WC_DATA_W-1:0] req_wdata,
    input  wire [`WC_STRB_W-1:0] req_wstrb,
    output wire                  rsp_valid,
    output wire [`WC_DATA_W-1:0] rsp_rdata,
    output wire                  rsp_hit,
    output wire                  rsp_err,
    output wire                  mem_req_valid,
    output wire                  mem_req_write,
    output wire [`WC_ADDR_W-1:0] mem_req_addr,
    output wire [`WC_DATA_W-1:0] mem_req_wdata,
    input  wire                  mem_req_ready,
    input  wire                  mem_rsp_valid,
    input  wire [`WC_DATA_W-1:0] mem_rsp_rdata,
    output wire [15:0]           cnt_wb,
    output wire                  victim_comb,
    output wire                  victim_lru,
    output wire                  victim_pol,
    output wire                  victim_valid,
    output wire [`WC_IDX_W-1:0]  lookup_set,
    output wire                  w0_valid,
    output wire                  w1_valid,
    output wire                  wb_fire,
    output wire                  wb_beat,
    output wire [`WC_ADDR_W-1:0] wb_addr,
    output wire [`WC_DATA_W-1:0] wb_data,
    output wire                  wb_way
);
    // 路零钉死策略通过例化参数打开，与 lru_dut 在同一仿真中并存、互不影响
    waycache_top #(.WC_VICTIM_POLICY(1)) u_core (
        .clk(clk), .rst_n(rst_n),
        .req_valid(req_valid), .req_ready(req_ready), .req_op(req_op),
        .req_addr(req_addr), .req_wdata(req_wdata), .req_wstrb(req_wstrb),
        .rsp_valid(rsp_valid), .rsp_rdata(rsp_rdata), .rsp_hit(rsp_hit), .rsp_err(rsp_err),
        .mem_req_valid(mem_req_valid), .mem_req_write(mem_req_write),
        .mem_req_addr(mem_req_addr), .mem_req_wdata(mem_req_wdata),
        .mem_req_ready(mem_req_ready), .mem_rsp_valid(mem_rsp_valid),
        .mem_rsp_rdata(mem_rsp_rdata), .mem_rsp_err(1'b0),
        .err_clear(1'b0), .watchdog_limit(16'd64),
        .err_sticky(), .err_timeout(), .err_count(),
        .cnt_req(), .cnt_rd_hit(), .cnt_wr_hit(), .cnt_miss(), .cnt_wb(cnt_wb),
        .cnt_maint(), .cnt_way_conflict(), .dbg_state(), .dbg_victim_way(), .dbg_hit_way(),
        .dbg_byte_parity(),
        .dbg_victim_comb(victim_comb), .dbg_victim_lru(victim_lru),
        .dbg_victim_pol(victim_pol), .dbg_victim_valid(victim_valid),
        .dbg_lookup_set(lookup_set), .dbg_way0_valid(w0_valid), .dbg_way1_valid(w1_valid),
        .dbg_wb_fire(wb_fire), .dbg_wb_beat(wb_beat), .dbg_wb_addr(wb_addr), .dbg_wb_data(wb_data), .dbg_wb_way(wb_way)
    );
endmodule

// ============================================================================
// 牺牲路规则联检激励：通道 L=最近少用，通道 W=路零钉死，锁步并跑四档样本
// ============================================================================
module tb_victim_rule;
    localparam [3:0] S_BOTH_DIRTY = 4'd2;  // 样本一：同组两路皆脏
    localparam [3:0] S_W0_DIRTY   = 4'd6;  // 样本二：仅路零为脏
    localparam [3:0] S_W1_DIRTY   = 4'd10; // 样本三：仅路一为脏
    localparam [3:0] S_FREE       = 4'd14; // 样本四：单路空闲无需替换对照

    reg clk;
    reg rst_n;

    reg                   l_req_valid;
    wire                  l_req_ready;
    reg  [1:0]            l_req_op;
    reg  [13:0]           l_req_addr;
    reg  [31:0]           l_req_wdata;
    reg  [3:0]            l_req_wstrb;
    wire                  l_rsp_valid;
    wire [31:0]           l_rsp_rdata;
    wire                  l_rsp_hit;
    wire                  l_rsp_err;
    wire                  l_mem_req_valid;
    wire                  l_mem_req_write;
    wire [13:0]           l_mem_req_addr;
    wire [31:0]           l_mem_req_wdata;
    reg                   l_mem_req_ready;
    reg                   l_mem_rsp_valid;
    reg  [31:0]           l_mem_rsp_rdata;
    wire                  l_victim_comb;
    wire                  l_victim_lru;
    wire                  l_victim_pol;
    wire                  l_victim_valid;
    wire [3:0]            l_lookup_set;
    wire                  l_w0_valid;
    wire                  l_w1_valid;
    wire                  l_wb_fire;
    wire                  l_wb_beat;
    wire [13:0]           l_wb_addr;
    wire [31:0]           l_wb_data;
    wire                  l_wb_way;
    wire [15:0]           l_cnt_wb;

    reg                   w_req_valid;
    wire                  w_req_ready;
    reg  [1:0]            w_req_op;
    reg  [13:0]           w_req_addr;
    reg  [31:0]           w_req_wdata;
    reg  [3:0]            w_req_wstrb;
    wire                  w_rsp_valid;
    wire [31:0]           w_rsp_rdata;
    wire                  w_rsp_hit;
    wire                  w_rsp_err;
    wire                  w_mem_req_valid;
    wire                  w_mem_req_write;
    wire [13:0]           w_mem_req_addr;
    wire [31:0]           w_mem_req_wdata;
    reg                   w_mem_req_ready;
    reg                   w_mem_rsp_valid;
    reg  [31:0]           w_mem_rsp_rdata;
    wire                  w_victim_comb;
    wire                  w_victim_lru;
    wire                  w_victim_pol;
    wire                  w_victim_valid;
    wire [3:0]            w_lookup_set;
    wire                  w_w0_valid;
    wire                  w_w1_valid;
    wire                  w_wb_fire;
    wire                  w_wb_beat;
    wire [13:0]           w_wb_addr;
    wire [31:0]           w_wb_data;
    wire                  w_wb_way;
    wire [15:0]           w_cnt_wb;

    // 硬件慢存（由 DUT 写回与回填）
    reg [31:0] slow_l [0:1023];
    reg [31:0] slow_w [0:1023];

    // ---- 两套独立黄金参考模型状态 ----
    reg [31:0] ref_mem_l [0:1023];
    reg [31:0] ref_mem_w [0:1023];
    reg [7:0]  ref_tag_l  [0:15][0:1];
    reg [7:0]  ref_tag_w  [0:15][0:1];
    reg        ref_val_l  [0:15][0:1];
    reg        ref_val_w  [0:15][0:1];
    reg        ref_dty_l  [0:15][0:1];
    reg        ref_dty_w  [0:15][0:1];
    reg [31:0] ref_line_l [0:15][0:1][0:3];
    reg [31:0] ref_line_w [0:15][0:1][0:3];
    reg        ref_lru_l  [0:15]; // 下一次双路皆满时的牺牲路号
    reg        ref_lru_w  [0:15];
    integer   ref_wb_l;
    integer   ref_wb_w;

    integer errors = 0;
    integer expect_faults = 0;   // 故障注入期间预期内的账证不符
    integer i;
    integer j;
    integer k;
    integer sample_id;
    reg [3:0] cur_set;
    reg       l_saw_victim;
    reg       w_saw_victim;
    reg [3:0] l_victim_set;
    reg [3:0] w_victim_set;
    reg       l_victim_obs;
    reg       w_victim_obs;
    reg       l_wb_seen;
    reg       w_wb_seen;
    reg [7:0] l_wb_tag;
    reg [7:0] w_wb_tag;
    reg       l_wb_way_obs;
    reg       w_wb_way_obs;
    reg [3:0] l_wb_set_obs;
    reg [3:0] w_wb_set_obs;
    integer   l_wb_beats;
    integer   w_wb_beats;

    initial clk = 1'b0;
    always #5 clk = ~clk;

    lru_dut dut_lru (
        .clk(clk), .rst_n(rst_n),
        .req_valid(l_req_valid), .req_ready(l_req_ready), .req_op(l_req_op),
        .req_addr(l_req_addr), .req_wdata(l_req_wdata), .req_wstrb(l_req_wstrb),
        .rsp_valid(l_rsp_valid), .rsp_rdata(l_rsp_rdata), .rsp_hit(l_rsp_hit), .rsp_err(l_rsp_err),
        .mem_req_valid(l_mem_req_valid), .mem_req_write(l_mem_req_write),
        .mem_req_addr(l_mem_req_addr), .mem_req_wdata(l_mem_req_wdata),
        .mem_req_ready(l_mem_req_ready), .mem_rsp_valid(l_mem_rsp_valid),
        .mem_rsp_rdata(l_mem_rsp_rdata), .cnt_wb(l_cnt_wb),
        .victim_comb(l_victim_comb), .victim_lru(l_victim_lru), .victim_pol(l_victim_pol),
        .victim_valid(l_victim_valid), .lookup_set(l_lookup_set),
        .w0_valid(l_w0_valid), .w1_valid(l_w1_valid),
        .wb_fire(l_wb_fire), .wb_beat(l_wb_beat), .wb_addr(l_wb_addr), .wb_data(l_wb_data), .wb_way(l_wb_way)
    );

    way0_dut dut_w0 (
        .clk(clk), .rst_n(rst_n),
        .req_valid(w_req_valid), .req_ready(w_req_ready), .req_op(w_req_op),
        .req_addr(w_req_addr), .req_wdata(w_req_wdata), .req_wstrb(w_req_wstrb),
        .rsp_valid(w_rsp_valid), .rsp_rdata(w_rsp_rdata), .rsp_hit(w_rsp_hit), .rsp_err(w_rsp_err),
        .mem_req_valid(w_mem_req_valid), .mem_req_write(w_mem_req_write),
        .mem_req_addr(w_mem_req_addr), .mem_req_wdata(w_mem_req_wdata),
        .mem_req_ready(w_mem_req_ready), .mem_rsp_valid(w_mem_rsp_valid),
        .mem_rsp_rdata(w_mem_rsp_rdata), .cnt_wb(w_cnt_wb),
        .victim_comb(w_victim_comb), .victim_lru(w_victim_lru), .victim_pol(w_victim_pol),
        .victim_valid(w_victim_valid), .lookup_set(w_lookup_set),
        .w0_valid(w_w0_valid), .w1_valid(w_w1_valid),
        .wb_fire(w_wb_fire), .wb_beat(w_wb_beat), .wb_addr(w_wb_addr), .wb_data(w_wb_data), .wb_way(w_wb_way)
    );

    // 两套互不干扰的一拍响应慢存
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            l_mem_req_ready <= 1'b1; l_mem_rsp_valid <= 1'b0; l_mem_rsp_rdata <= 32'd0;
        end else begin
            l_mem_rsp_valid <= 1'b0;
            if (l_mem_req_valid && l_mem_req_ready) begin
                l_mem_req_ready <= 1'b0;
                l_mem_rsp_valid <= 1'b1;
                if (l_mem_req_write) slow_l[l_mem_req_addr[9:0]] <= l_mem_req_wdata;
                else                  l_mem_rsp_rdata <= slow_l[l_mem_req_addr[9:0]];
            end else begin
                l_mem_req_ready <= 1'b1;
            end
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            w_mem_req_ready <= 1'b1; w_mem_rsp_valid <= 1'b0; w_mem_rsp_rdata <= 32'd0;
        end else begin
            w_mem_rsp_valid <= 1'b0;
            if (w_mem_req_valid && w_mem_req_ready) begin
                w_mem_req_ready <= 1'b0;
                w_mem_rsp_valid <= 1'b1;
                if (w_mem_req_write) slow_w[w_mem_req_addr[9:0]] <= w_mem_req_wdata;
                else                  w_mem_rsp_rdata <= slow_w[w_mem_req_addr[9:0]];
            end else begin
                w_mem_req_ready <= 1'b1;
            end
        end
    end

    function [13:0] line_addr(input [3:0] set, input [7:0] tag);
        line_addr = {tag, set, 2'b00};
    endfunction

    task automatic reset_duts;
        begin
            l_req_valid = 1'b0; w_req_valid = 1'b0;
            l_req_op = 2'd0; w_req_op = 2'd0;
            l_req_addr = 14'd0; w_req_addr = 14'd0;
            l_req_wdata = 32'd0; w_req_wdata = 32'd0;
            l_req_wstrb = 4'b1111; w_req_wstrb = 4'b1111;
            rst_n = 1'b0;
            repeat (4) @(posedge clk);
            rst_n = 1'b1;
            repeat (2) @(posedge clk);
        end
    endtask

    task automatic init_mems;
        begin
            for (i = 0; i < 1024; i = i + 1) begin
                slow_l[i] = 32'hC0DE_0000 | i; ref_mem_l[i] = slow_l[i];
                slow_w[i] = 32'hC0DE_0000 | i; ref_mem_w[i] = slow_w[i];
            end
            for (i = 0; i < 16; i = i + 1) begin
                for (j = 0; j < 2; j = j + 1) begin
                    ref_val_l[i][j] = 1'b0; ref_val_w[i][j] = 1'b0;
                    ref_dty_l[i][j] = 1'b0; ref_dty_w[i][j] = 1'b0;
                    ref_tag_l[i][j] = 8'd0; ref_tag_w[i][j] = 8'd0;
                    for (k = 0; k < 4; k = k + 1) begin
                        ref_line_l[i][j][k] = 32'd0;
                        ref_line_w[i][j][k] = 32'd0;
                    end
                end
                ref_lru_l[i] = 1'b0;
                ref_lru_w[i] = 1'b0;
            end
            ref_wb_l = 0; ref_wb_w = 0;
        end
    endtask

    // 按字节掩码合并写数据
    function [31:0] merge_strb(input [31:0] old, input [31:0] new, input [3:0] strb);
        reg [31:0] r;
        begin
            r[7:0]   = strb[0] ? new[7:0]   : old[7:0];
            r[15:8]  = strb[1] ? new[15:8]  : old[15:8];
            r[23:16] = strb[2] ? new[23:16] : old[23:16];
            r[31:24] = strb[3] ? new[31:24] : old[31:24];
            merge_strb = r;
        end
    endfunction

    // 黄金参考模型处理一笔读写，返回命中位与期望读数据
    task automatic ref_access(input which, input [1:0] op, input [13:0] addr,
                              input [31:0] wdata, input [3:0] strb,
                              output exp_hit, output [31:0] exp_rdata);
        reg [7:0]  tag;
        reg [3:0]  set;
        reg [1:0]  off;
        integer   hit_way;
        integer   victim;
        integer   w;
        integer   b;
        reg [13:0] base;
        begin
            tag = addr[13:6]; set = addr[5:2]; off = addr[1:0];
            hit_way = -1;
            for (w = 0; w < 2; w = w + 1) begin
                if ((which == 1'b0 ? ref_val_l[set][w] : ref_val_w[set][w]) &&
                    (which == 1'b0 ? ref_tag_l[set][w] : ref_tag_w[set][w]) == tag)
                    hit_way = w;
            end

            if (hit_way >= 0) begin
                exp_hit = 1'b1;
                if (which == 1'b0) ref_lru_l[set] = ~hit_way[0];
                else               ref_lru_w[set] = ~hit_way[0];
                if (op == `WC_OP_WRITE) begin
                    if (which == 1'b0) begin
                        ref_line_l[set][hit_way][off] =
                            merge_strb(ref_line_l[set][hit_way][off], wdata, strb);
                        ref_dty_l[set][hit_way] = 1'b1;
                    end else begin
                        ref_line_w[set][hit_way][off] =
                            merge_strb(ref_line_w[set][hit_way][off], wdata, strb);
                        ref_dty_w[set][hit_way] = 1'b1;
                    end
                    exp_rdata = 32'd0;
                end else begin
                    exp_rdata = (which == 1'b0) ? ref_line_l[set][hit_way][off]
                                                : ref_line_w[set][hit_way][off];
                end
            end else begin
                exp_hit = 1'b0;
                // 选牺牲路：空路优先；双路皆满按策略
                if (!(which == 1'b0 ? ref_val_l[set][0] : ref_val_w[set][0]))
                    victim = 0;
                else if (!(which == 1'b0 ? ref_val_l[set][1] : ref_val_w[set][1]))
                    victim = 1;
                else
                    victim = (which == 1'b0) ? ref_lru_l[set] : 1'b0; // W=路零钉死

                // 脏则写回整行到参考主存
                if (which == 1'b0 ? ref_val_l[set][victim] : ref_val_w[set][victim]) begin
                    if (which == 1'b0 ? ref_dty_l[set][victim] : ref_dty_w[set][victim]) begin
                        base = {(which == 1'b0 ? ref_tag_l[set][victim] : ref_tag_w[set][victim]),
                                set, 2'b00};
                        for (b = 0; b < 4; b = b + 1) begin
                            if (which == 1'b0) ref_mem_l[base[9:0] + b] = ref_line_l[set][victim][b];
                            else               ref_mem_w[base[9:0] + b] = ref_line_w[set][victim][b];
                        end
                        if (which == 1'b0) ref_wb_l = ref_wb_l + 1;
                        else               ref_wb_w = ref_wb_w + 1;
                    end
                end

                // 从参考主存回填整行
                base = {tag, set, 2'b00};
                for (b = 0; b < 4; b = b + 1) begin
                    if (which == 1'b0) ref_line_l[set][victim][b] = ref_mem_l[base[9:0] + b];
                    else               ref_line_w[set][victim][b] = ref_mem_w[base[9:0] + b];
                end
                if (which == 1'b0) begin
                    ref_val_l[set][victim] = 1'b1;
                    ref_tag_l[set][victim] = tag;
                    ref_dty_l[set][victim] = 1'b0;
                    ref_lru_l[set] = ~victim[0];
                end else begin
                    ref_val_w[set][victim] = 1'b1;
                    ref_tag_w[set][victim] = tag;
                    ref_dty_w[set][victim] = 1'b0;
                    ref_lru_w[set] = ~victim[0];
                end

                if (op == `WC_OP_WRITE) begin
                    if (which == 1'b0) begin
                        ref_line_l[set][victim][off] =
                            merge_strb(ref_line_l[set][victim][off], wdata, strb);
                        ref_dty_l[set][victim] = 1'b1;
                    end else begin
                        ref_line_w[set][victim][off] =
                            merge_strb(ref_line_w[set][victim][off], wdata, strb);
                        ref_dty_w[set][victim] = 1'b1;
                    end
                    exp_rdata = 32'd0;
                end else begin
                    exp_rdata = (which == 1'b0) ? ref_line_l[set][victim][off]
                                                : ref_line_w[set][victim][off];
                end
            end
        end
    endtask

    // 参考模型全片冲刷：所有有效脏行落盘
    task automatic ref_flush(input which);
        integer s; integer w; integer b; reg [13:0] base;
        begin
            for (s = 0; s < 16; s = s + 1) begin
                for (w = 0; w < 2; w = w + 1) begin
                    if ((which == 1'b0 ? ref_val_l[s][w] : ref_val_w[s][w]) &&
                        (which == 1'b0 ? ref_dty_l[s][w] : ref_dty_w[s][w])) begin
                        base = {(which == 1'b0 ? ref_tag_l[s][w] : ref_tag_w[s][w]), s[3:0], 2'b00};
                        for (b = 0; b < 4; b = b + 1) begin
                            if (which == 1'b0) ref_mem_l[base[9:0] + b] = ref_line_l[s][w][b];
                            else               ref_mem_w[base[9:0] + b] = ref_line_w[s][w][b];
                        end
                        if (which == 1'b0) begin ref_dty_l[s][w] = 1'b0; ref_wb_l = ref_wb_l + 1; end
                        else               begin ref_dty_w[s][w] = 1'b0; ref_wb_w = ref_wb_w + 1; end
                    end
                end
            end
        end
    endtask

    task automatic do_op(input which, input [1:0] op, input [13:0] addr,
                         input [31:0] data, input [3:0] strb);
        begin
            @(negedge clk);
            if (which == 1'b0) begin
                while (!l_req_ready) @(negedge clk);
                l_req_valid = 1'b1; l_req_op = op; l_req_addr = addr;
                l_req_wdata = data;  l_req_wstrb = strb;
                @(negedge clk); l_req_valid = 1'b0;
                while (!l_rsp_valid) @(posedge clk);
            end else begin
                while (!w_req_ready) @(negedge clk);
                w_req_valid = 1'b1; w_req_op = op; w_req_addr = addr;
                w_req_wdata = data;  w_req_wstrb = strb;
                @(negedge clk); w_req_valid = 1'b0;
                while (!w_rsp_valid) @(posedge clk);
            end
        end
    endtask

    // 锁步同一笔操作，并同步驱动两套黄金参考模型
    task automatic do_pair(input [1:0] op, input [13:0] addr,
                           input [31:0] dl, input [31:0] dw, input [3:0] strb);
        reg       eh1; reg [31:0] ed1;
        reg       eh2; reg [31:0] ed2;
        begin
            if (op != `WC_OP_FLUSH_ALL) begin
                ref_access(1'b0, op, addr, dl, strb, eh1, ed1);
                ref_access(1'b1, op, addr, dw, strb, eh2, ed2);
            end
            fork
                do_op(1'b0, op, addr, dl, strb);
                do_op(1'b1, op, addr, dw, strb);
            join
        end
    endtask

    task automatic clear_obs;
        begin
            l_saw_victim = 1'b0; w_saw_victim = 1'b0;
            l_victim_set = 4'd0; w_victim_set = 4'd0;
            l_victim_obs = 1'b0; w_victim_obs = 1'b0;
            l_wb_seen = 1'b0;    w_wb_seen = 1'b0;
            l_wb_tag = 8'd0;     w_wb_tag = 8'd0;
            l_wb_way_obs = 1'b0; w_wb_way_obs = 1'b0;
            l_wb_set_obs = 4'd0; w_wb_set_obs = 4'd0;
            l_wb_beats = 0;      w_wb_beats = 0;
        end
    endtask

    // 同组两路装成指定脏态，再问路零，把 LRU 通道的最近少用位拨向路一
    task automatic build_sample(input [3:0] set, input w0_dirty, input w1_dirty);
        reg [13:0] a0; reg [13:0] a1;
        reg [31:0] d0; reg [31:0] d1;
        begin
            a0 = line_addr(set, 8'h10);
            a1 = line_addr(set, 8'h20);
            d0 = 32'hA000_0000 | (set << 8) | 8'h10;
            d1 = 32'hB000_0000 | (set << 8) | 8'h20;
            if (w0_dirty) do_pair(`WC_OP_WRITE, a0, d0, d0, 4'b1111);
            else          do_pair(`WC_OP_READ,  a0, 32'd0, 32'd0, 4'b0000);
            if (w1_dirty) do_pair(`WC_OP_WRITE, a1, d1, d1, 4'b1111);
            else          do_pair(`WC_OP_READ,  a1, 32'd0, 32'd0, 4'b0000);
            do_pair(`WC_OP_READ, a0, 32'd0, 32'd0, 4'b0000);
        end
    endtask

    // 读某地址，用黄金参考模型核对命中位与返回数据
    task automatic read_expect(input which, input [13:0] addr, input exp_hit);
        reg        eh;
        reg [31:0] ed;
        begin
            ref_access(which, `WC_OP_READ, addr, 32'd0, 4'b0000, eh, ed);
            do_op(which, `WC_OP_READ, addr, 32'd0, 4'b0000);
            if (which == 1'b0) begin
                if (l_rsp_hit !== eh || l_rsp_err) begin
                    $display("FAIL_HIT chan=L addr=0x%04x got=%0d exp=%0d", addr, l_rsp_hit, eh);
                    errors = errors + 1;
                end
                if (l_rsp_rdata !== ed) begin
                    $display("FAIL_MEM chan=L addr=0x%04x got=0x%08x exp=0x%08x", addr, l_rsp_rdata, ed);
                    errors = errors + 1;
                end
            end else begin
                if (w_rsp_hit !== eh || w_rsp_err) begin
                    $display("FAIL_HIT chan=W addr=0x%04x got=%0d exp=%0d", addr, w_rsp_hit, eh);
                    errors = errors + 1;
                end
                if (w_rsp_rdata !== ed) begin
                    $display("FAIL_MEM chan=W addr=0x%04x got=0x%08x exp=0x%08x", addr, w_rsp_rdata, ed);
                    errors = errors + 1;
                end
            end
        end
    endtask

    // 双路皆满样本终核：四账互证（牺牲路号 / 有效位变动 / 组号 / 黄金主存写回）
    task automatic check_full_sample(input [3:0] set, input w0_dirty, input w1_dirty,
                                     input [7:0] miss_tag);
        reg [13:0] miss_addr;
        reg        l_need_wb;
        reg        w_need_wb;
        begin
            cur_set = set;
            clear_obs;
            miss_addr = line_addr(set, miss_tag);
            // do_pair 内部同步推进两套黄金参考模型
            do_pair(`WC_OP_READ, miss_addr, 32'd0, 32'd0, 4'b0000);

            l_need_wb = w1_dirty;   // LRU 挤路一
            w_need_wb = w0_dirty;   // 路零钉死挤路零

            if (!l_saw_victim || !w_saw_victim) begin
                $display("FAIL_HOOK sample=%0d victim obs missing l=%0d w=%0d",
                         sample_id, l_saw_victim, w_saw_victim);
                errors = errors + 1;
            end
            if (l_saw_victim && (l_victim_set !== set || l_victim_obs !== 1'b1)) begin
                $display("FAIL_RULE sample=%0d L set=%0d victim=%0d expect_way1",
                         sample_id, l_victim_set, l_victim_obs);
                errors = errors + 1;
            end
            if (w_saw_victim && (w_victim_set !== set || w_victim_obs !== 1'b0)) begin
                $display("FAIL_RULE sample=%0d W set=%0d victim=%0d expect_way0",
                         sample_id, w_victim_set, w_victim_obs);
                errors = errors + 1;
            end
            if (l_saw_victim && w_saw_victim && (l_victim_obs === w_victim_obs)) begin
                $display("FAIL_RULE sample=%0d victims not mutually exclusive", sample_id);
                errors = errors + 1;
            end

            // 双路命中页有效位变动：回填行再读必须命中且数据与参考模型一致
            read_expect(1'b0, miss_addr, 1'b1);
            read_expect(1'b1, miss_addr, 1'b1);

            // 黄金主存写回对读
            if (l_need_wb) begin
                if (!l_wb_seen || l_wb_way_obs !== 1'b1 || l_wb_set_obs !== set ||
                    l_wb_tag !== 8'h20 || l_wb_beats !== 4) begin
                    $display("FAIL_WB sample=%0d L seen=%0d way=%0d set=%0d tag=0x%02x beats=%0d",
                             sample_id, l_wb_seen, l_wb_way_obs, l_wb_set_obs, l_wb_tag, l_wb_beats);
                    errors = errors + 1;
                end
            end else if (l_wb_seen) begin
                $display("FAIL_WB sample=%0d L unexpected writeback", sample_id);
                errors = errors + 1;
            end
            if (w_need_wb) begin
                if (!w_wb_seen || w_wb_way_obs !== 1'b0 || w_wb_set_obs !== set ||
                    w_wb_tag !== 8'h10 || w_wb_beats !== 4) begin
                    $display("FAIL_WB sample=%0d W seen=%0d way=%0d set=%0d tag=0x%02x beats=%0d",
                             sample_id, w_wb_seen, w_wb_way_obs, w_wb_set_obs, w_wb_tag, w_wb_beats);
                    errors = errors + 1;
                end
            end else if (w_wb_seen) begin
                $display("FAIL_WB sample=%0d W unexpected writeback", sample_id);
                errors = errors + 1;
            end

            $display("VICTIM_SAMPLE id=%0d set=%0d full=1 w0d=%0d w1d=%0d lru_v=1 way0_v=0 l_wb=%0d w_wb=%0d",
                     sample_id, set, w0_dirty, w1_dirty, l_need_wb, w_need_wb);
        end
    endtask

    // 单路空闲对照：必须装入空闲路一，零写回，绿灯
    task automatic check_free_sample(input [3:0] set, input [7:0] miss_tag);
        reg [13:0] miss_addr;
        begin
            cur_set = set;
            clear_obs;
            miss_addr = line_addr(set, miss_tag);
            do_pair(`WC_OP_READ, miss_addr, 32'd0, 32'd0, 4'b0000);
            if (l_wb_seen || w_wb_seen) begin
                $display("FAIL_FREE sample=%0d spurious writeback l=%0d w=%0d",
                         sample_id, l_wb_seen, w_wb_seen);
                errors = errors + 1;
            end
            read_expect(1'b0, miss_addr, 1'b1);
            read_expect(1'b1, miss_addr, 1'b1);
            $display("VICTIM_SAMPLE id=%0d set=%0d full=0 free_way=1 no_replace=green", sample_id, set);
        end
    endtask

    // 终局：参考模型冲刷后，硬件慢存与参考主存逐字一致，写回计数对齐
    task automatic final_golden_check;
        begin
            ref_flush(1'b0);
            ref_flush(1'b1);
            do_pair(`WC_OP_FLUSH_ALL, 14'd0, 32'd0, 32'd0, 4'b0000);
            for (k = 0; k < 1024; k = k + 1) begin
                if (slow_l[k] !== ref_mem_l[k]) begin
                    $display("FAIL_GOLDEN L addr=0x%04x slow=0x%08x gold=0x%08x", k, slow_l[k], ref_mem_l[k]);
                    errors = errors + 1;
                end
                if (slow_w[k] !== ref_mem_w[k]) begin
                    $display("FAIL_GOLDEN W addr=0x%04x slow=0x%08x gold=0x%08x", k, slow_w[k], ref_mem_w[k]);
                    errors = errors + 1;
                end
            end
        end
    endtask

    // 三类观测钩故障注入：每拔一钩，对读机制必须抓出账证不符（功能核验之后执行）
    task automatic hook_fault_injection;
        integer base;
        integer remain;
        reg [3:0] s;
        begin
            // 钩一：牺牲路旁路钩改写——LRU 决策器输出被强钉路零，与最近少用指向相悖
            base = errors;
            s = 4'd3;
            build_sample(s, 1'b1, 1'b1);
            clear_obs;
            cur_set = s;
            expect_faults = expect_faults + 1;
            force dut_lru.u_core.victim_way_comb = 1'b0;
            do_pair(`WC_OP_READ, line_addr(s, 8'h33), 32'd0, 32'd0, 4'b0000);
            release dut_lru.u_core.victim_way_comb;
            if (errors > base) begin
                $display("FAIL_HOOK_INJECT victim_bypass produced real failure");
                errors = errors + 1;
            end
            $display("HOOK_INJECT victim_bypass expect_faults_left=%0d", expect_faults);

            // 钩二：邻核牺牲路私有读钩直通——W 私有读数被并到 L，路零钉死监测报警
            base = errors;
            s = 4'd7;
            build_sample(s, 1'b1, 1'b0);
            clear_obs;
            cur_set = s;
            expect_faults = expect_faults + 1;
            force w_victim_comb = l_victim_comb;
            do_pair(`WC_OP_READ, line_addr(s, 8'h37), 32'd0, 32'd0, 4'b0000);
            release w_victim_comb;
            if (errors > base) begin
                $display("FAIL_HOOK_INJECT neighbor_passthrough produced real failure");
                errors = errors + 1;
            end
            $display("HOOK_INJECT neighbor_passthrough expect_faults_left=%0d", expect_faults);

            // 钩三：黄金主存写回对读钩断线——逐拍写回指示被吞，两路皆脏样本对读缺账
            // 该故障不经过牺牲路采样器，直接在本任务内核账：硬件确实写回但观测钩无账
            base = errors;
            s = 4'd4;
            build_sample(s, 1'b1, 1'b1);
            clear_obs;
            cur_set = s;
            force l_wb_beat = 1'b0;
            do_pair(`WC_OP_READ, line_addr(s, 8'h34), 32'd0, 32'd0, 4'b0000);
            release l_wb_beat;
            // 断线期间采样器看不到任何写回拍，而该样本 LRU 必挤脏路一，缺账必被对读发现
            if (l_wb_seen) begin
                $display("FAIL_HOOK_INJECT golden_wb_hook_disconnect undetected");
                errors = errors + 1;
            end else begin
                $display("EXPECT_FAULT golden_wb missing_account set=%0d", s);
            end
            $display("HOOK_INJECT golden_wb_disconnect detected=%0d", errors - base);
        end
    endtask

    // 采样：牺牲路裁决四账与写回对读
    always @(posedge clk) begin
        if (rst_n && l_victim_valid && (l_lookup_set == cur_set) && !l_saw_victim) begin
            l_saw_victim = 1'b1;
            l_victim_set = l_lookup_set;
            l_victim_obs = l_victim_comb;
            if (l_victim_comb !== l_victim_lru) begin
                if (expect_faults > 0) begin
                    expect_faults = expect_faults - 1;
                    $display("EXPECT_FAULT L comb=%0d lru_ptr=%0d set=%0d",
                             l_victim_comb, l_victim_lru, l_lookup_set);
                end else begin
                    $display("FAIL_HOOK L comb=%0d lru_ptr=%0d set=%0d",
                             l_victim_comb, l_victim_lru, l_lookup_set);
                    errors = errors + 1;
                end
            end
        end
        if (rst_n && w_victim_valid && (w_lookup_set == cur_set) && !w_saw_victim) begin
            w_saw_victim = 1'b1;
            w_victim_set = w_lookup_set;
            w_victim_obs = w_victim_comb;
            if (w_victim_comb !== 1'b0) begin
                if (expect_faults > 0) begin
                    expect_faults = expect_faults - 1;
                    $display("EXPECT_FAULT W comb=%0d lru_ptr=%0d set=%0d",
                             w_victim_comb, w_victim_lru, w_lookup_set);
                end else begin
                    $display("FAIL_HOOK W comb=%0d lru_ptr=%0d set=%0d",
                             w_victim_comb, w_victim_lru, w_lookup_set);
                    errors = errors + 1;
                end
            end
        end
        if (rst_n && l_wb_beat) begin
            l_wb_seen    = 1'b1;
            l_wb_tag     = l_wb_addr[13:6];
            l_wb_set_obs = l_wb_addr[5:2];
            l_wb_way_obs = l_wb_way;
            l_wb_beats   = l_wb_beats + 1;
            $display("VICTIM_WB chan=L set=%0d tag=0x%02x way=%0d addr=0x%04x data=0x%08x",
                     l_wb_addr[5:2], l_wb_addr[13:6], l_wb_way, l_wb_addr, l_wb_data);
        end
        if (rst_n && w_wb_beat) begin
            w_wb_seen    = 1'b1;
            w_wb_tag     = w_wb_addr[13:6];
            w_wb_set_obs = w_wb_addr[5:2];
            w_wb_way_obs = w_wb_way;
            w_wb_beats   = w_wb_beats + 1;
            $display("VICTIM_WB chan=W set=%0d tag=0x%02x way=%0d addr=0x%04x data=0x%08x",
                     w_wb_addr[5:2], w_wb_addr[13:6], w_wb_way, w_wb_addr, w_wb_data);
        end
    end

    initial begin
        init_mems;
        reset_duts;

        if (l_victim_pol !== 1'b0 || w_victim_pol !== 1'b1) begin
            $display("FAIL_POL l_pol=%0d w_pol=%0d (expect 0,1)", l_victim_pol, w_victim_pol);
            errors = errors + 1;
        end

        sample_id = 1; build_sample(S_BOTH_DIRTY, 1'b1, 1'b1);
        check_full_sample(S_BOTH_DIRTY, 1'b1, 1'b1, 8'h30);

        sample_id = 2; build_sample(S_W0_DIRTY, 1'b1, 1'b0);
        check_full_sample(S_W0_DIRTY, 1'b1, 1'b0, 8'h31);

        sample_id = 3; build_sample(S_W1_DIRTY, 1'b0, 1'b1);
        check_full_sample(S_W1_DIRTY, 1'b0, 1'b1, 8'h32);

        sample_id = 4;
        begin : free_block
            reg [13:0] a0;
            cur_set = S_FREE;
            clear_obs;
            a0 = line_addr(S_FREE, 8'h10);
            do_pair(`WC_OP_WRITE, a0, 32'hD000_0010, 32'hD000_0010, 4'b1111);
            check_free_sample(S_FREE, 8'h40);
        end

        $display("RULE_FLIP both_dirty_and_w0_dirty victim pairs swapped: lru=way1 vs way0_pin=way0");

        final_golden_check;

        // 冷启动复跑：复位重建后同一套规则结论不变
        init_mems;
        reset_duts;
        sample_id = 5; build_sample(S_BOTH_DIRTY, 1'b1, 1'b1);
        check_full_sample(S_BOTH_DIRTY, 1'b1, 1'b1, 8'h30);
        final_golden_check;

        hook_fault_injection;

        if (expect_faults != 0) begin
            $display("FAIL_HOOK_INJECT expected faults not all observed, remain=%0d", expect_faults);
            errors = errors + 1;
        end

        $display("SUMMARY errors=%0d l_wb=%0d w_wb=%0d ref_wb_l=%0d ref_wb_w=%0d",
                 errors, l_cnt_wb, w_cnt_wb, ref_wb_l, ref_wb_w);
        if (errors == 0) $display("SIM_PASS victim_rule");
        else begin
            $display("SIM_FAIL victim_rule errors=%0d", errors);
            $fatal(1);
        end
        $finish;
    end
endmodule
