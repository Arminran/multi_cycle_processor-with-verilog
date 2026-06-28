module data_memory(
    input wire clk,
    input wire mem_write,
    input wire mem_read,
    input wire [7:0] address,     
    input wire [7:0] write_data,  
    output reg [7:0] read_data    
);
    reg [7:0] memory [0:255];      
    integer i;
   
    initial begin
        for (i = 0; i < 256; i = i + 1)
            memory[i] = 8'h00;      
    end

    always @(posedge clk) begin
        if (mem_write)
            memory[address] <= write_data;  
    end

    always @(*) begin
        if (mem_read)
            read_data = memory[address];
        else
            read_data = 8'h00;      
    end
    
endmodule