    module dmem #(parameter logic SYNC_READ = 0, parameter INIT_FILE = "", parameter int DEPTH = 64) ( 
        input logic clk, we, re,    
        input logic [31:0] ad,
        output logic [31:0] read_port,
        input logic [31:0] write_port);
        localparam AW = $clog2(DEPTH); //local paramater for add width. clog2 is log.
        logic [31:0] memory [DEPTH]; 
        //memory is byte addressable. 1 byte is 8bits. 1 word here is 4 bytes. Total bytes = 64 * 4

        if(INIT_FILE != "") begin
            initial $readmemh(INIT_FILE, memory); //readmemh reads system file of hex digits and puts it into the array.
        end

       
        if (SYNC_READ) begin: gsync //generator if (outside of any always/inital block). Only one of the two circuits
        //is made based on the parameter. 
        always_ff @ (posedge clk) begin
        if(re) read_port <= memory[ad[AW+1:2]];
        end 
        end
        else begin : gasync
        always_comb read_port = memory[ad[AW+1:2]];
        end     

        always_ff @ (posedge clk) begin
        if(we)
        memory[ad[AW+1:2]] <= write_port;
        end
    endmodule






