create_clock -name clk50 -period 20.000 [get_ports {CLK_50}]
create_generated_clock -name des_clk -source [get_ports {CLK_50}] -divide_by 50 [get_registers {des_clk}]
set_false_path -from [get_ports {SW[*] RESET_SW}] -to [get_registers {sw_meta[*]}]
derive_clock_uncertainty
