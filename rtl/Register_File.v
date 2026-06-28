module register_file(
    input wire clk,
    input wire reset,
    input wire reg_write,
    input wire [2:0] read_reg1,
    input wire [2:0] read_reg2,
    input wire [2:0] write_reg,
    input wire [7:0] write_data,
    output wire [7:0] read_data1,
    output wire [7:0] read_data2
);
    reg [7:0] regs [7:0];  
    integer i;

    initial begin
        for (i = 0; i < 8; i = i + 1)
            regs[i] = 8'h00;
    end
    
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            for (i = 0; i < 8; i = i + 1)
                regs[i] <= 8'h00;
        end else if (reg_write && (write_reg != 3'b000)) begin  
            regs[write_reg] <= write_data;
        end
    end
    
    assign read_data1 = (read_reg1 == 3'b000) ? 8'h00 : regs[read_reg1];
    assign read_data2 = (read_reg2 == 3'b000) ? 8'h00 : regs[read_reg2];
    
endmodule