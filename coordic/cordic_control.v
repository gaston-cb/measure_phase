`timescale 1ns / 1ps

module cordic_control (
    input clk,
    input rst,
    input start,
    input mode,       // 0 = rotador, 1 = vectorial
    input iter_last,  // 1 cuando se llega a la ultima iteracion
    input sign_y,     // bit de signo de Y
    input sign_z,     // bit de signo de Z

    output reg mux_sel,
    output reg reg_en,
    output reg counter_en,
    output reg counter_rst,
    output reg done,

    output reg op_x,
    output reg op_y,
    output reg op_z
);

    // Estados
    localparam IDLE    = 2'b00;
    localparam LOAD    = 2'b01;
    localparam COMPUTE = 2'b10;
    localparam FINISH  = 2'b11;

    reg [1:0] state;
    reg [1:0] next_state;

    // ---------------------------------------------------------
    // Registro de estado
    // ---------------------------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    // ---------------------------------------------------------
    // Logica de siguiente estado
    // ---------------------------------------------------------
    always @(*) begin
        case (state)
            IDLE: begin
                if (start)
                    next_state = LOAD;
                else
                    next_state = IDLE;
            end

            LOAD: begin
                next_state = COMPUTE;
            end

            COMPUTE: begin
                if (iter_last)
                    next_state = FINISH;
                else
                    next_state = COMPUTE;
            end

            FINISH: begin
                next_state = IDLE;
            end

            default: begin
                next_state = IDLE;
            end
        endcase
    end

    // ---------------------------------------------------------
    // Logica de salidas principales de la FSM
    // ---------------------------------------------------------
    always @(*) begin
        // valores por defecto
        mux_sel     = 1'b0;
        reg_en      = 1'b0;
        counter_en  = 1'b0;
        counter_rst = 1'b0;
        done        = 1'b0;

        case (state)
            IDLE: begin
                mux_sel     = 1'b0;
                reg_en      = 1'b0;
                counter_en  = 1'b0;
                counter_rst = 1'b0;
                done        = 1'b0;
            end

            LOAD: begin
                mux_sel     = 1'b0; // cargar valores iniciales
                reg_en      = 1'b1; // cargar registros
                counter_en  = 1'b0;
                counter_rst = 1'b1; // reiniciar contador
                done        = 1'b0;
            end

            COMPUTE: begin
                mux_sel     = 1'b1; // recircular resultados
                reg_en      = 1'b1; // actualizar registros
                counter_en  = 1'b1; // avanzar iteracion
                counter_rst = 1'b0;
                done        = 1'b0;
            end

            FINISH: begin
                mux_sel     = 1'b1;
                reg_en      = 1'b0;
                counter_en  = 1'b0;
                counter_rst = 1'b0;
                done        = 1'b1;
            end

            default: begin
                mux_sel     = 1'b0;
                reg_en      = 1'b0;
                counter_en  = 1'b0;
                counter_rst = 1'b0;
                done        = 1'b0;
            end
        endcase
    end

    // ---------------------------------------------------------
    // Logica de control aritmetico
    // op_x, op_y, op_z controlan suma/resta
    // 0 = suma
    // 1 = resta
    // ---------------------------------------------------------
    always @(*) begin
        // valores por defecto
        op_x = 1'b0;
        op_y = 1'b0;
        op_z = 1'b0;

        if (state == COMPUTE) begin
            if (mode == 1'b0) begin
                // -----------------------------
                // MODO ROTADOR
                // decision segun signo de Z
                // sign_z = 0 -> z >= 0
                // sign_z = 1 -> z < 0
                // -----------------------------
                if (sign_z == 1'b0) begin
                    op_x = 1'b1; // x - y_shift
                    op_y = 1'b0; // y + x_shift
                    op_z = 1'b1; // z - atan
                end else begin
                    op_x = 1'b0; // x + y_shift
                    op_y = 1'b1; // y - x_shift
                    op_z = 1'b0; // z + atan
                end
            end else begin
                // -----------------------------
                // MODO VECTORIAL
                // decision segun signo de Y
                // sign_y = 0 -> y >= 0
                // sign_y = 1 -> y < 0
                // -----------------------------
                if (sign_y == 1'b0) begin
                    op_x = 1'b0; // x + y_shift
                    op_y = 1'b1; // y - x_shift
                    op_z = 1'b0; // z + atan
                end else begin
                    op_x = 1'b1; // x - y_shift
                    op_y = 1'b0; // y + x_shift
                    op_z = 1'b1; // z - atan
                end
            end
        end
    end

endmodule