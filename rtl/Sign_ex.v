`timescale 1ns / 1ps

module sign_extend(
input [7:0] x,
output [11:0] y
);


assign y = (x[7] == 0) ? {4'b0000 , x } : {4'b1111 , x } ; 


endmodule
