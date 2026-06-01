

module measure_phase_top #(
parameter WIDTH = 12
)(
    input wire clk, 
    input wire rst, 
    input wire signed [WIDTH-1:0] x,  // data of adc 
    input wire signed [WIDTH-1:0] y,  // data of adc 
    input wire  data_valid, /// input of ADC data valir  
    //output wire signed[47:0] Sxy 
    output reg signed[17:0] phase 
);


wire enCnt   ; 
wire doneCnt ;
wire rst_first_stage ; 
wire enAcc ; 
wire signed[32:0] Sxx ; 
wire signed[32:0] Sxy; 
wire signed[32:0] Syy ; 
///// signals in-out for operations 
wire signed[65:0] input_sqrt ; 
wire enOp ; 
wire endOp ; 
///// SIGNALS FOR SQRT MODULE 
wire enable_sqrt ; 
wire end_sqrt ; 
wire[65:0] Q_fix_point ;
wire[32:0] q_Out ; 

//// cordic signals  

wire signed[17:0] x_trunc_I ;  // = Sxy [32:15]
wire signed[17:0] y_trunc_I ; // = q_Out[32:15]
wire signed[17:0] z_trunc_I ;  
assign x_trunc_I = Sxy [32:15]   ; // msb data ! 
assign y_trunc_I = q_Out[32:15]  ; // msb data !  

wire signed[17:0] x_out_cordic ;  // = Sxy [32:15]
wire signed[17:0] y_out_cordic ; // = q_Out[32:15]

/// cordic control signals! 
wire start_cordic ; 
wire done_cordic ; 





FSM_pipelineControl FSM_inst(
    .clk(clk),
    .rst(rst) , 
    .done_count(doneCnt),  
    .endOp(endOp), 
    .endSqrt(end_sqrt),
    .finish_cordic(done_cordic),
    .enAcc(enAcc), 
    .enCnt(enCnt),
    .rst_acc_cnt(rst_first_stage),  
    .enOp(enOp) ,
    .sqrt_enabled(enable_sqrt),
    .start_cordic(start_cordic)
);

counterSamplesN #(.N(2049)) counter (
    .clk(clk), 
    .inc(data_valid), 
    .en(enCnt),
    .rst(rst_first_stage),
    .done(doneCnt)
); 


mac #(
    .WIDTH(12), 
    .ACC_WIDTH(33)
)Syy_inst (
    .clk(clk),
    .en(enAcc), 
    .rst(rst_first_stage) ,
    .data_valid(data_valid), /// assume this signal exist in XADC module, i don't know 
    .x(y),
    .y(y),
    ///  outputs 
    .acc(Syy) //check 
);




mac #(
    .WIDTH(12), 
    .ACC_WIDTH(33)
)Sxy_inst (
    .clk(clk),
    .en(enAcc), 
    .rst(rst_first_stage) ,
    .data_valid(data_valid), /// assume this signal exist in XADC module, i don't know 
    .x(x),
    .y(y),
    ///  outputs 
    .acc(Sxy) //check 
);




mac #(
    .WIDTH(12), 
    .ACC_WIDTH(33)
)Sxx_inst (
    .clk(clk),
    .en(enAcc), 
    .rst(rst_first_stage) ,
    .data_valid(data_valid), /// assume this signal exist in XADC module, i don't know 
    .x(x),
    .y(x),
    ///  outputs 
    .acc(Sxx) //check 
);

operation #(
    .WIDTH(12), 
    .ACC_WIDTH(33), 
    .OUT_WIDTH(66) 
)operation_state(
    .clk(clk), 
    .en(enOp),
    .rst(rst), 
    .Sxx(Sxx), 
    .Sxy(Sxy), 
    .Syy(Syy),
    .input_sqrt(input_sqrt), 
    .end_op(endOp)
); 


sqrt_non_restoring #(.W(66)
) sqrt_module_inst
(
    .clk(clk), 
    .rst(rst), 
    .enable(enable_sqrt), 
    .X(input_sqrt), 
    .Q(q_Out), 
    .Q_fix_point(Q_fix_point), 
    .end_sqrt(end_sqrt) 
); 

cordic_top #(
     .N(18),   // ancho de datos
     .ITERW(5),    // ancho del contador
     .M(16)    // numero de iteraciones
)phase_instance (
    .clk(clk),
    .rst (rst_first_stage),
    .start(start_cordic),
    .mode (1'b1),                  // 0 = rotador, 1 = vectorial
    .x_in (x_trunc_I),
    .y_in (y_trunc_I),
    .z_in (18'd0),
    .x_out(x_out_cordic),
    .y_out(y_out_cordic),
    .z_out(phase),
    .done(done_cordic)
);







endmodule