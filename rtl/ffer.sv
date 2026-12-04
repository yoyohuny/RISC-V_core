module ffer #(parameter int WIDTH = 8)(
    input logic [WIDTH - 1: 0] d, output logic [WIDTH - 1 : 0] q, input logic reset, clk, enable);
    always_ff @ (posedge clk, posedge reset) begin
        if (reset == 1) begin
            q <= '0;
        end
        if(enable == 1)
        q <= d;
    end
endmodule
