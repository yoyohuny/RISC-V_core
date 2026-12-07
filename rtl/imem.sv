module imem #(parameter int DEPTH = 64, parameter string INIT_FILE = "prog/test1.hex")(
    output logic [31:0] rd,
    input logic [31:0] a, 
    input clk
);
dmem #(.SYNC_READ(0), .INIT_FILE(INIT_FILE), .DEPTH(DEPTH)) imem1 (.clk(clk), .re(1'b1),
 .we(1'b0), .ad(a), .read_port(rd), .write_port(32'b0));
    
endmodule