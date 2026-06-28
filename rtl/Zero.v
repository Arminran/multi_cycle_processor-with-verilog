

`timescale 1ns/1ps
module Zero(
    input wire clk,
    input wire reset,
    input wire  Z_next,
    output reg  Z_current
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            Z_current <= 1'b0;
        else
            Z_current <= Z_next;
    end
endmodule