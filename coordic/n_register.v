`timescale 1ns / 1ps

module n_register #
(
    parameter N=5
)
(
    input clk,
    input rst,
    input en,
    input [N-1:0] d,
    output reg [N-1:0]q
);

always @(posedge clk or  posedge rst) begin
    if (rst)
        q <= {N{1'b0}};
    else if (en)
        q <= d;
end
endmodule    
     
    
