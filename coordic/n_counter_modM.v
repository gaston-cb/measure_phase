`timescale 1ns / 1ps

module n_counter_modM #(
    parameter N = 5,
    parameter M = 10
)(
    input clk,
    input rst,
    input en,
    output reg [N-1:0] q
);

always @(posedge clk) begin
    if (rst)
        q <= {N{1'b0}};
    else if (en) begin
        if (q == M-1)
            q <= {N{1'b0}};
        else
            q <= q + 1'b1;
    end
end

endmodule