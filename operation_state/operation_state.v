module operation#(
    parameter WIDTH = 16,  
    parameter ACC_WIDTH = 48,
    parameter OUT_WIDTH = 96
    
)(
    input wire clk,
    input wire en,
    input wire rst, 
    input wire signed[ACC_WIDTH-1:0] Sxx,  
    input wire signed[ACC_WIDTH-1:0] Sxy,  
    input wire signed[ACC_WIDTH-1:0] Syy,  
    output reg [OUT_WIDTH-1:0] input_sqrt,
    output reg end_op ///callback and definition of complete operation for started the sqrt module 
);


wire signed [OUT_WIDTH-1:0] mult_xx_yy;
wire signed [OUT_WIDTH-1:0] mult_xy_xy;

assign mult_xx_yy = Sxx * Syy;
assign mult_xy_xy = Sxy * Sxy;

//////////////////////////////////////////////////////
// registro (pipeline stage)
//////////////////////////////////////////////////////

always @(posedge clk) begin
    if (rst) begin
        input_sqrt <= 0;
        end_op <= 0;
    end else begin
        if (en) begin
            input_sqrt <= mult_xx_yy - mult_xy_xy;
            end_op <= 1'b1;  // señal de operación terminada
        end else begin
            end_op <= 1'b0;
        end
    end
end



endmodule