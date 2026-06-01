module mac#(
    parameter WIDTH = 16,  
    parameter ACC_WIDTH = 48
)(
    input wire clk,
    input wire en, 
    input wire rst ,
    input wire data_valid, /// assume this signal exist in XADC module, i don't know 
    input wire signed[WIDTH-1:0] x,
    input wire signed[WIDTH-1:0] y,
    ///  outputs 
    output wire signed[ACC_WIDTH-1:0] acc //check 
//    output reg signed[ACC_WIDTH-1:0] acc //check 

);


    ///// esto funciona --- multiplicador anda oka ---- separacion de codigo 
    ///// para poder probar el acumulador sin tocar lo que ya se que anda ! 
    wire signed [2*WIDTH-1:0] mult;
    wire signed [WIDTH-1:0] x_o; 
    wire signed [WIDTH-1:0] y_o; 
    reg  signed [WIDTH-1:0] x_input_reg ;    
    reg  signed [WIDTH-1:0] y_input_reg ;  
    assign mult = x_o * y_o ; 
    register #(.WIDTH(WIDTH)) xI (
        .clk(clk),
        .rst(rst),
        .D(x_input_reg ),
        .Q(x_o)
    ); 
    register #(.WIDTH(WIDTH)) yI (
        .clk(clk),
        .rst(rst),
        .D(y_input_reg),
        .Q(y_o)
    ); 
    always @(posedge clk) begin
       
        if (rst) begin
            x_input_reg <= '0;
            y_input_reg <= '0;
        end else if (data_valid && en) begin
            x_input_reg <= x;
            y_input_reg <= y;
            /// count = count +1 ; 
        end 

    end 
    //// ---------------fin de multiplicacion --------------------------/// 



// // alinear data_valid con multiplicacion  
//// event register ------------------------------------
reg data_valid_d1;
always @(posedge clk) begin
    if (rst)
        data_valid_d1 <= 1'b0;
    else
        data_valid_d1 <= data_valid;
end
//// end event register ------------------------------------


wire signed [ACC_WIDTH-1:0] mult_ext;
assign mult_ext = {{(ACC_WIDTH-2*WIDTH){mult[2*WIDTH-1]}}, mult};
wire signed [ACC_WIDTH-1:0] acc_n;
reg signed [ACC_WIDTH-1:0] acc_reg ; 
assign acc_n = acc_reg + mult_ext;
assign acc = acc_n ; 


always @(posedge clk) begin
    if (rst) begin
        acc_reg <= 0;
    end else if (data_valid_d1 && en) begin
        acc_reg <=acc_n ; //acc+ mult_ext ; //{{(ACC_WIDTH-2*WIDTH){mult[2*WIDTH-1]}}, mult};
    end 
    //else begin
    //    acc <= acc_n;   // mantiene valor (MUY importante)
    //end
end







endmodule