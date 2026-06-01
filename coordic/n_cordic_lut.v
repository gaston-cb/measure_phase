`timescale 1ns / 1ps

module n_cordic_lut #(
    parameter N = 18,
    parameter A = 5
)(
    input  [A-1:0] addr,
    output reg [N-1:0] data
);

always @(*) begin
    case (addr)
        5'd0  : data = 18'd51472;
        5'd1  : data = 18'd30386;
        5'd2  : data = 18'd16055;
        5'd3  : data = 18'd8151;
        5'd4  : data = 18'd4090;
        5'd5  : data = 18'd2047;
        5'd6  : data = 18'd1024;
        5'd7  : data = 18'd512;
        5'd8  : data = 18'd256;
        5'd9  : data = 18'd128;
        5'd10 : data = 18'd64;
        5'd11 : data = 18'd32;
        5'd12 : data = 18'd16;
        5'd13 : data = 18'd8;
        5'd14 : data = 18'd4;
        5'd15 : data = 18'd2;
        default: data = {N{1'b0}};
    endcase
end

endmodule
