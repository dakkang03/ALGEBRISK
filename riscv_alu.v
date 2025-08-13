// RISC-V ALU basic
module riscv_alu (
    input  [31:0] num1,        // first operand
    input  [31:0] num2,        // second operand
    input  [3:0]  alu_ctrl, // ALU control signal
    output reg [31:0] result,   // result
    output zero,            // Zero flag
    output overflow,        // Overflow flag
    output carry_out        // Carry out flag
);

    // Initialize the ALU control signal
    localparam ADD  = 4'b0000;  // addition
    localparam SUB  = 4'b0001;  // subtraction
    localparam AND  = 4'b0010;  // 
    localparam OR   = 4'b0011;  // 
    localparam XOR  = 4'b0100;  // 
    localparam SLT  = 4'b0101;  // Set Less Than
    localparam SLTU = 4'b0110;  // Set Less Than Unsigned
    localparam SLL  = 4'b0111;  // Shift Left Logical
    localparam SRL  = 4'b1000;  // Shift Right Logical
    localparam SRA  = 4'b1001;  // Shift Right Arithmetic

    // wires
    wire [32:0] add_result;     // 33bits (including carry)
    wire [32:0] sub_result;
    wire        num1_sign, num2_sign, result_sign;
    
    // add/sub for extended equations
    assign add_result = {1'b0, num1} + {1'b0, num2};
    assign sub_result = {1'b0, num1} - {1'b0, num2};
    
    // signed bits
    assign num1_sign = num1[31];
    assign num2_sign = num2[31];
    assign result_sign = result[31];
    
    // main ALU logic
    always @(*) begin
        case (alu_ctrl)
            ADD: begin
                result = add_result[31:0];
            end
            
            SUB: begin
                result = sub_result[31:0];
            end
            
            AND: begin
                result = num1 & num2;
            end
            
            OR: begin
                result = num1 | num2;
            end
            
            XOR: begin
                result = num1 ^ num2;
            end
            
            SLT: begin
                // Whether signed number or not
                if (num1_sign != num2_sign) begin
                    result = num1_sign ? 32'h1 : 32'h0;  // if a is negative value, a < b
                end else begin
                    result = (num1 < num2) ? 32'h1 : 32'h0;
                end
            end
            
            SLTU: begin
                // unsigned numbers
                result = (num1 < num2) ? 32'h1 : 32'h0;
            end
            
            SLL: begin
                // logic left shift == arithmetic left shift
                result = num1 << num2[4:0];
            end
            
            SRL: begin
                // logic right shift
                result = num1 >> num2[4:0];
            end
            
            SRA: begin
                // arithmetic right shift
                result = $signed(num1) >>> num2[4:0];
            end
            
            default: begin
                result = 32'h0;
            end
        endcase
    end
    
    // generate the flag
    assign zero = (result == 32'h0);
    
    // detect overflow (in add/sub cases)
    assign overflow = (alu_ctrl == ADD) ? 
                     (num1_sign == num2_sign) && (result_sign != num1_sign) :
                     (alu_ctrl == SUB) ? 
                     (num1_sign != num2_sign) && (result_sign != num1_sign) : 1'b0;
    
    // carry out (in add case)
    assign carry_out = (alu_ctrl == ADD) ? add_result[32] :
                      (alu_ctrl == SUB) ? ~sub_result[32] : 1'b0;

endmodule