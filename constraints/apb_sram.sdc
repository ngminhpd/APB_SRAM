create_clock -name PCLK -period 20.000 [get_ports PCLK]

set_clock_uncertainty 0.200 [get_clocks PCLK]

set_input_delay 2.000 -clock PCLK [get_ports {
    PRESETn
    PADDR*
    PSEL
    PENABLE
    PWRITE
    PWDATA*
}]

set_output_delay 2.000 -clock PCLK [get_ports {
    PRDATA*
    PREADY
    PSLVERR
}]

set_false_path -from [get_ports PRESETn]
