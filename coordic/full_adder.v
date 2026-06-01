`timescale 1ns / 1ps

module full_adder(
    input  ai,
    input  bi,
    input  cini,
    output si,
    output couti
);

assign si    = ai ^ bi ^ cini;
assign couti = (ai & bi) | (ai & cini) | (bi & cini);

endmodule