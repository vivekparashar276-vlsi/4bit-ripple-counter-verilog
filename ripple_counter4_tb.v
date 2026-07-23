`timescale 1ns/1ps

// testbench for the 4 bit ripple counter
// clock period is 10 ns. counter runs 0 -> 15 -> 0, and in between
// an async reset is applied to check that it works without a clock edge.

module ripple_counter4_tb;

    reg        clk  = 1'b0;
    reg        rstn = 1'b1;
    wire [3:0] q;

    ripple_counter4 dut (.clk(clk), .rstn(rstn), .q(q));

    always #5 clk = ~clk;               // 10 ns period, 100 MHz

    initial begin
        $dumpfile("ripple_counter4.vcd");
        $dumpvars(0, ripple_counter4_tb);
        $display("  time(ns)  rstn   q3q2q1q0   count");

        #2  rstn = 1'b0;                // reset pulse at the start
        #4  rstn = 1'b1;                // release, counting starts

        #180 rstn = 1'b0;               // reset in between two clock edges
        #7   rstn = 1'b1;               // output goes to 0 right away
        #100 $finish;
    end

    // print on the rising edge, by then the ripple has settled
    always @(posedge clk) $display("  %6d      %b     %b        %2d", $time, rstn, q, q);

endmodule
