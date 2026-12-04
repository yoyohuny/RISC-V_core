    module dmem #(parameter logic SYNC_READ = 0) ( 
        input logic clk, we, re,
        input logic [7:0] ad,
        output logic [31:0] read_port,
        input logic [31:0] write_port);
        logic [31:0] memory [64]; 
        //memory is byte addressable. 1 byte is 8bits. 1 word here is 4 bytes. Total bytes = 64 * 4

        if (SYNC_READ) begin: gsync //generator if (outside of any always/inital block). Only one of the two circuits
        //is made based on the parameter. 
        always_ff @ (negedge clk) begin
        if(re) read_port <= memory[ad[7:2]];
        end 
        end
        else begin : gasync
        always_comb read_port = memory[ad[7:2]];
        end     

        always_ff @ (posedge clk) begin
        if(we)
        memory[ad[7:2]] <= write_port;
        end

    endmodule






