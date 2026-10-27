`timescale 1ns / 1ps
// Self-checking direct-core vectors, exact round sequence, and 30 completed
// controller comparisons per noise mode. A timeout/failure exits nonzero.
module des_top_tb;
    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;
    reg [3:0] sel_sw = 0;
    reg sel_sw_en = 0, noise_en = 0;
    wire [3:0] status_sel;
    wire pass_led, fail_led;
    wire [7:0] err_count;
    wire [31:0] lfsr_dbg;
    wire [63:0] noise_dbg_junk, noise_dbg_acc;
    des_top u_top (
        .clk(clk), .rst_n(rst_n), .sel_sw(sel_sw), .sel_sw_en(sel_sw_en),
        .noise_en(noise_en), .status_sel(status_sel), .pass_led(pass_led),
        .fail_led(fail_led), .err_count(err_count), .lfsr_dbg(lfsr_dbg),
        .noise_dbg_junk(noise_dbg_junk), .noise_dbg_acc(noise_dbg_acc)
    );
    // Same controller/DES configuration used as the synthesis baseline.
    wire [3:0] baseline_sel;
    wire baseline_pass, baseline_fail;
    wire [7:0] baseline_errors;
    wire [31:0] baseline_lfsr;
    wire [63:0] baseline_junk, baseline_acc;
    des_top #(.WITH_NOISE(0)) u_baseline (
        .clk(clk), .rst_n(rst_n), .sel_sw(sel_sw), .sel_sw_en(sel_sw_en),
        .noise_en(noise_en), .status_sel(baseline_sel), .pass_led(baseline_pass),
        .fail_led(baseline_fail), .err_count(baseline_errors),
        .lfsr_dbg(baseline_lfsr), .noise_dbg_junk(baseline_junk), .noise_dbg_acc(baseline_acc)
    );
    always @(posedge clk) begin
        #2;
        if (rst_n && ({baseline_sel, baseline_pass, baseline_fail, baseline_errors} !==
                     {status_sel, pass_led, fail_led, err_count} ||
                     u_baseline.ct_w !== u_top.ct_w || baseline_lfsr !== 0 ||
                     baseline_junk !== 0 || baseline_acc !== 0))
            $fatal(1, "Baseline and noise-enabled design behavior diverged");
    end
    reg start = 0;
    reg [63:0] k = 0, pt = 0;
    wire done, busy;
    wire [63:0] ct;
    wire [4:0] round_no;
    des_core u_core (.clk(clk), .rst_n(rst_n), .start(start), .key(k),
        .plaintext(pt), .ciphertext(ct), .done(done), .round_no(round_no), .busy(busy));

    integer i, completed_off = 0, completed_on = 0;
    reg [31:0] frozen_lfsr;
    reg [63:0] frozen_junk, frozen_acc;
    reg [63:0] xk [0:15], xp [0:15], xc [0:15];
    initial begin
        #100000 $fatal(1, "TIMEOUT: encryption/controller stopped making progress");
    end

    // Check every round, rather than merely counting distinct round numbers.
    task encrypt_check;
        input [63:0] key_in, pt_in, expected;
        integer r;
        begin
            @(negedge clk); k = key_in; pt = pt_in; start = 1;
            @(negedge clk); start = 0;
            for (r = 1; r <= 16; r = r + 1) begin
                if (round_no !== r || busy !== 1'b1 || done !== 1'b0)
                    $fatal(1, "Wrong round sequence at round %0d", r);
                @(negedge clk);
            end
            if (round_no !== 0 || busy !== 1'b1)
                $fatal(1, "Missing final-permutation slot");
            @(negedge clk);
            if (done !== 1'b1 || busy !== 1'b0 || ct !== expected)
                $fatal(1, "Wrong ciphertext: got %h expected %h", ct, expected);
        end
    endtask

    task check_run;
        input [3:0] expected_sel;
        begin
            wait (u_top.u_fsm.state == 2);  // S_CHECK, before comparison edge
            @(posedge clk); #1;
            if (status_sel !== expected_sel || pass_led !== 1'b1 ||
                fail_led !== 1'b0 || err_count !== 0)
                $fatal(1, "Controller compare failed, combo %0d", expected_sel);
        end
    endtask

    // Check actual integrated start-to-start timing on every run.
    time previous_start = 0;
    always @(posedge u_top.start) begin
        if (rst_n && previous_start != 0 && $time - previous_start != 410)
            $fatal(1, "Expected 41 clocks between starts");
        previous_start = $time;
    end
    always @(negedge rst_n) previous_start = 0;

    initial begin
        $dumpfile("tb/des_top_tb.vcd");
        $dumpvars(0, des_top_tb);
        #23 rst_n = 1;
        `include "vectors_extra.vh"
        for (i = 0; i < 16; i = i + 1)
            encrypt_check(xk[i], xp[i], xc[i]);
        $display("random vectors: 16/16 PASS; exact 1..16 round sequence PASS");

        // Restart the integrated DUT so coverage starts at combination zero.
        @(negedge clk); rst_n = 0;
        @(negedge clk); rst_n = 1;
        frozen_lfsr = lfsr_dbg; frozen_junk = noise_dbg_junk; frozen_acc = noise_dbg_acc;
        for (i = 0; i < 30; i = i + 1) begin
            check_run(i % 10);
            if (lfsr_dbg !== frozen_lfsr || noise_dbg_junk !== frozen_junk ||
                noise_dbg_acc !== frozen_acc) $fatal(1, "Noise changed while disabled");
            completed_off = completed_off + 1;
        end
        $display("top loop: %0d completed comparisons PASS (noise OFF)", completed_off);
        wait (u_top.u_des.round_no == 8);
        @(negedge clk);
        if (!u_top.busy) $fatal(1, "Noise switch must occur during encryption");
        noise_en = 1;
        for (i = 0; i < 30; i = i + 1) begin
            check_run(i % 10);
            if (lfsr_dbg === frozen_lfsr || noise_dbg_acc === frozen_acc)
                $fatal(1, "Noise did not switch while enabled");
            completed_on = completed_on + 1;
        end
        $display("top loop: %0d completed comparisons PASS (noise ON, enabled in round 8)", completed_on);

        // A manual switch change during a run must take effect only next run.
        wait (u_top.u_des.round_no == 8);
        @(negedge clk); sel_sw_en = 1; sel_sw = 7;
        check_run(0); check_run(7); check_run(7);
        @(negedge clk); sel_sw = 10; // invalid manual code resumes auto-advance
        check_run(7); check_run(8);
        $display("manual selection / invalid selection fallback PASS");
        $display("baseline/noise-enabled DES equivalence PASS");
        $display("ALL TESTS PASSED");
        $finish;
    end
endmodule
