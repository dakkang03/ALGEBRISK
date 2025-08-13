// test bench
module tb_riscv_alu;
    reg [31:0] num1, num2;
    reg [3:0] alu_ctrl;
    wire [31:0] result;
    wire zero, overflow, carry_out;
    
    // ALU
    riscv_alu uut (
        .num1(num1),
        .num2(num2),
        .alu_ctrl(alu_ctrl),
        .result(result),
        .zero(zero),
        .overflow(overflow),
        .carry_out(carry_out)
    );
    
    // test
    initial begin
        $dumpfile("alu_test.vcd");
        $dumpvars(0, tb_riscv_alu);
        
        $display("=== RISC-V ALU TEST ===");
        
        // add test
        num1 = 32'h12345678; num2 = 32'h87654321; alu_ctrl = 4'b0000;
        #10; $display("ADD: %h + %h = %h (Z=%b, V=%b, C=%b)", 
                     num1, num2, result, zero, overflow, carry_out);
        
        // sub test 
        num1 = 32'h87654321; num2 = 32'h12345678; alu_ctrl = 4'b0001;
        #10; $display("SUB: %h - %h = %h (Z=%b, V=%b, C=%b)", 
                     num1, num2, result, zero, overflow, carry_out);
        
        // logic gates test
        num1 = 32'hAAAABBBB; num2 = 32'h5555CCCC; alu_ctrl = 4'b0010;
        #10; $display("AND: %h & %h = %h", num1, num2, result);
        
        alu_ctrl = 4'b0011;
        #10; $display("OR:  %h | %h = %h", num1, num2, result);
        
        alu_ctrl = 4'b0100;
        #10; $display("XOR: %h ^ %h = %h", num1, num2, result);
        
        // compare the numbers test
        num1 = 32'h80000000; num2 = 32'h7FFFFFFF; alu_ctrl = 4'b0101;
        #10; $display("SLT: %h < %h = %h (signed)", num1, num2, result);
        
        alu_ctrl = 4'b0110;
        #10; $display("SLTU: %h < %h = %h (unsigned)", num1, num2, result);
        
        // shift test
        num1 = 32'h12345678; num2 = 32'h00000004; alu_ctrl = 4'b0111;
        #10; $display("SLL: %h << %d = %h", num1, num2[4:0], result);
        
        alu_ctrl = 4'b1000;
        #10; $display("SRL: %h >> %d = %h", num1, num2[4:0], result);
        
        num1 = 32'h80000000; alu_ctrl = 4'b1001;
        #10; $display("SRA: %h >>> %d = %h", num1, num2[4:0], result);
        
        $display("=== TEST ENDED ===");
    end
    
endmodule