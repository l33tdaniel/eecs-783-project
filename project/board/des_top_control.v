// des_top_control.v -- DES/FSM/noise top with an independent DES halt input.
// The enclosing wrapper supplies the clock and synchronized controls.
// sel_sw selects a vector when sel_sw_en is high; otherwise the FSM
// cycles through vectors 0..9. PASS/FAIL holds the last comparison.
// Debug buses expose the noise state for simulation and synthesis.
// halt_des resets DES/FSM while leaving the noise load independent.
// Board wiring and clock division are in board/haha_control_top.v.
`timescale 1ns / 1ps

module des_top_control #(
    parameter WITH_NOISE = 1
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [3:0]  sel_sw,
    input  wire        sel_sw_en,
    input  wire        halt_des,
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

    // Parallel noise load: shares only clk/rst/enable -- no DES signals in,
    // no junk signals out into the datapath. (Project step 2c.)
    generate
        if (WITH_NOISE) begin : g_noise
            noise_gen u_noise (
                .clk      (clk),
                .rst_n    (rst_n),
                .noise_en (noise_en),
                .lfsr_q   (lfsr_dbg),
                .junk_q   (noise_dbg_junk),
                .acc_q    (noise_dbg_acc)
            );
        end else begin : g_no_noise
            assign lfsr_dbg = 32'd0;
            assign noise_dbg_junk = 64'd0;
            assign noise_dbg_acc = 64'd0;
        end
    endgenerate

endmodule
