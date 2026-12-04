module ffr #(parameter int WIDTH = 8)(
    input logic [WIDTH - 1: 0] d, output logic [WIDTH - 1 : 0] q, input logic reset, clk);
    always_ff @ (posedge clk, posedge reset) begin
        if (reset == 1) begin
            q <= '0;
        end
        else 
        q <= d;
    end
endmodule
