read_liberty cells.lib
read_verilog netlist.v
link_design rv32i_single_cycle_top
create_clock -name c0 -period 10.0 [get_ports {clk}]
set_input_delay 0 -clock c0 [get_ports {rst_n imem_rdata dmem_rdata}]
set_output_delay 0 -clock c0 [all_outputs]
set_load 0.01 [all_outputs]
report_checks -path_delay max -digits 4
report_worst_slack -max -digits 4
