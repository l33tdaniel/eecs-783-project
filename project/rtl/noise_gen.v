// ---------------------------------------------------------------------------
// noise_gen.v -- random-switching (noise injection) module.
//
// EECS 683/783 Project 3, Step 2.
//
// A parallel switching load performs pseudorandom bit flips on every clock
// while noise_en is high.
// Its switching current adds data-independent variation to the DES signal;
// its effect on side-channel measurements requires hardware testing.
//
// Modules:
//   * 32-bit maximal-length Galois LFSR as the pseudorandom source.
//   * A 64-bit "junk" register loaded every cycle with the LFSR plus its
//     byte permutation, and a 64-bit junk accumulator that adds that
//     value -- producing a dense toggle stream through ~128 flops and a
//     carry chain every clock.
//   * noise_en switch: when 0 the junk registers are frozen
//     (no register-state changes), providing the noise-OFF comparison.
//     The noise generator does not write any DES signal --
//     integration is parallel only, ciphertext is bit-identical either way.
//
// Actual generic-cell overhead: see sim/synth_report.txt.
// ---------------------------------------------------------------------------
`timescale 1ns / 1ps

module noise_gen (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       noise_en,     // slide switch: 1 = inject, 0 = quiet
    output wire [31:0] lfsr_q,      // debug/monitor output
    (* preserve, noprune *) output reg  [63:0] junk_q,
    (* preserve, noprune *) output reg  [63:0] acc_q
);
    // Synthesis can remove registers without observable fan-out. Preserve the
    // switching load in the board implementation and verify its retention.

    (* preserve, noprune *) reg [31:0] lfsr;
    localparam [31:0] TAPS = 32'h8020_0003;
    localparam [31:0] SEED = 32'hA57F_13DB;  // any nonzero seed

    wire bit_out = lfsr[0];
    wire [31:0] lfsr_next = bit_out ? ({1'b0, lfsr[31:1]} ^ TAPS)
                                     :         {1'b0, lfsr[31:1]} ;

    wire [63:0] junk_next = {lfsr_next, ~lfsr_next} ^ {lfsr_next[7:0], lfsr_next[15:8],
                                                       lfsr_next[23:16], lfsr_next[31:24]};
    assign lfsr_q = lfsr;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            lfsr   <= SEED;
            junk_q <= 64'd0;
            acc_q  <= 64'd0;
        end else if (noise_en) begin
            lfsr   <= lfsr_next;
            junk_q <= junk_next;
            acc_q  <= acc_q + junk_next;   // toggling carry chain
        end
    end

endmodule
