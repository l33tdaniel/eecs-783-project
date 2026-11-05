`timescale 1ns/1ps
module haha_control_tb;
    reg clk = 0;
    reg [6:0] sw = 0;
    reg reset_sw = 0;
    wire [7:0] led;
    reg [31:0] saved_noise;
    haha_control_top dut(.CLK_50(clk), .SW(sw), .RESET_SW(reset_sw), .LED(led));
    always #10 clk = ~clk;
    initial begin
        #500000;
        $fatal(1, "control test timeout");
    end
    initial begin
        wait(dut.reset_pipe[3]);
        wait(dut.pass);
        @(negedge dut.des_clk); sw[5] = 1;
        wait(dut.sw_sync[5]);
        @(negedge dut.des_clk); sw[6] = 1;
        wait(dut.sw_sync[6]);
        @(posedge dut.des_clk); #1;
        if (dut.u_design.des_rst_n !== 0 || dut.u_design.busy !== 0 || dut.marker !== 0)
            $fatal(1, "DES did not halt in reset");
        saved_noise = dut.lfsr;
        repeat (5) @(posedge dut.des_clk);
        #1;
        if (dut.lfsr === saved_noise || dut.u_design.busy !== 0)
            $fatal(1, "noise-only state did not continue");
        @(negedge dut.des_clk); sw[5] = 0;
        wait(!dut.sw_sync[5]);
        @(posedge dut.des_clk); #1; saved_noise = dut.lfsr;
        repeat (5) @(posedge dut.des_clk);
        #1;
        if (dut.lfsr !== saved_noise || dut.u_design.busy !== 0)
            $fatal(1, "fully halted control failed");
        @(negedge dut.des_clk); sw[6] = 0;
        wait(!dut.sw_sync[6]);
        wait(dut.pass);
        if (dut.fail || dut.errors != 0) $fatal(1, "DES did not recover");
        $display("CONTROL PASS: halt DES independently, run/freeze noise, resume DES");
        $finish;
    end
endmodule
