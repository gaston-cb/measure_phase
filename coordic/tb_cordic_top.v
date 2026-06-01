`timescale 1ns / 1ps

module tb_cordic_top;

parameter N     = 18;
parameter ITERW = 5;
parameter M     = 16;

reg clk;
reg rst;
reg start;
reg mode;

reg  [N-1:0] x_in;
reg  [N-1:0] y_in;
reg  [N-1:0] z_in;

wire [N-1:0] x_out;
wire [N-1:0] y_out;
wire [N-1:0] z_out;
wire done;

cordic_top #(
    .N(N),
    .ITERW(ITERW),
    .M(M)
) uut (
    .clk(clk),
    .rst(rst),
    .start(start),
    .mode(mode),
    .x_in(x_in),
    .y_in(y_in),
    .z_in(z_in),
    .x_out(x_out),
    .y_out(y_out),
    .z_out(z_out),
    .done(done)
);

always #5 clk = ~clk;

initial begin
    $dumpfile("tb_cordic_top.vcd");
    $dumpvars(0, tb_cordic_top);
    clk   = 0;
    rst   = 1;
    start = 0;
    mode  = 0;
    x_in  = 0;
    y_in  = 0;
    z_in  = 0;

    // -------------------------------------------------
    // RESET
    // -------------------------------------------------
    #20;
    rst = 0;

    // -------------------------------------------------
    // CASO 1: MODO ROTADOR
    // z_in = 45° = pi/4 ≈ 0.785398 * 65536 ≈ 51472
    // Esperado:
    // x_out ≈ 46341
    // y_out ≈ 46341
    // -------------------------------------------------
    #10;
    mode  = 0;
    x_in  = 0;
    y_in  = 0;
    z_in  = 18'd51472;

    start = 1;
    #10;
    //start = 0;

    wait(done == 1);
    #20;

    // -------------------------------------------------
    // CASO 2: MODO VECTORIAL
    // x_in = cos(30°) ≈ 0.8660 * 65536 ≈ 56756
    // y_in = sin(30°) = 0.5 * 65536 = 32768
    // Esperado:
    // z_out ≈ 34315  (30° = pi/6)
    // y_out ≈ 0
    // -------------------------------------------------
    mode  = 1;
    x_in  = 18'd56756;
    y_in  = 18'd32768;
    z_in  = 18'd0;

    start = 1;
    #10;
    //start = 0;

    wait(done == 1);
    #50;

    $finish;
end

endmodule