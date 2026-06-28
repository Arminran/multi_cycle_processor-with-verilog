module multiplexer_2to1_12bit (

input [11:0] a,
input [11:0] b,
input select,
output [11:0] result
);


assign result = (select == 0) ? a : b;


endmodule
