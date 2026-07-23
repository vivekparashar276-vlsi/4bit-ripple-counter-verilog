// 4 bit asynchronous (ripple) up counter
// only the first flip flop gets the real clock, every next flip flop
// takes its clock from the previous flip flop's q output.

// toggle flip flop, negative edge triggered, active low async reset
module tff (
    input  wire clk,      // this flip flop's own clock (previous q)
    input  wire rstn,     // async reset, active low
    output reg  q
);
    always @(negedge clk or negedge rstn) begin
        if (!rstn) q <= 1'b0;   // reset does not wait for the clock
        else       q <= ~q;     // toggle on every falling edge
    end
endmodule


// 4 bit counter, ff0 gets the real clock, the rest get the previous q
module ripple_counter4 (
    input  wire       clk,
    input  wire       rstn,
    output wire [3:0] q       // q[0] = LSB, q[3] = MSB
);
    tff ff0 (.clk(clk),  .rstn(rstn), .q(q[0]));  // clk/2
    tff ff1 (.clk(q[0]), .rstn(rstn), .q(q[1]));  // clk/4
    tff ff2 (.clk(q[1]), .rstn(rstn), .q(q[2]));  // clk/8
    tff ff3 (.clk(q[2]), .rstn(rstn), .q(q[3]));  // clk/16
endmodule
