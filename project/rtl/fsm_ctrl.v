// ---------------------------------------------------------------------------
// fsm_ctrl.v -- FSM that drives the DES core through 10 fixed
// plaintext/key combinations, checks every ciphertext, and loops forever.
//
// EECS 683/783 Project 3, Step 1b.
//
// Behavior (matches the assignment's "continue to iterate as long as the
// FPGA is on" requirement):
//   * On reset, starts at combination 0.
//   * Each combination: load key+plaintext from ROM, pulse start, wait for
//     done, compare against the expected ciphertext from ROM.
//   * PASS/FAIL reflects the latest comparison; err_count retains failures.
//   * A programmable IDLE_GAP of DES-idle cycles separates runs so that run
//     boundaries are easy to locate. Noise continues during this gap.
//   * After combination 9 it wraps back to combination 0 and repeats.
//   * sel_sw overrides the combination from the slide switches; the FSM
//     applies it at the next run boundary, leaving the active run unchanged.
//     status_sel shows the active combination.
// ---------------------------------------------------------------------------
`timescale 1ns / 1ps

module fsm_ctrl #(
    parameter IDLE_GAP = 8'd20          // DES-idle cycles between encryptions
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [3:0] sel_sw,           // 0..9 manual pick, 10..15 = auto-advance
    input  wire       sel_sw_en,        // 1 = switches control selection
    output reg  [3:0] status_sel,       // currently active combination
    output reg        start,            // pulse to DES core
    input  wire       done,
    input  wire [63:0] ct_actual,
    output reg  [63:0] key_o,
    output reg  [63:0] pt_o,
    output reg        pass_led,
    output reg        fail_led,
    output reg  [7:0] err_count
);

    localparam S_IDLE   = 2'd0,
               S_RUN    = 2'd1,
               S_CHECK  = 2'd2,
               S_GAP    = 2'd3;

    reg [1:0]  state;
    reg [3:0]  combo;
    reg [7:0]  gap_cnt;

    // ---- ROM: 10 (key, plaintext, expected-ciphertext) triples ----------
    // Ciphertexts are computed by the Python golden model, which was
    // differentially validated against OpenSSL and PyCryptodome
    // (sim/gen_vectors.py). See notes/vector_convention.md for the vector
    // conventions and independent checks.
    reg [63:0] rom_key [0:9];
    reg [63:0] rom_pt  [0:9];
    reg [63:0] rom_ct  [0:9];

    initial begin
        // [0] FIPS-46-3 App. B / Grabbe worked example (zero-ciphertext)
        rom_key[0] = 64'h0E32_9232_EA6D_0D73; rom_pt[0] = 64'h8787_8787_8787_8787; rom_ct[0] = 64'h0000_0000_0000_0000;
        // [1] allzero
        rom_key[1] = 64'h0000_0000_0000_0000; rom_pt[1] = 64'h0000_0000_0000_0000; rom_ct[1] = 64'h8CA6_4DE9_C1B1_23A7;
        // [2] allones
        rom_key[2] = 64'hFFFF_FFFF_FFFF_FFFF; rom_pt[2] = 64'hFFFF_FFFF_FFFF_FFFF; rom_ct[2] = 64'h7359_B216_3E4E_DC58;
        // [3] fips_now_is_t
        rom_key[3] = 64'h0123_4567_89AB_CDEF; rom_pt[3] = 64'h4E6F_7720_6973_2074; rom_ct[3] = 64'h3FA4_0E8A_984D_4815;
        // [4] weakkey_92
        rom_key[4] = 64'h0101_0101_0101_0101; rom_pt[4] = 64'h9292_9292_9292_9292; rom_ct[4] = 64'h6FE7_0641_4871_D4E0;
        // [5] descending key
        rom_key[5] = 64'hFEDC_BA98_7654_3210; rom_pt[5] = 64'h0123_4567_89AB_CDEF; rom_ct[5] = 64'hED39_D950_FA74_BCC4;
        // [6]
        rom_key[6] = 64'h1031_D0D5_4845_F1DE; rom_pt[6] = 64'h0000_0000_0000_0000; rom_ct[6] = 64'h65B8_75B8_7721_C838;
        // [7]
        rom_key[7] = 64'h0000_0000_0000_0000; rom_pt[7] = 64'hFFFF_FFFF_FFFF_FFFF; rom_ct[7] = 64'h3555_50B2_150E_2451;
        // [8]
        rom_key[8] = 64'h7C60_2242_4998_EEC8; rom_pt[8] = 64'h5BB3_78A1_0862_374F; rom_ct[8] = 64'h1CE4_B6C6_A2C9_43A3;
        // [9]
        rom_key[9] = 64'h0EDD_33D5_98EF_7694; rom_pt[9] = 64'h18E9_D4D8_17D6_D9D2; rom_ct[9] = 64'hAAF8_9A16_C970_F818;
    end

    wire [3:0] next_combo = (sel_sw_en && sel_sw <= 4'd9) ? sel_sw
                                                          : (combo == 4'd9 ? 4'd0 : combo + 4'd1);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE; combo <= 4'd0; status_sel <= 4'd0;
            start <= 1'b0; gap_cnt <= 8'd0;
            pass_led <= 1'b0; fail_led <= 1'b0; err_count <= 8'd0;
            key_o <= 64'd0; pt_o <= 64'd0;
        end else begin
            start <= 1'b0;
            case (state)
                S_IDLE: begin
                    key_o      <= rom_key[combo];
                    pt_o       <= rom_pt[combo];
                    status_sel <= combo;
                    start      <= 1'b1;
                    state      <= S_RUN;
                end
                S_RUN: if (done) state <= S_CHECK;
                S_CHECK: begin
                    if (ct_actual == rom_ct[combo]) begin
                        pass_led <= 1'b1; fail_led <= 1'b0;
                    end else begin
                        fail_led <= 1'b1; pass_led <= 1'b0;
                        if (err_count != 8'hFF) err_count <= err_count + 8'd1;
                    end
                    combo <= next_combo;
                    gap_cnt <= 8'd0;
                    state <= S_GAP;
                end
                S_GAP: begin
                    if (gap_cnt == IDLE_GAP - 8'd1) state <= S_IDLE;
                    else gap_cnt <= gap_cnt + 8'd1;
                end
                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
