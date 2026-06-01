`timescale 1ns / 1ps

module n_barrel_shifter_arith #(
    parameter N   = 8,
    parameter SHW = 3
)(
    input  [N-1:0] a,
    input  [SHW-1:0] sh,
    output [N-1:0] y
);

assign y = $signed(a) >>> sh;

endmodule