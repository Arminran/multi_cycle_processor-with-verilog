module A(
    input wire clk,
    input wire reset,
    input wire a_write,
    input wire [7:0] A_next,
    output reg [7:0] A_current
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            A_current <= 8'd0;
        else if (a_write)
            A_current <= A_next;
    end
endmodule
