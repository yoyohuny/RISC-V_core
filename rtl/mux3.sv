module mux3 #(parameter int WIDTH = 32)(input logic [WIDTH - 1:0] a, b, c, input logic [1:0] sel, output logic[WIDTH - 1:0] y);
always_comb begin
    case (sel)
        2'b00: y = a;
        2'b01: y = b; 
        default: y = c;
    endcase
end
endmodule
