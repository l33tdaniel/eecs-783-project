`timescale 1ns/1ps
// HaHa MAX 10 pin map from CAD for Assurance; confirm board revision before use.
module haha_control_top #(
    parameter WITH_NOISE = 1,
    parameter NOISE_LOADS = 4,
    parameter FAST_NOISE = 1
) (
    input wire CLK_50,
    input wire [6:0] SW,
    input wire RESET_SW,
    output wire [7:0] LED
);
    // Divide the documented 50 MHz oscillator by 50. FPGA configuration
    // initializes the divider and power-on reset; SW[9] requests reset.
    reg [4:0] div_count = 0;
    reg des_clk = 0;
    always @(posedge CLK_50) begin
        if (div_count == 24) begin
            div_count <= 0;
            des_clk <= ~des_clk;
        end else div_count <= div_count + 1'b1;
    end
    reg [7:0] sw_meta = 0, sw_sync = 0;
    reg [3:0] reset_pipe = 0;
    always @(posedge des_clk) begin
        sw_meta <= {RESET_SW, SW};
        sw_sync <= sw_meta;
        if (sw_sync[7]) reset_pipe <= 0;
        else reset_pipe <= {reset_pipe[2:0], 1'b1};
    end
    // Sample the synchronized board controls in the noise clock domain.
    reg [1:0] fast_enable = 0;
    reg [1:0] fast_reset_n = 0;
    always @(posedge CLK_50) begin
        fast_enable <= {fast_enable[0], sw_sync[5]};
        fast_reset_n <= {fast_reset_n[0], reset_pipe[3]};
    end

    wire noise_clk = FAST_NOISE ? CLK_50 : des_clk;
    wire noise_rst_n = FAST_NOISE ? fast_reset_n[1] : reset_pipe[3];
    wire noise_enable = FAST_NOISE ? fast_enable[1] : sw_sync[5];
    wire [3:0] status;
    wire pass, fail, marker;
    wire [7:0] errors;
    (* keep = 1 *) wire [31:0] lfsr;
    (* keep = 1 *) wire [63:0] junk, accumulator;
    des_top_control #(
        .WITH_NOISE (WITH_NOISE),
        .NOISE_LOADS(NOISE_LOADS),
        .RANDOM_ENABLE(FAST_NOISE)
    ) u_design (
        .clk(des_clk), .rst_n(reset_pipe[3]),
        .sel_sw(sw_sync[3:0]), .sel_sw_en(sw_sync[4]),
        .halt_des(sw_sync[6]), .burst_marker(marker), .status_sel(status),
        .noise_clk(noise_clk), .noise_rst_n(noise_rst_n), .noise_en(noise_enable),
        .pass_led(pass), .fail_led(fail), .err_count(errors),
        .lfsr_dbg(lfsr), .noise_dbg_junk(junk), .noise_dbg_acc(accumulator)
    );
    // LED7 is a burst marker, asserted one cycle before DES accepts start.
    assign LED = {marker, sw_sync[5], fail, pass, status};
endmodule
