
module zero_extend(
    input [7:0] x,
    output [11:0] y
);
    assign y = {4'b0000, x};
endmodule