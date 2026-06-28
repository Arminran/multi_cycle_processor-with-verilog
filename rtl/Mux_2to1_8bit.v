
module multiplexer_2to1_8bit (

input [7:0] a,
input [7:0] b,
input select,
output [7:0] result
);


assign result = (select == 0) ? a : b;


endmodule