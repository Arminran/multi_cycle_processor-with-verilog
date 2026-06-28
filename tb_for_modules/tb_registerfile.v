`timescale 1ns / 1ps
module tb_register_file();

    reg clk, reset, reg_write;
    reg [2:0] read_reg1, read_reg2, write_reg;
    reg [7:0] write_data;
    wire [7:0] read_data1, read_data2;
    
    register_file uut (
        .clk(clk), .reset(reset), .reg_write(reg_write),
        .read_reg1(read_reg1), .read_reg2(read_reg2),
        .write_reg(write_reg), .write_data(write_data),
        .read_data1(read_data1), .read_data2(read_data2)
    );
    
    always #5 clk = ~clk;
    
    initial begin

        clk = 0; reset = 1; reg_write = 0;
        read_reg1 = 3'b000; read_reg2 = 3'b000;
        write_reg = 3'b000; write_data = 8'h00;
        

        $display("Time=%0t: Reset started", $time);
        #10; reset = 0;
        $display("Time=%0t: Reset released", $time);
        
        #10;
 
        reg_write = 1; write_reg = 3'b001; write_data = 16'h1234;
        #10;
        $display("Time=%0t: Written R[1] = 0x%h", $time, write_data);
        
 
        write_reg = 3'b010; write_data = 8'h78;
        #10;
        $display("Time=%0t: Written R[2] = 0x%h", $time, write_data);
        

        reg_write = 0; read_reg1 = 3'b001; read_reg2 = 3'b010;
        #10;
        $display("Time=%0t: Read R[1]=0x%h, R[2]=0x%h", $time, read_data1, read_data2);
        
        $finish;
    end
endmodule