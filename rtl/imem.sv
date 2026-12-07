module imem #(parameter int DEPTH = 64, INIT_FILE = "")(
    output logic [31:0] rd,
    input logic [31:0] a, 
    input clk
);
dmem #(.SYNC_READ(0), .INIT_FILE(INIT_FILE), .DEPTH(DEPTH)) imem1 (.clk(clk), .re(1'b1), .we(1'b0), .ad(ad), .read_port(ins), .write_port(32'b0));
    
endmodule