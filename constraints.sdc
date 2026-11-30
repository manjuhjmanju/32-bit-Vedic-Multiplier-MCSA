#=====================================================
# constraints.sdc  -  vedic_32x32_mcsa (GPDK045, 45 nm)
#=====================================================

# 10 ns clock on the clk port (100 MHz)
create_clock -name clk -period 10 [get_ports clk]

# data arrives 1 ns after the clock edge
set_input_delay 1 -clock clk [get_ports {a[*]}]
set_input_delay 1 -clock clk [get_ports {b[*]}]
set_input_delay 1 -clock clk [get_ports {rst_n}]

# outputs must be ready 1 ns before the next clock edge
set_output_delay 1 -clock clk [get_ports {product[*]}]
