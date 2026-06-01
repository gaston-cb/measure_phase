module sqrt_non_restoring #
(
    parameter W = 48
)(
    input  wire clk,       
    input  wire rst,      
    input  wire enable,        //start the algorithm of sqrt in X input value 
    input  wire [W-1:0] X,    /// value input 
    output reg [W/2-1:0] Q,  //result of sqrt in w/2 bits! 
    output reg [W-1:0] Q_fix_point ,///Q <= q_Out << 8;
    output reg end_sqrt
);

    
    // reg
    reg [W/2-1:0] q_Out; /// test for end value retain!  
    reg signed [W:0] R;
    reg [$clog2(W/2+1)-1:0] i;
    reg busy;

    reg signed [W:0] R_shift;
    reg signed [W:0] trial;
    reg [1:0] bits;

    always @(posedge clk) begin
        if (rst) begin
            R        <= 0;
            Q        <= 0;
            i        <= W/2;
            busy     <= 0;
            end_sqrt <= 0;
            q_Out <= 0 ; 
        end
        else begin
            end_sqrt <= 0;
            // -------- IDLE --------
            if (!busy) begin
                if (enable) begin
                    // arranque de un nuevo cálculo
                    R    <= 0;
                    i    <= W/2;
                    busy <= 1; 
                    q_Out<=0 ; 
                end
            end
            // -------- RUN --------
            else if (busy && enable) begin
                bits    = X[2*i-1 -: 2];
                R_shift = { R[W-3:0], bits };
                trial   = R_shift - { q_Out, 2'b01 };
                if (!trial[W]) begin
                    R <= trial;
                    q_Out<={ q_Out[W/2-2:0], 1'b1 } ; 
                end
                else begin
                    R <= R_shift;
                    q_Out<={ q_Out[W/2-2:0], 1'b0 } ; 

                end
                i <= i - 1;
                if (i == 1) begin
                    end_sqrt <= 1;
                    busy     <= 0;  // ← listo para el próximo
                    q_Out<={ q_Out[W/2-2:0], 1'b0 };
                    Q<={ q_Out[W/2-2:0], 1'b0 } ; //q_Out ;  
                    //Q_fix_point <= q_Out<<8 ; 
                    Q_fix_point <= {q_Out[W/2-2:0], 1'b0 }<<8 ;
                end
            end
            // enable = 0 → pausa limpia
        end
    end



endmodule