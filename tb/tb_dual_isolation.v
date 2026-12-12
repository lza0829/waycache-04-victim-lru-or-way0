`timescale 1ns/1ps
`include "waycache_defs.vh"

// 双通道隔离并跑验证激励：通道甲与通道乙访问同组号不同数据时互不污染
module tb_dual_isolation;
    reg clk;
    reg rst_n;

    reg a_req_valid, b_req_valid;
    wire a_req_ready, b_req_ready;
    reg [1:0] a_req_op, b_req_op;
    reg [13:0] a_req_addr, b_req_addr;
    reg [31:0] a_req_wdata, b_req_wdata;
    reg [3:0]  a_req_wstrb, b_req_wstrb;
    wire a_rsp_valid, b_rsp_valid;
    wire [31:0] a_rsp_rdata, b_rsp_rdata;
    wire a_rsp_hit, b_rsp_hit, a_rsp_err, b_rsp_err;

    wire a_mem_req_valid, a_mem_req_write, b_mem_req_valid, b_mem_req_write;
    wire [13:0] a_mem_req_addr, b_mem_req_addr;
    wire [31:0] a_mem_req_wdata, b_mem_req_wdata;
    reg a_mem_req_ready, a_mem_rsp_valid, b_mem_req_ready, b_mem_rsp_valid;
    reg [31:0] a_mem_rsp_rdata, b_mem_rsp_rdata;
    wire [15:0] a_cnt_miss, a_cnt_wb, b_cnt_miss, b_cnt_wb;
    // 牺牲路私有读钩：甲乙各持一份，并发探测必须彼此分开
    wire        a_victim_comb, a_victim_pol, a_victim_valid, a_wb_fire, a_wb_beat, a_wb_way;
    wire [3:0]  a_lookup_set;
    wire        b_victim_comb, b_victim_pol, b_victim_valid, b_wb_fire, b_wb_beat, b_wb_way;
    wire [3:0]  b_lookup_set;

    reg [31:0] mem_a [0:1023];
    reg [31:0] mem_b [0:1023];
    integer i;
    integer errors;
    // 并发探测登记：同组号下甲乙各自的牺牲路私有读数与写回来路
    integer a_probe_hits;
    integer b_probe_hits;
    reg     a_probe_way;
    reg     b_probe_way;
    reg [3:0] probe_set;
    integer a_priv_wb;
    integer b_priv_wb;

    dual_bank_guard dut (
        .clk             (clk),
        .rst_n           (rst_n),
        .a_req_valid     (a_req_valid),
        .a_req_ready     (a_req_ready),
        .a_req_op        (a_req_op),
        .a_req_addr      (a_req_addr),
        .a_req_wdata     (a_req_wdata),
        .a_req_wstrb     (a_req_wstrb),
        .a_rsp_valid     (a_rsp_valid),
        .a_rsp_rdata     (a_rsp_rdata),
        .a_rsp_hit       (a_rsp_hit),
        .a_rsp_err       (a_rsp_err),
        .a_mem_req_valid (a_mem_req_valid),
        .a_mem_req_write (a_mem_req_write),
        .a_mem_req_addr  (a_mem_req_addr),
        .a_mem_req_wdata (a_mem_req_wdata),
        .a_mem_req_ready (a_mem_req_ready),
        .a_mem_rsp_valid (a_mem_rsp_valid),
        .a_mem_rsp_rdata (a_mem_rsp_rdata),
        .a_mem_rsp_err   (1'b0),
        .a_cnt_miss      (a_cnt_miss),
        .a_cnt_wb        (a_cnt_wb),
        .b_req_valid     (b_req_valid),
        .b_req_ready     (b_req_ready),
        .b_req_op        (b_req_op),
        .b_req_addr      (b_req_addr),
        .b_req_wdata     (b_req_wdata),
        .b_req_wstrb     (b_req_wstrb),
        .b_rsp_valid     (b_rsp_valid),
        .b_rsp_rdata     (b_rsp_rdata),
        .b_rsp_hit       (b_rsp_hit),
        .b_rsp_err       (b_rsp_err),
        .b_mem_req_valid (b_mem_req_valid),
        .b_mem_req_write (b_mem_req_write),
        .b_mem_req_addr  (b_mem_req_addr),
        .b_mem_req_wdata (b_mem_req_wdata),
        .b_mem_req_ready (b_mem_req_ready),
        .b_mem_rsp_valid (b_mem_rsp_valid),
        .b_mem_rsp_rdata (b_mem_rsp_rdata),
        .b_mem_rsp_err   (1'b0),
        .b_cnt_miss      (b_cnt_miss),
        .b_cnt_wb        (b_cnt_wb),
        .a_dbg_victim_comb  (a_victim_comb),
        .a_dbg_victim_pol   (a_victim_pol),
        .a_dbg_victim_valid (a_victim_valid),
        .a_dbg_lookup_set   (a_lookup_set),
        .a_dbg_wb_fire      (a_wb_fire),
        .a_dbg_wb_beat      (a_wb_beat),
        .a_dbg_wb_way       (a_wb_way),
        .b_dbg_victim_comb  (b_victim_comb),
        .b_dbg_victim_pol   (b_victim_pol),
        .b_dbg_victim_valid (b_victim_valid),
        .b_dbg_lookup_set   (b_lookup_set),
        .b_dbg_wb_fire      (b_wb_fire),
        .b_dbg_wb_beat      (b_wb_beat),
        .b_dbg_wb_way       (b_wb_way)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    // 独立 1 拍响应慢存甲与乙
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_mem_req_ready <= 1'b1;
            a_mem_rsp_valid <= 1'b0;
            a_mem_rsp_rdata <= 32'd0;
            b_mem_req_ready <= 1'b1;
            b_mem_rsp_valid <= 1'b0;
            b_mem_rsp_rdata <= 32'd0;
        end else begin
            a_mem_rsp_valid <= 1'b0;
            if (a_mem_req_valid && a_mem_req_ready) begin
                a_mem_rsp_valid <= 1'b1;
                if (a_mem_req_write) mem_a[a_mem_req_addr[9:0]] <= a_mem_req_wdata;
                else a_mem_rsp_rdata <= mem_a[a_mem_req_addr[9:0]];
            end
            b_mem_rsp_valid <= 1'b0;
            if (b_mem_req_valid && b_mem_req_ready) begin
                b_mem_rsp_valid <= 1'b1;
                if (b_mem_req_write) mem_b[b_mem_req_addr[9:0]] <= b_mem_req_wdata;
                else b_mem_rsp_rdata <= mem_b[b_mem_req_addr[9:0]];
            end
        end
    end

    // 双线程并发探测：同组号下甲乙牺牲路私有读数各自登记，严禁串改
    always @(posedge clk) begin
        if (rst_n && a_victim_valid && (a_lookup_set == probe_set) && a_probe_hits == 0) begin
            a_probe_hits = 1;
            a_probe_way  = a_victim_comb;
        end
        if (rst_n && b_victim_valid && (b_lookup_set == probe_set) && b_probe_hits == 0) begin
            b_probe_hits = 1;
            b_probe_way  = b_victim_comb;
        end
        if (rst_n && a_wb_fire) a_priv_wb = a_priv_wb + 1;
        if (rst_n && b_wb_fire) b_priv_wb = b_priv_wb + 1;
    end

    task automatic run_a(input [1:0] op, input [13:0] addr, input [31:0] wdata);
        begin
            @(negedge clk); while (!a_req_ready) @(negedge clk);
            a_req_valid = 1'b1; a_req_op = op; a_req_addr = addr; a_req_wdata = wdata; a_req_wstrb = 4'b1111;
            @(negedge clk); a_req_valid = 1'b0;
            while (!a_rsp_valid) @(posedge clk);
            $display("BANK_A op=%0d addr=0x%04x hit=%0d rdata=0x%08x", op, addr, a_rsp_hit, a_rsp_rdata);
        end
    endtask

    task automatic run_b(input [1:0] op, input [13:0] addr, input [31:0] wdata);
        begin
            @(negedge clk); while (!b_req_ready) @(negedge clk);
            b_req_valid = 1'b1; b_req_op = op; b_req_addr = addr; b_req_wdata = wdata; b_req_wstrb = 4'b1111;
            @(negedge clk); b_req_valid = 1'b0;
            while (!b_rsp_valid) @(posedge clk);
            $display("BANK_B op=%0d addr=0x%04x hit=%0d rdata=0x%08x", op, addr, b_rsp_hit, b_rsp_rdata);
        end
    endtask

    initial begin
        errors = 0;
        a_probe_hits = 0; b_probe_hits = 0;
        a_probe_way = 1'b0; b_probe_way = 1'b0;
        probe_set = 4'd4;
        a_priv_wb = 0; b_priv_wb = 0;
        a_req_valid = 1'b0; b_req_valid = 1'b0;
        a_req_op = 2'd0; b_req_op = 2'd0;
        a_req_addr = 14'd0; b_req_addr = 14'd0;
        a_req_wdata = 32'd0; b_req_wdata = 32'd0;
        a_req_wstrb = 4'b1111; b_req_wstrb = 4'b1111;
        for (i = 0; i < 1024; i = i + 1) begin
            mem_a[i] = 32'hAA00_0000 | i;
            mem_b[i] = 32'hBB00_0000 | i;
        end

        rst_n = 1'b0;
        repeat (4) @(posedge clk);
        rst_n = 1'b1;
        repeat (2) @(posedge clk);

        // 甲乙同时访问相同字地址 0x0010（组 4），写入截然不同的数据
        run_a(`WC_OP_WRITE, 14'h0010, 32'hA1A1_0010);
        run_b(`WC_OP_WRITE, 14'h0010, 32'hB2B2_0010);

        // 甲触发组 4 三路冲突替换写回，不应影响乙的命中与数据
        run_a(`WC_OP_WRITE, 14'h0050, 32'hA1A1_0050);
        run_a(`WC_OP_WRITE, 14'h0090, 32'hA1A1_0090);

        run_b(`WC_OP_READ,  14'h0010, 32'd0);
        if (!b_rsp_hit || b_rsp_rdata !== 32'hB2B2_0010 || b_cnt_wb !== 16'd0) errors = errors + 1;

        run_a(`WC_OP_READ,  14'h0010, 32'd0);
        if (a_rsp_rdata !== 32'hA1A1_0010 || a_cnt_wb < 16'd1) errors = errors + 1;

        // 同组号双线程并发探测：甲乙在组 4 各自制造双路皆满缺失，私有牺牲路读数分开
        // 甲：组 4 已两路占用，再问路零刷新历史，随后新标记缺失，LRU 牺牲路应为路一
        run_a(`WC_OP_READ,  14'h0010, 32'd0);
        // 乙：组 4 仅一路占用，先补第二路，再问路零，再发新标记缺失
        run_b(`WC_OP_WRITE, 14'h0050, 32'hB2B2_0050);
        run_b(`WC_OP_READ,  14'h0010, 32'd0);
        fork
            run_a(`WC_OP_READ, 14'h00D0, 32'd0);
            run_b(`WC_OP_READ, 14'h00D0, 32'd0);
        join
        if (a_probe_hits == 0 || b_probe_hits == 0) begin
            $display("FAIL_PRIV_PROBE missing private victim read a=%0d b=%0d",
                     a_probe_hits, b_probe_hits);
            errors = errors + 1;
        end
        // 两份私有读数独立登记；同策略下数值可相同，但来源寄存器互不串账
        $display("PRIV_PROBE set=%0d a_victim=%0d b_victim=%0d a_priv_wb=%0d b_priv_wb=%0d",
                 probe_set, a_probe_way, b_probe_way, a_priv_wb, b_priv_wb);
        // 隔离判据：各通道私有写回钩计数必须与各自硬件计数器一致，账目不得互串
        if (a_priv_wb !== a_cnt_wb || b_priv_wb !== b_cnt_wb) begin
            $display("FAIL_PRIV_WB hook a=%0d/cnt=%0d b=%0d/cnt=%0d",
                     a_priv_wb, a_cnt_wb, b_priv_wb, b_cnt_wb);
            errors = errors + 1;
        end
        // 甲的替换活动必然多于乙（甲先制造三路冲突），私有读数须体现这条独立轨迹
        if (a_priv_wb <= b_priv_wb) begin
            $display("FAIL_PRIV_ACCT a_priv_wb=%0d b_priv_wb=%0d expected a>b",
                     a_priv_wb, b_priv_wb);
            errors = errors + 1;
        end
        // 策略身份钩两通道一致且可读
        if (a_victim_pol !== b_victim_pol) begin
            $display("FAIL_PRIV_POL a_pol=%0d b_pol=%0d", a_victim_pol, b_victim_pol);
            errors = errors + 1;
        end

        $display("SUMMARY a_miss=%0d a_wb=%0d b_miss=%0d b_wb=%0d errors=%0d",
                 a_cnt_miss, a_cnt_wb, b_cnt_miss, b_cnt_wb, errors);
        if (errors == 0) begin
            $display("SIM_PASS dual_isolation");
        end else begin
            $display("SIM_FAIL dual_isolation errors=%0d", errors);
            $fatal(1);
        end
        $finish;
    end
endmodule
