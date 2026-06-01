iverilog -g2012 -o top_module_tb \
    top_module.v \
    mac/register.v \
    mac/mac.v \
    counterN/counter.v \
    FSM/FSM_pipeline_control.v \
    operation_state/operation_state.v \
    sqrt/sqrt.v \
    coordic/full_adder.v \
    coordic/n_adder_subtractor.v \
    coordic/n_barrel_shifter_arith.v \
    coordic/cordic_control.v \
    coordic/n_counter_modM.v \
    coordic/n_mux2x1.v \
    coordic/n_register.v \
    coordic/cordic_top.v \
    coordic/n_cordic_lut.v \
    top_module_tb.v




vvp top_module_tb


gtkwave top_module_tb.vcd --rcvar 'fontname_signals Monospace 15' --rcvar 'fontname_waves Monospace 15'