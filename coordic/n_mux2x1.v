`timescale 1ns / 1ps
module n_mux2x1 #(
    parameter N = 5
    )
(
    input [N-1:0] a,
    input [N-1:0] b,
    input sel,
    output [N-1:0] y
);

assign y = (sel) ? b : a;

endmodule
