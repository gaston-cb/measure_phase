module FSM_pipelineControl(
    input wire clk, 
    input wire rst , 
    input wire done_count,  /// finalizacion de MAC y contador  
    input wire endOp, /// end operation 
    input wire endSqrt, //// finished the sqrt operations ! 
    input wire finish_cordic, 
    output reg enAcc,  /// habilitacion de mac 
    output reg enCnt,  /// habilitacion de contador 
    output reg rst_acc_cnt, //// reset de MAC y contador y coordic 
    output reg enOp,  ///enable operations 
    output reg sqrt_enabled,  ////start sqrt compute 
    output reg start_cordic
    );


parameter ACCUM_STATE    = 3'b000;
parameter OPERATIONS     = 3'b001;
parameter SQRT           = 3'b010;
parameter CORDIC_START   = 3'b011;
parameter RESET_ACC      = 3'b100;
parameter CORDIC_WAITING = 3'b101;


reg [2:0] state;
always @(posedge clk) begin
    if (rst) begin
        state <= RESET_ACC;

    end else begin 
        case (state)
            RESET_ACC: begin
                enAcc <= 0;
                enCnt <= 0;
                rst_acc_cnt <= 1'b1;;  //CLEAN ALL DATA INTO mac modules!
                state<= ACCUM_STATE ; 
                enOp<=0 ; 
                sqrt_enabled <=0 ; 
            end 
            ACCUM_STATE: begin 
                enAcc <= 1'b1;
                enCnt <= 1'b1; 
                rst_acc_cnt <= 1'b0;
                if (done_count)
                    state<= OPERATIONS ; 
                 
            end 
            OPERATIONS: begin 
                enAcc <= 1'b0;
                enCnt <= 1'b0; 
                enOp  <= 1'b1;
                if (endOp) begin 
                    state<= SQRT ;  
                end 

            end
            SQRT:begin
                enOp  <= 1'b0;
                sqrt_enabled <=1'b1; 
                if (endSqrt) begin 
                    state <=CORDIC_START ; 
                end 
            end
            CORDIC_START: begin
                sqrt_enabled <=1'b0 ; 
                start_cordic <=1'b1 ; 
                state <=CORDIC_WAITING ; 
                
            end       
            CORDIC_WAITING: begin 
                start_cordic <=1'b0 ; 
                if (finish_cordic)
                    state<=RESET_ACC ; 
            end 
        endcase 
    end 
end 

endmodule