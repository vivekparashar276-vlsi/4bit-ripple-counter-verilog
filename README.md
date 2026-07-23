# 4-bit Ripple Counter (Verilog)

4-bit asynchronous (ripple) up counter in Verilog, built from four toggle flip flops.
Made this for my digital design practice.

Only the first flip flop gets the real clock. Every next flip flop takes its clock
from the previous flip flop's q output, so one clock edge travels through the chain
one flip flop at a time. That is why it is called a ripple counter.

Each stage divides the frequency by 2:

- q[0] = clk/2
- q[1] = clk/4
- q[2] = clk/8
- q[3] = clk/16

Read together, the four outputs count 0 to 15 and then wrap back to 0.

The flip flops are negative edge triggered. In binary up counting a bit flips when
the bit below it goes from 1 to 0, and that is a falling edge, so taking the clock
from the previous q gives an up counter without any extra gates. Using a positive
edge instead (or taking the clock from q_bar) gives a down counter.

Reset is asynchronous and active low.

## Files

- `ripple_counter4.v` - toggle flip flop + 4 bit counter
- `ripple_counter4_tb.v` - testbench

## Run (Icarus Verilog)

```
iverilog -g2012 -o ripple ripple_counter4.v ripple_counter4_tb.v
vvp ripple
gtkwave ripple_counter4.vcd
```

## Output

The testbench prints on the rising edge, because the counter changes on the falling
edge and by the rising edge the value has settled.

```
  time(ns)  rstn   q3q2q1q0   count
       5      0     0000         0
      15      1     0001         1
      25      1     0010         2
      ...
     145      1     1110        14
     155      1     1111        15
     165      1     0000         0     <- wrap around after 15
     175      1     0001         1
     185      1     0010         2
     195      1     0000         0     <- async reset
     205      1     0001         1
```

The second reset is applied at 186 ns. The clock edges are at 180 and 190 ns, so the
reset comes in between them and the output still goes to 0 immediately. If the reset
was synchronous the counter would have stayed at 2 until the next clock edge, so this
line is the proof that the reset is really asynchronous.

In GTKWave the four outputs give the usual staircase pattern, each one half the
frequency of the one above it.

## Note

At first I wrote `reg rstn = 1'b0;` in the testbench and made it 1 later. The whole
simulation printed xxxx. The reason is that the flip flop triggers on `negedge rstn`,
and a signal that starts at 0 never has a falling edge, so the reset never actually
happened. Giving the reset as a pulse (1 -> 0 -> 1) fixed it.

## Limitation

The bits do not change at the same time, they change one after another along the
chain, so the output is only reliable once the whole chain is done. Adding more bits
makes the chain longer. This is why real designs use a synchronous counter, where
every flip flop gets the same clock. A ripple counter is still used for clock
dividers and low power timers, where this does not matter.
