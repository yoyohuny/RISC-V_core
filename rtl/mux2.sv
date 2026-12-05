module mux2 #(parameter int WIDTH = 32)(input logic [WIDTH - 1:0] a, b, input logic sel, output logic[WIDTH - 1:0] y);
//assign y = (in[1] & sel) + (in[0] & ~sel); synthesis will extend sel to 32 bits, for these operations. 
assign y = sel ? a : b;
endmodule

