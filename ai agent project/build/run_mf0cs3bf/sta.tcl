read_liberty cells.lib
read_verilog netlist.v
link_design full_adder
create_clock -name c0 -period 10.0
set_input_delay 0 -clock c0 [all_inputs]
set_output_delay 0 -clock c0 [all_outputs]
set_load 0.01 [all_outputs]
report_checks -path_delay max -digits 4
report_worst_slack -max -digits 4
