create_clock [get_ports wb_clk_i] -name wb_clk_i -period $::env(CLOCK_PERIOD)
set input_delay_val  [expr $::env(CLOCK_PERIOD) * 0.2]
set output_delay_val [expr $::env(CLOCK_PERIOD) * 0.2]
foreach port [all_inputs] {
    if {[get_name $port] != "wb_clk_i"} {
        set_input_delay $input_delay_val -clock [get_clocks wb_clk_i] $port
    }
}
set_output_delay $output_delay_val -clock [get_clocks wb_clk_i] [all_outputs]
set_load 0.0334 [all_outputs]
