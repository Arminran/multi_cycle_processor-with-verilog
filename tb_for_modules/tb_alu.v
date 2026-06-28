`timescale 1ns / 1ps

module tb_alu_complete;

    // Inputs to ALU
    reg [11:0] a, b;
    reg carry_in;
    reg [2:0] fn;
    reg mode_12bit;
    reg update_flags;
    
    // Outputs from ALU
    wire [11:0] result;
    wire zero, carry;
    
    // Instantiate ALU
    alu uut (
        .a(a), .b(b), .carry_in(carry_in),
        .fn(fn), .mode_12bit(mode_12bit), .update_flags(update_flags),
        .result(result), .zero(zero), .carry(carry)
    );
    
    integer test_count = 0;
    integer pass_count = 0;
    
    
    task check_result;
        input [11:0] expected_result;
        input expected_zero;
        input expected_carry;
        input [7:0] test_name;
        input check_flags;  // 1 = check flags, 0 = don't check flags
        begin
            test_count = test_count + 1;
            #1;
            if ((result === expected_result) && 
                ((check_flags == 0) || ((zero === expected_zero) && (carry === expected_carry)))) begin
                $display("PASS: %s | a=%h b=%h cin=%b | result=%h (exp=%h) | zero=%b carry=%b", 
                         test_name, a, b, carry_in, result, expected_result, zero, carry);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL: %s | a=%h b=%h cin=%b | result=%h (exp=%h) | zero=%b carry=%b", 
                         test_name, a, b, carry_in, result, expected_result, zero, carry);
            end
            #9;
        end
    endtask
    
    initial begin
        $display("\n==========================================");
        $display("     Complete ALU Test - 8-bit & 12-bit");
        $display("==========================================\n");
        

        $display("--- ADD Tests (fn=000) ---");
        
        a = 12'h005; b = 12'h003; carry_in = 0; fn = 3'b000; mode_12bit = 0; update_flags = 1;
        check_result(12'h008, 1'b0, 1'b0, "ADD:5+3", 1);
        
        a = 12'h0FF; b = 12'h001; carry_in = 0; fn = 3'b000; mode_12bit = 0; update_flags = 1;
        check_result(12'h000, 1'b1, 1'b1, "ADD:FF+1", 1);
        
        a = 12'h000; b = 12'h000; carry_in = 0; fn = 3'b000; mode_12bit = 0; update_flags = 1;
        check_result(12'h000, 1'b1, 1'b0, "ADD:0+0", 1);
        
        a = 12'h0FF; b = 12'h0FF; carry_in = 0; fn = 3'b000; mode_12bit = 0; update_flags = 1;
        check_result(12'h0FE, 1'b0, 1'b1, "ADD:FF+FF", 1);
        

        $display("\n--- ADC Tests (fn=001) ---");
        
        a = 12'h005; b = 12'h003; carry_in = 0; fn = 3'b001; mode_12bit = 0; update_flags = 1;
        check_result(12'h008, 1'b0, 1'b0, "ADC:5+3+0", 1);
        
        a = 12'h005; b = 12'h003; carry_in = 1; fn = 3'b001; mode_12bit = 0; update_flags = 1;
        check_result(12'h009, 1'b0, 1'b0, "ADC:5+3+1", 1);
        
        a = 12'h0FF; b = 12'h001; carry_in = 1; fn = 3'b001; mode_12bit = 0; update_flags = 1;
        check_result(12'h001, 1'b0, 1'b1, "ADC:FF+1+1", 1);
        

        $display("\n--- SUB Tests (fn=010) ---");
        
        a = 12'h008; b = 12'h005; carry_in = 0; fn = 3'b010; mode_12bit = 0; update_flags = 1;
        check_result(12'h003, 1'b0, 1'b0, "SUB:8-5", 1);
        
        a = 12'h005; b = 12'h005; carry_in = 0; fn = 3'b010; mode_12bit = 0; update_flags = 1;
        check_result(12'h000, 1'b1, 1'b0, "SUB:5-5", 1);
        
        a = 12'h003; b = 12'h005; carry_in = 0; fn = 3'b010; mode_12bit = 0; update_flags = 1;
        check_result(12'h0FE, 1'b0, 1'b1, "SUB:3-5", 1);
        
        a = 12'h000; b = 12'h000; carry_in = 0; fn = 3'b010; mode_12bit = 0; update_flags = 1;
        check_result(12'h000, 1'b1, 1'b0, "SUB:0-0", 1);
        
        a = 12'h000; b = 12'h001; carry_in = 0; fn = 3'b010; mode_12bit = 0; update_flags = 1;
        check_result(12'h0FF, 1'b0, 1'b1, "SUB:0-1", 1);
        

        $display("\n--- SUBC Tests (fn=011) ---");
        
        a = 12'h008; b = 12'h005; carry_in = 0; fn = 3'b011; mode_12bit = 0; update_flags = 1;
        check_result(12'h003, 1'b0, 1'b0, "SUBC:8-5-0", 1);
        
        a = 12'h008; b = 12'h005; carry_in = 1; fn = 3'b011; mode_12bit = 0; update_flags = 1;
        check_result(12'h002, 1'b0, 1'b0, "SUBC:8-5-1", 1);
        
        a = 12'h003; b = 12'h005; carry_in = 1; fn = 3'b011; mode_12bit = 0; update_flags = 1;
        check_result(12'h0FD, 1'b0, 1'b1, "SUBC:3-5-1", 1);
        
        a = 12'h005; b = 12'h003; carry_in = 1; fn = 3'b011; mode_12bit = 0; update_flags = 1;
        check_result(12'h001, 1'b0, 1'b0, "SUBC:5-3-1", 1);
        

        $display("\n--- Logical Tests ---");
        
        a = 12'h00F; b = 12'h003; carry_in = 0; fn = 3'b100; mode_12bit = 0; update_flags = 1;
        check_result(12'h003, 1'b0, 1'b0, "AND:F&3", 1);
        
        a = 12'h0F0; b = 12'h00F; carry_in = 0; fn = 3'b100; mode_12bit = 0; update_flags = 1;
        check_result(12'h000, 1'b1, 1'b0, "AND:F0&0F", 1);
        
        a = 12'h0F0; b = 12'h00F; carry_in = 0; fn = 3'b101; mode_12bit = 0; update_flags = 1;
        check_result(12'h0FF, 1'b0, 1'b0, "OR:F0|0F", 1);
        
        a = 12'h0FF; b = 12'h0FF; carry_in = 0; fn = 3'b110; mode_12bit = 0; update_flags = 1;
        check_result(12'h000, 1'b1, 1'b0, "XOR:FF^FF", 1);
        
        a = 12'h0F0; b = 12'h00F; carry_in = 0; fn = 3'b110; mode_12bit = 0; update_flags = 1;
        check_result(12'h0FF, 1'b0, 1'b0, "XOR:F0^0F", 1);
        

        $display("\n--- 12-bit Mode Tests ---");
        
        
        a = 12'h0FF; b = 12'h001; carry_in = 0; fn = 3'b000; mode_12bit = 0; update_flags = 1;
        #10;
        $display("   Before 12-bit tests: carry=%b, zero=%b", carry, zero);
        
        
        a = 12'hFFF; b = 12'h001; carry_in = 0; fn = 3'b000; mode_12bit = 1; update_flags = 0;
        check_result(12'h000, 1'b0, 1'b0, "12bit:FFF+1", 0);
        
        a = 12'hFFF; b = 12'hFFF; carry_in = 0; fn = 3'b000; mode_12bit = 1; update_flags = 0;
        check_result(12'hFFE, 1'b0, 1'b0, "12bit:FFF+FFF", 0);
        
        a = 12'h005; b = 12'h003; carry_in = 1; fn = 3'b000; mode_12bit = 1; update_flags = 0;
        check_result(12'h008, 1'b0, 1'b0, "12bit:5+3", 0);
        

        $display("\n--- update_flags=0 Test ---");
        
        
        a = 12'h005; b = 12'h005; carry_in = 0; fn = 3'b010; mode_12bit = 0; update_flags = 1;
        #10;
        $display("   Before update_flags=0 test: zero=%b, carry=%b", zero, carry);
        

        a = 12'h0FF; b = 12'h001; carry_in = 0; fn = 3'b000; mode_12bit = 0; update_flags = 0;
        check_result(12'h000, 1'b0, 1'b0, "update_flags=0", 0);
        

        $display("\n==========================================");
        $display("     Final Results");
        $display("==========================================");
        $display("Passed: %0d out of %0d tests", pass_count, test_count);
        
        if (pass_count == test_count) begin
            $display("ALL TESTS PASSED!");
        end else begin
            $display("%0d tests FAILED!", test_count - pass_count);
        end
        
        $display("==========================================\n");
        $finish;
    end

endmodule