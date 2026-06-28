

`timescale 1ns / 1ps

module tb_extend;
    reg [7:0] x;
    wire [11:0] zero_ext, sign_ext;
    
    zero_extend u_zero (.x(x), .y(zero_ext));
    sign_extend u_sign (.x(x), .y(sign_ext));
    
    initial begin
        $display("========== extend ==========");
        
        x = 8'h05; #10;
        $display("x=05 -> zero=%h, sign=%h", zero_ext, sign_ext);
        
        x = 8'h80; #10;
        $display("x=80 -> zero=%h, sign=%h", zero_ext, sign_ext);
        
        x = 8'hFF; #10;
        $display("x=FF -> zero=%h, sign=%h", zero_ext, sign_ext);
        
        $finish;
    end
endmodule