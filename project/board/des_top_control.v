// des_top_control.v -- DES/FSM/noise top with an independent DES halt input.
// The enclosing wrapper supplies the clock and synchronized controls.
// sel_sw selects a vector when sel_sw_en is high; otherwise the FSM
// cycles through vectors 0..9. PASS/FAIL holds the last comparison.
// Debug buses expose the noise state for simulation and synthesis.
// halt_des resets DES/FSM while leaving the noise load independent.
// Board wiring and clock division are in board/haha_control_top.v.
`timescale 1ns / 1ps

module des_top_control #(
    parameter WITH_NOISE = 1,
    parameter NOISE_LOADS = 1,
    parameter RANDOM_ENABLE = 0
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [3:0]  sel_sw,
    input  wire        sel_sw_en,
    input  wire        halt_des,
    input  wire        noise_clk,
    input  wire        noise_rst_n,
    input  wire        noise_en,
    output wire        burst_marker,
    output wire [3:0]  status_sel,
    output wire        pass_led,
    output wire        fail_led,
    output wire [7:0]  err_count,
    output wire [31:0] lfsr_dbg,
    output wire [63:0] noise_dbg_junk,
    output wire [63:0] noise_dbg_acc
);

    wire        start, done, busy;
    wire [63:0] key_w, pt_w, ct_w;
    wire [4:0]  round_no;

    wire des_rst_n = rst_n & ~halt_des;

    fsm_ctrl #(
        .IDLE_GAP (8'd20)
    ) u_fsm (
        .clk       (clk),
        .rst_n     (des_rst_n),
        .sel_sw    (sel_sw),
        .sel_sw_en (sel_sw_en),
        .status_sel(status_sel),
        .start     (start),
        .done      (done),
        .ct_actual (ct_w),
        .key_o     (key_w),
        .pt_o      (pt_w),
        .pass_led  (pass_led),
        .fail_led  (fail_led),
        .err_count (err_count)
    );

    des_core u_des (
        .clk       (clk),
        .rst_n     (des_rst_n),
        .start     (start),
        .key       (key_w),
        .plaintext (pt_w),
        .ciphertext(ct_w),
        .done      (done),
        .round_no  (round_no),
        .busy      (busy)
    );

    assign burst_marker = start;

    // Parallel switching load with its own clock and reset controls.
    genvar load_index;
    generate
        if (WITH_NOISE) begin : g_noise
            wire [31:0] enable_bits;
            if (RANDOM_ENABLE) begin : g_random_enable
                reg [31:0] schedule;
                always @(posedge noise_clk or negedge noise_rst_n) begin
                    if (!noise_rst_n)
                        schedule <= 32'hC3D2_E1F7;
                    else if (noise_en)
                        schedule <= (schedule >> 1) ^
                                    (schedule[0] ? 32'h8020_0003 : 32'd0);
                end
                assign enable_bits = schedule;
            end else begin : g_continuous_enable
                assign enable_bits = 32'hFFFF_FFFF;
            end
            noise_gen u_noise (
                .clk      (noise_clk),
                .rst_n    (noise_rst_n),
                .noise_en (noise_en && enable_bits[0]),
                .lfsr_q   (lfsr_dbg),
                .junk_q   (noise_dbg_junk),
                .acc_q    (noise_dbg_acc)
            );
            // Keep the first load on the debug buses. The extra loads keep
            // their switching registers through noise_gen's preserve attributes.
            for (load_index = 1; load_index < NOISE_LOADS; load_index = load_index + 1) begin : g_extra_load
                localparam [31:0] LOAD_SEED = 32'h9E37_79B9 * load_index;
                noise_gen #(.SEED(LOAD_SEED)) u_noise (
                    .clk      (noise_clk),
                    .rst_n    (noise_rst_n),
                    .noise_en (noise_en && enable_bits[(7 * load_index) % 32]),
                    .lfsr_q   (),
                    .junk_q   (),
                    .acc_q    ()
                );
            end
        end else begin : g_no_noise
            assign lfsr_dbg = 32'd0;
            assign noise_dbg_junk = 64'd0;
            assign noise_dbg_acc = 64'd0;
        end
    endgenerate

endmodule
