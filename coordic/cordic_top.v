`timescale 1ns / 1ps

module cordic_top #(
    parameter N     = 18,   // ancho de datos
    parameter ITERW = 5,    // ancho del contador
    parameter M     = 16    // numero de iteraciones
)(
    input clk,
    input rst,
    input start,
    input mode,                  // 0 = rotador, 1 = vectorial

    input  [N-1:0] x_in,
    input  [N-1:0] y_in,
    input  [N-1:0] z_in,

    output [N-1:0] x_out,
    output [N-1:0] y_out,
    output [N-1:0] z_out,
    output done
);

    // ---------------------------------------------------------
    // Constantes
    // K = 0.6072529 * 2^16 ≈ 39797 en Q1.16
    // ---------------------------------------------------------
    localparam [N-1:0] K_VALUE  = 18'd39797;
    localparam [N-1:0] ZERO_VAL = {N{1'b0}};

    // ---------------------------------------------------------
    // Señales de control
    // ---------------------------------------------------------
    wire mux_sel;
    wire reg_en;
    wire counter_en;
    wire counter_rst;
    wire op_x;
    wire op_y;
    wire op_z;

    // ---------------------------------------------------------
    // Señales internas
    // ---------------------------------------------------------
    wire [N-1:0] x0_sel;
    wire [N-1:0] y0_sel;
    wire [N-1:0] z0_sel;

    wire [N-1:0] x_mux_out;
    wire [N-1:0] y_mux_out;
    wire [N-1:0] z_mux_out;

    wire [N-1:0] x_reg;
    wire [N-1:0] y_reg;
    wire [N-1:0] z_reg;

    wire [N-1:0] x_shift;
    wire [N-1:0] y_shift;
    wire [N-1:0] atan_val;

    wire [N-1:0] x_next;
    wire [N-1:0] y_next;
    wire [N-1:0] z_next;

    wire cout_x;
    wire cout_y;
    wire cout_z;

    wire [ITERW-1:0] iter_count;
    wire iter_last;
    wire sign_y;
    wire sign_z;

    // ---------------------------------------------------------
    // Seleccion de condiciones iniciales segun el modo
    // mode = 0 -> rotador
    //   x0 = K
    //   y0 = 0
    //   z0 = z_in
    //
    // mode = 1 -> vectorial
    //   x0 = x_in
    //   y0 = y_in
    //   z0 = 0
    // ---------------------------------------------------------
    assign x0_sel = (mode == 1'b0) ? K_VALUE  : x_in;
    assign y0_sel = (mode == 1'b0) ? ZERO_VAL : y_in;
    assign z0_sel = (mode == 1'b0) ? z_in     : ZERO_VAL;

    // ---------------------------------------------------------
    // Señales auxiliares para control
    // ---------------------------------------------------------
    assign sign_y    = y_reg[N-1];
    assign sign_z    = z_reg[N-1];
    assign iter_last = (iter_count == (M-1));

    // ---------------------------------------------------------
    // Unidad de control
    // ---------------------------------------------------------
    cordic_control CONTROL (
        .clk(clk),
        .rst(rst),
        .start(start),
        .mode(mode),
        .iter_last(iter_last),
        .sign_y(sign_y),
        .sign_z(sign_z),

        .mux_sel(mux_sel),
        .reg_en(reg_en),
        .counter_en(counter_en),
        .counter_rst(counter_rst),
        .done(done),

        .op_x(op_x),
        .op_y(op_y),
        .op_z(op_z)
    );

    // ---------------------------------------------------------
    // Contador de iteraciones
    // ---------------------------------------------------------
    n_counter_modM #(
        .N(ITERW),
        .M(M)
    ) ITER_COUNTER (
        .clk(clk),
        .rst(counter_rst),
        .en(counter_en),
        .q(iter_count)
    );

    // ---------------------------------------------------------
    // LUT de arctangentes
    // ---------------------------------------------------------
    n_cordic_lut #(
        .N(N),
        .A(ITERW)
    ) LUT (
        .addr(iter_count),
        .data(atan_val)
    );

    // ---------------------------------------------------------
    // Shifters aritmeticos
    // ---------------------------------------------------------
    n_barrel_shifter_arith #(
        .N(N),
        .SHW(ITERW)
    ) SHIFT_X (
        .a(x_reg),
        .sh(iter_count),
        .y(x_shift)
    );

    n_barrel_shifter_arith #(
        .N(N),
        .SHW(ITERW)
    ) SHIFT_Y (
        .a(y_reg),
        .sh(iter_count),
        .y(y_shift)
    );

    // ---------------------------------------------------------
    // Sumadores / restadores
    // ---------------------------------------------------------
    n_adder_subtractor #(
        .N(N)
    ) ADD_SUB_X (
        .a(x_reg),
        .b(y_shift),
        .sel(op_x),
        .y(x_next),
        .cout(cout_x)
    );

    n_adder_subtractor #(
        .N(N)
    ) ADD_SUB_Y (
        .a(y_reg),
        .b(x_shift),
        .sel(op_y),
        .y(y_next),
        .cout(cout_y)
    );

    n_adder_subtractor #(
        .N(N)
    ) ADD_SUB_Z (
        .a(z_reg),
        .b(atan_val),
        .sel(op_z),
        .y(z_next),
        .cout(cout_z)
    );

    // ---------------------------------------------------------
    // MUX de entrada principal
    // mux_sel = 0 -> condiciones iniciales
    // mux_sel = 1 -> resultados de la iteracion
    // ---------------------------------------------------------
    n_mux2x1 #(
        .N(N)
    ) MUXX (
        .a(x0_sel),
        .b(x_next),
        .sel(mux_sel),
        .y(x_mux_out)
    );

    n_mux2x1 #(
        .N(N)
    ) MUXY (
        .a(y0_sel),
        .b(y_next),
        .sel(mux_sel),
        .y(y_mux_out)
    );

    n_mux2x1 #(
        .N(N)
    ) MUXZ (
        .a(z0_sel),
        .b(z_next),
        .sel(mux_sel),
        .y(z_mux_out)
    );

    // ---------------------------------------------------------
    // Registros de estado
    // ---------------------------------------------------------
    n_register #(
        .N(N)
    ) REGX (
        .clk(clk),
        .rst(rst),
        .en(reg_en),
        .d(x_mux_out),
        .q(x_reg)
    );

    n_register #(
        .N(N)
    ) REGY (
        .clk(clk),
        .rst(rst),
        .en(reg_en),
        .d(y_mux_out),
        .q(y_reg)
    );

    n_register #(
        .N(N)
    ) REGZ (
        .clk(clk),
        .rst(rst),
        .en(reg_en),
        .d(z_mux_out),
        .q(z_reg)
    );

    // ---------------------------------------------------------
    // Salidas
    // ---------------------------------------------------------
    assign x_out = x_reg;
    assign y_out = y_reg;
    assign z_out = z_reg;

endmodule