module regfile (
    input logic [31:0] write_port, 
    input logic clk, we, 
    input logic [4:0] read_ad1, read_ad2, write_ad,
    output logic [31:0] read_port1, read_port2  
);
logic [31:0] data [32]; //not a port
//32 registers, 32 bit wide. x0 always gives 0. 
//if address is written and read at the same time, value taken directly from write port.

always_comb begin //takes no sensitivity list
    if(read_ad1 == 5'b0) read_port1 = 32'b0; 
    else if(we == 1) begin
    if(write_ad == read_ad1)
    read_port1 = write_port;
    else 
    read_port1 = data [read_ad1];
    end
    else read_port1 = data [read_ad1];

    //write full logic for one port, then the other. 
    if(read_ad2 == 5'b0) read_port2 = 32'b0; 
    else if(we == 1) begin
    if(write_ad == read_ad2)
    read_port2 = write_port;
    else 
    read_port2 = data [read_ad2];
    end
    else read_port2 = data [read_ad2];
    
    
    
end

always_ff @ (posedge clk) begin
    if(we == 1 && write_ad != 5'b0)
        data[write_ad] <= write_port;
end 
//in flipflops, to hold and do 'nothing' just dont write a statement for that condition. (Here, we do nothing if we == 0)

endmodule
