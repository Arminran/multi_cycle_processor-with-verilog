module pc(
    input wire clk,
    input wire reset,
    input wire pc_write,
    input wire [11:0] pc_next,
    output reg [11:0] pc_current
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            pc_current <= 12'd0;
        else if (pc_write)
            pc_current <= pc_next;
    end
endmodule