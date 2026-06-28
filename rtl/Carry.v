
module Carry(
    input wire clk,
    input wire reset,
    input wire  C_next,
    output reg  C_current
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            C_current <= 1'b0;
        else
            C_current <= C_next;
    end
endmodule