`timescale 1ns / 1ps




module tb_file_processing ; 
    parameter WIDTH = 12;

    reg clk = 0 ;
    reg rst = 1;
    reg en  = 0;
    reg data_valid = 0 ; 
    reg signed [WIDTH-1:0] x;
    reg signed [WIDTH-1:0] y;

    integer i ; 
    reg signed [WIDTH-1:0] mem_x [0:2099];
    reg signed [WIDTH-1:0] mem_y [0:2099];
    wire signed[17:0] phase ; 
// DUT
    measure_phase_top #(WIDTH) uut (
        .clk(clk),
        .rst(rst),
        .x(x),
        .y(y),
        .data_valid(data_valid),
        .phase(phase)
    );

   always #5 clk = ~clk;

 
    initial begin
        clk = 0;
        rst = 1;
        data_valid = 0;
        x = 0;
        /// generate vvp and vcd 
        $dumpfile("top_module_tb.vcd");
        $dumpvars(0, tb_file_processing);
        $readmemh("mac/x_input.txt", mem_x); 
        $readmemh("mac/y_input.txt", mem_y); 

        // reset
        #20;
        rst = 0;
        #80 ; 
        /// fs = 1MSPS ! 
        for (i = 0; i< 2101; i= i+1) begin 
            @(negedge clk); 
             data_valid = 1 ; 
             x = mem_x[i];   // Entregamos el dato X
             y =$signed( mem_y[i]);   // Entregamos el dato y
            @(negedge clk); 
            data_valid = 0;
            repeat (98) @(negedge clk);        
        end
        //$display ("n = 2048 - Sxx = %0d - python Sxx = 262516461", uut.sxx) ; 
        #5000000;
        $finish;
    end
    
endmodule