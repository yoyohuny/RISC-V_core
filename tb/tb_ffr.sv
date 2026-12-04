module tb_ffr;
logic [7:0] d, q;
logic reset;
logic clk = 0;
always #5 clk = ~clk;

ffr #(.WIDTH(8)) dut (.clk(clk), .reset(reset), .d(d), .q(q));

task automatic check(input [7:0] re);
if(q !== re) $fatal(1, "FAIL, q = %h should be %h", q, re); 
endtask

initial begin
    $dumpfile("sim/ffr.vcd");
    $dumpvars(0, tb_ffr);
    @(negedge clk); 
    reset = 1; d = 8'HFF;
    @(negedge clk); //posedge ff changes in between 
    if (reset == 1 & q!= 8'b0) 
    $fatal(1, "Reset aint working");
    @(negedge clk); 
    reset = 0; d = 8'hA5;
    @(negedge clk); 
    check(8'hA5); #1
    d = 8'h3c;
    check(8'hA5);
    $display("PASS");
    $finish;
end
endmodule
    