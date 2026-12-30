OPTIMIZATION BENCHMARKS FOR THE RTL OPTIMIZER AI AGENT
=======================================================

Three small, purely combinational designs. Each one is written in a correct but
deliberately sub-optimal way that synthesis does NOT fix on its own, so a better
RTL architecture gives a real, measurable gain. Combinational designs get the
complete SAT equivalence proof (no induction, no reset/X problems), so they run
through the flow without issues.

Copy the three design folders (rca32, max8, addsub16) into your project folder,
next to everything.py and invoke_ai.py.

  Design     What is sub-optimal                          Goal    What an expert would do
  --------   ------------------------------------------   -----   ---------------------------------
  max8       max of 8 values as a 7-stage linear chain     delay   compare in a 3-level tree
  addsub16   separate adder AND subtractor + a mux         area    one adder: a + (b ^ {16{sub}}) + sub
  rca32      32-bit ripple-carry adder (carry ripples      delay   parallel-prefix adder
             through 32 full adders)                               (Kogge-Stone / Brent-Kung)


COMMANDS (PowerShell, in the project folder)
--------------------------------------------
  py invoke_ai.py -d max8/max8.v -t max8/max8_tb_selfcheck.v --top max8 --goal delay

  py invoke_ai.py -d addsub16/addsub16.v -t addsub16/addsub16_tb_selfcheck.v --top addsub16 --goal area

  py invoke_ai.py -d rca32/rca32.v -t rca32/rca32_tb_selfcheck.v --top rca32 --goal delay --tolerance 40

  IMPORTANT for rca32: a faster adder is 15-30 % BIGGER. With the default
  --tolerance 5 the agent rejects every faster adder ("the other metric got
  worse"). --tolerance 40 allows the area trade-off.


MEASURED RESULTS (your everything.py flow, Yosys 0.71, SKY130 hd tt_025C_1v80,
OpenSTA, default 10 ns virtual clock; every optimized version formally proven
equivalent and passing gate-level simulation)
-----------------------------------------------------------------------------------
  Design     Version                    Cells   Area (um2)   Delay (ns)   Change
  --------   ------------------------   -----   ----------   ----------   -------------------------
  max8       original (linear chain)      219      1355.05         9.74
             tree                         213      1301.25         4.67   delay -52 %, area -4 %
  addsub16   original (add + sub + mux)    82       668.14        6.046
             shared adder                  61       554.28        6.053   area -17 %, delay +0.1 %
  rca32      original (ripple carry)       96       880.84        12.54
             a + b + cin (Yosys adder)    158      1014.72         5.64   delay -55 %, area +15 %
             Kogge-Stone                  179      1139.84         4.71   delay -62 %, area +29 %

  Your Windows numbers should be the same or very close (same Yosys version;
  small differences can come from the OpenSTA version).


REFERENCE SOLUTIONS
-------------------
reference_solutions/ holds a hand-written optimized version of each design. Do not
give them to Gemini; they show what is achievable, so you can judge how close the
agent gets. To check one yourself:

  py everything.py -d reference_solutions/max8_tree/max8.v --gold max8/max8.v -t max8/max8_tb_selfcheck.v --top max8


TESTBENCH NOTES
---------------
- Each testbench checks corner cases plus 20,000 random vectors and prints
  TEST PASSED / TEST FAILED, as the flow requires.
- Vectors are 100 ns apart. Gate-level simulation gives every SKY130 cell a 1 ns
  unit delay, and the 32-bit ripple carry needs about 33 ns to settle; a shorter
  wait would make a correct netlist fail.
- A full flow run takes a few seconds per design.
