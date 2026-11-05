`timescale 1ns/1ps
module haha_top_tb;
    reg clk = 0;
    reg [5:0] sw = 0;
    reg reset_sw = 0;
    wire [7:0] led;
    haha_top dut(.CLK_50(clk), .SW(sw), .RESET_SW(reset_sw), .LED(led));
    always #10 clk = ~clk;

    initial begin
        #500000;
        $fatal(1, "board wrapper timeout");
    end

    integer checks = 0;
    reg [31:0] saved_lfsr;
    initial begin
        wait(dut.reset_pipe[3]);
        // Marker rises on one edge; the following edge accepts the block.
        @(posedge dut.marker);
        @(posedge dut.des_clk); #1;
        if (!dut.u_design.busy || dut.u_design.u_des.round_no !== 1)
            $fatal(1, "marker does not precede the load edge by one period");
        @(posedge dut.des_clk); #1;
        if (dut.u_design.u_des.round_no !== 2)
            $fatal(1, "round 1 does not follow load");
        wait(led[4] === 1'b1);
        if (led[5] !== 0) $fatal(1, "initial ciphertext failed");
        // Fixed vector 7, and enable noise while the controller keeps running.
        @(negedge dut.des_clk); sw = 6'b110111;
        wait(dut.sw_sync[5] && dut.sw_sync[4]);
        saved_lfsr = dut.lfsr;
        repeat (3) @(posedge dut.des_clk);
        #1;
        if (dut.lfsr === saved_lfsr) $fatal(1, "noise did not run");
        wait(dut.u_design.u_fsm.state == 2 && dut.status == 7);
        @(posedge dut.des_clk); #1;
        if (!dut.pass || dut.fail || dut.errors != 0)
            $fatal(1, "fixed vector failed with noise enabled");
        checks = checks + 1;
        // Switch noise off and check its state freezes after synchronization.
        @(negedge dut.des_clk); sw[5] = 0;
        wait(!dut.sw_sync[5]);
        @(posedge dut.des_clk); #1; saved_lfsr = dut.lfsr;
        repeat (4) @(posedge dut.des_clk);
        #1;
        if (dut.lfsr !== saved_lfsr) $fatal(1, "noise did not freeze");
        wait(dut.u_design.u_fsm.state == 2 && dut.status == 7);
        @(posedge dut.des_clk); #1;
        if (!dut.pass || dut.fail || dut.errors != 0)
            $fatal(1, "fixed vector failed with noise disabled");
        // Verify physical reset propagates through synchronization and reset pipe.
        @(negedge dut.des_clk); reset_sw = 1;
        wait(!dut.reset_pipe[3]);
        @(negedge dut.des_clk); reset_sw = 0;
        wait(dut.reset_pipe[3]);
        wait(dut.u_design.u_fsm.state == 2);
        @(posedge dut.des_clk); #1;
        if (!dut.pass || dut.fail || dut.errors != 0)
            $fatal(1, "reset recovery failed");
        $display("BOARD WRAPPER PASS: marker timing, fixed vector, noise enable/freeze, reset");
        $finish;
    end
endmodule
