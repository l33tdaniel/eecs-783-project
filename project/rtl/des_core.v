// ---------------------------------------------------------------------------
// des_core.v -- sequential (round-iterated) DES encryptor, one round/clock.
//
// EECS 683/783 Project 3, Step 1a.
//
// Architecture: classic Feistel datapath iterated in time. The 64-bit
// block is held in two 32-bit registers (L, R); one F-function evaluation
// (E -> XOR K_i -> 8x S-box -> P -> XOR) completes per clock cycle, so the
// 16 rounds occupy 16 consecutive cycles. Whether they can be distinguished
// in a power trace still needs to be checked with scope measurements.
//
// Occupancy: 18 clock slots (1 IP/key load + 16 rounds + 1 FP).
// done rises 17 periods after the edge accepting start; the FSM start pulse
// rises one period before acceptance. Integrated start-to-start period: 41.
//
// Table functions (des_ip/des_fp/des_e/des_p/des_pc1/des_pc2/des_s1..8)
// are machine-generated from validated DES tables -- see des_perm.vh.
// ---------------------------------------------------------------------------
`timescale 1ns / 1ps

module des_core (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        start,       // 1-cycle pulse, accepted when idle
    input  wire [63:0] key,         // 64-bit key (parity bits ignored by PC-1)
    input  wire [63:0] plaintext,
    output reg  [63:0] ciphertext,
    output reg         done,        // 1-cycle pulse when ciphertext valid
    output reg  [4:0]  round_no,    // 1..16 while a round is executing
    output wire        busy
);

    localparam S_IDLE  = 2'd0,
               S_ROUND = 2'd2,
               S_FINAL = 2'd3;

    // Fixed DES tables (IP/FP/E/P/PC1/PC2 + 8 S-box functions), generated
    // from validated tables -- file lives beside this one.
    `include "des_perm.vh"

    reg [1:0]  state;
    reg [31:0] l_r, r_r;      // Feistel halves (R block iterated by F)
    reg [27:0] c_r, d_r;      // key-schedule halves

    assign busy = (state != S_IDLE);

    // ---- key schedule: rotate C,D per round and select 48-bit subkey ----
    // Round i (1-based) rotates by SHIFT[i]. Rotation done combinationally
    // so the subkey is valid the same cycle the round is computed.
    function [27:0] rot;
        input [27:0] x;
        input        two;      // 0 = rotate left 1, 1 = rotate left 2
        begin
            rot = two ? {x[25:0], x[27:26]} : {x[26:0], x[27]};
        end
    endfunction

    // shift schedule as a function of round_no (1..16)
    function two_shift;
        input [4:0] rn;
        begin
            case (rn)
                5'd1, 5'd2, 5'd9, 5'd16: two_shift = 1'b0;   // rotate by 1
                default:                 two_shift = 1'b1;   // rotate by 2
            endcase
        end
    endfunction

    wire [27:0] c_n = rot(c_r, two_shift(round_no));
    wire [27:0] d_n = rot(d_r, two_shift(round_no));
    wire [47:0] subkey = des_pc2({c_n, d_n});

    // ---- F function ----
    wire [47:0] expanded = des_e(r_r) ^ subkey;
    wire [31:0] sbox_out = {des_s1(expanded[47:42]), des_s2(expanded[41:36]),
                            des_s3(expanded[35:30]), des_s4(expanded[29:24]),
                            des_s5(expanded[23:18]), des_s6(expanded[17:12]),
                            des_s7(expanded[11:6]),  des_s8(expanded[5:0])};
    wire [31:0] f_out = l_r ^ des_p(sbox_out);

    // part-select on a function call is not legal Verilog-2001; use wires
    wire [63:0] ip_w  = des_ip(plaintext);
    wire [55:0] pc1_w = des_pc1(key);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state      <= S_IDLE;
            round_no   <= 5'd0;
            done       <= 1'b0;
            ciphertext <= 64'd0;
            l_r        <= 32'd0;
            r_r        <= 32'd0;
            c_r        <= 28'd0;
            d_r        <= 28'd0;
        end else begin
            done <= 1'b0;
            case (state)
                S_IDLE: if (start) begin
                    l_r      <= ip_w[63:32];
                    r_r      <= ip_w[31:0];
                    c_r      <= pc1_w[55:28];
                    d_r      <= pc1_w[27:0];
                    round_no <= 5'd1;
                    state    <= S_ROUND;
                end

                S_ROUND: begin
                    // one DES round per cycle: L,R register update
                    l_r      <= r_r;
                    r_r      <= f_out;
                    c_r      <= c_n;
                    d_r      <= d_n;
                    if (round_no == 5'd16) begin
                        round_no <= 5'd0;
                        state    <= S_FINAL;
                    end else begin
                        round_no <= round_no + 5'd1;
                    end
                end

                S_FINAL: begin
                    // no swap after round 16: FP sees {R16, L16} = {r_r, l_r}
                    ciphertext <= des_fp({r_r, l_r});
                    done       <= 1'b1;
                    state      <= S_IDLE;
                end

                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
