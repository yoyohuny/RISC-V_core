module tb_ffer;
logic [7:0] d, q;
logic reset, e;
logic clk = 0;
always #5 clk <= ~clk;

ffer #(.WIDTH(8)) dut (.clk(clk), .reset(reset), .d(d), .q(q), .enable(e));

task automatic check(input [7:0] re);
if(q !== re) $fatal(1, "FAIL, q = %h should be %h", q, re); 
endtask

initial begin
    $dumpfile("sim/ffer.vcd");
    $dumpvars(0, tb_ffer);
    @(negedge clk); 
    reset = 1; d = 8'HFF; e = 1;
    @(negedge clk); //posedge ff changes in between 
    if (reset == 1 & q!= 8'b0) 
    $fatal(1, "Reset aint working");
    @(negedge clk); 
    reset = 0; d = 8'hA5; e = 1;
    @(negedge clk); 
    check(8'hA5); #1
    d = 8'h3c;
    check(8'hA5);
    @(negedge clk); 
    reset = 0; d = 8'hAA; e = 0;
    @(negedge clk); 
    check(8'h3c);

    $display("PASS");
    $finish;    
end
endmodule


    