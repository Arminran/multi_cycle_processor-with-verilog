module B(
    input wire clk,
    input wire reset,
    input wire b_write,
    input wire [7:0] B_next,
    output reg [7:0] B_current
);
    always @(posedge clk or posedge reset) begin
        if (reset)
            B_current <= 8'd0;
        else if (b_write)
            B_current <= B_next;
    end
endmodule