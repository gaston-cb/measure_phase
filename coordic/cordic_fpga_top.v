`timescale 1ns / 1ps

module cordic_fpga_top #(
    parameter N     = 18,
    parameter ITERW = 5,
    parameter M     = 16
)(
    input clk,
    input rst,
    input start,
    input mode,          // 0 = rotador, 1 = vectorial

    output done,
    output [15:0] led
);

    // ---------------------------------------------------------
    // Valores fijos de prueba en Q1.16
    // ---------------------------------------------------------

    // Rotador: 45° = pi/4 ≈ 0.785398 * 65536 ≈ 51472
    localparam [N-1:0] Z_ROT_45 = 18'd51472;

    // Vectorial: (cos 30°, sin 30°)
    // cos(30°) ≈ 0.8660 * 65536 ≈ 56756
    // sin(30°) = 0.5 * 65536 = 32768
    localparam [N-1:0] X_VEC_30 = 18'd56756;
    localparam [N-1:0] Y_VEC_30 = 18'd32768;

    // ---------------------------------------------------------
    // Señales internas hacia el CORDIC
    // ---------------------------------------------------------
    wire [N-1:0] x_in_int;
    wire [N-1:0] y_in_int;
    wire [N-1:0] z_in_int;

    wire [N-1:0] x_out_int;
    wire [N-1:0] y_out_int;
    wire [N-1:0] z_out_int;

    // ---------------------------------------------------------
    // Selección de entradas según modo
    // mode = 0 -> rotador
    // mode = 1 -> vectorial
    // ---------------------------------------------------------
    assign x_in_int = (mode == 1'b0) ? {N{1'b0}} : X_VEC_30;
    assign y_in_int = (mode == 1'b0) ? {N{1'b0}} : Y_VEC_30;
    assign z_in_int = (mode == 1'b0) ? Z_ROT_45  : {N{1'b0}};

    // ---------------------------------------------------------
    // Instancia del CORDIC principal
    // ---------------------------------------------------------
    cordic_top #(
        .N(N),
        .ITERW(ITERW),
        .M(M)
    ) uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .mode(mode),
        .x_in(x_in_int),
        .y_in(y_in_int),
        .z_in(z_in_int),
        .x_out(x_out_int),
        .y_out(y_out_int),
        .z_out(z_out_int),
        .done(done)
    );

    // ---------------------------------------------------------
    // Visualización simple en LEDs
    // mode = 0 -> mostrar x_out[15:0]
    // mode = 1 -> mostrar z_out[15:0]
    // ---------------------------------------------------------
    assign led = (mode == 1'b0) ? x_out_int[15:0] : z_out_int[15:0];

endmodule