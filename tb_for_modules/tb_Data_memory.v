
`timescale 1ns / 1ps

module tb_data_memory();

    reg clk;
    reg mem_write;
    reg mem_read;
    reg [11:0] address;
    reg [7:0] write_data;
    wire [7:0] read_data;
    
    data_memory uut (
        .clk(clk),
        .mem_write(mem_write),
        .mem_read(mem_read),
        .address(address),
        .write_data(write_data),
        .read_data(read_data)
    );
    
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
    
    initial begin
  
        mem_write = 1;
        mem_read = 0;
        address = 12'd10;
        write_data = 16'h1234;
        #10;
        
        
        mem_write = 1;
        address = 12'd20;
        write_data = 16'h5678;
        #10;
        
        
        mem_write = 0;
        mem_read = 1;
        address = 12'd10;
        #10;
        
        
        address = 12'd20;
        #10;
        
        
        address = 12'd30;
        #10;
        
        $finish;
    end
    
endmodule
