`timescale 1ns / 1ps

module n_adder_subtractor #(
    parameter N = 5
)(
    input  [N-1:0] a,
    input  [N-1:0] b,
    input  sel,
    output [N-1:0] y,
    output cout
);

wire [N-1:0] b_xor;
wire [N:0] c;

assign b_xor = b ^ {N{sel}};
assign c[0]  = sel;

genvar i;
generate
    for (i = 0; i < N; i = i + 1) begin : FA_CHAIN
        full_adder FA (
            .si    (y[i]),
            .couti (c[i+1]),
            .ai    (a[i]),
            .bi    (b_xor[i]),
            .cini  (c[i])
        );
    end
endgenerate

assign cout = c[N];

endmodule
