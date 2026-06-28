module IR(
    input wire clk,
    input wire reset,
    input wire ir_write,
    input wire [18:0] IR_next,
    output reg [18:0] IR_current
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            IR_current <= 19'd0;
        else if (ir_write)
            IR_current <= IR_next;
    end
endmodule