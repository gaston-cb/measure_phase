module register#(
    parameter WIDTH = 15 
)(
    input wire clk, 
    input wire rst, 
    input wire [WIDTH-1:0] D, 
    output reg [WIDTH-1:0] Q
);


always @(posedge clk) begin
    if (rst ==1'b1) begin
      Q<=0 ;
    end else begin
      Q<=D ; 
    end 
end 

endmodule 