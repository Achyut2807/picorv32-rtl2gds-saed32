##################################################
# Clock Definitions
##################################################

create_clock -name CLK -period 3 [get_ports clk]

set_clock_uncertainty 0.1 [get_clocks CLK]
set_clock_transition 0.1 [get_clocks CLK]


set_input_delay 1.0 -clock CLK \
    [get_ports resetn]
set_input_delay 1.0 -clock CLK \
    [get_ports mem_ready]

set_input_delay 1.0 -clock CLK \
    [get_ports {mem_rdata[*]}]

set_input_delay 1.0 -clock CLK \
    [get_ports {pcpi_wr pcpi_rd[*] pcpi_wait pcpi_ready}]

set_input_delay 1.0 -clock CLK \
    [get_ports {irq[*]}]




set_output_delay 1.0 -clock CLK \
    [get_ports trap]

set_output_delay 1.0 -clock CLK \
    [get_ports {mem_valid mem_instr}]

set_output_delay 1.0 -clock CLK \
    [get_ports {mem_addr[*] mem_wdata[*] mem_wstrb[*]}]

# Look-Ahead interface outputs
set_output_delay 1.0 -clock CLK \
    [get_ports {mem_la_read mem_la_write}]

set_output_delay 1.0 -clock CLK \
    [get_ports {mem_la_addr[*] mem_la_wdata[*] mem_la_wstrb[*]}]

set_output_delay 1.0 -clock CLK \
    [get_ports {pcpi_valid pcpi_insn[*] pcpi_rs1[*] pcpi_rs2[*]}]

set_output_delay 1.0 -clock CLK \
    [get_ports {eoi[*]}]

set_output_delay 1.0 -clock CLK \
    [get_ports {trace_valid trace_data[*]}]

set_driving_cell -lib_cell $::env(ASIC_DRIVER_CELL) \
    [all_inputs]

set_load 0.05 [all_outputs]
