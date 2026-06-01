module counterSamplesN #(
parameter N = 2048
)
(
    input clk, 
    input inc, 
    input en,
    input rst,
    output reg done
);


reg [$clog2(N)-1:0] count;

always @(posedge clk) begin 
    if (rst) begin
       count <=0 ; 
       done <= 0 ; 
    end else if(en) begin
        if (inc) begin 
            if (count==N-2) begin 
                count <= 0 ; 
                done  <= 1 ; 
            end else begin 
                done <= 0 ; 
                count <= count + 1 ;             
            end 
        end else begin 
            done <=0 ; 
        end  
    end else begin
        done <=0 ; 
    end 
end 
endmodule