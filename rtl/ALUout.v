module ALUout(
    input wire clk,
    input wire reset,
    input wire aluout_write,
    input wire [11:0] out_next,
    output reg [11:0] out_current
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            out_current <= 12'd0;
        else if (aluout_write)
            out_current <= out_next;
    end
endmodule