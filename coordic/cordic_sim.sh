iverilog -g2012 -o tb_cordic_top \
    full_adder.v \
    n_adder_subtractor.v \
    n_barrel_shifter_arith.v \
    cordic_control.v \
    n_counter_modM.v \
    n_mux2x1.v \
    n_register.v \
    cordic_top.v \
    n_cordic_lut.v \
    tb_cordic_top.v




vvp tb_cordic_top


gtkwave tb_cordic_top.vcd --rcvar 'fontname_signals Monospace 15' --rcvar 'fontname_waves Monospace 15'