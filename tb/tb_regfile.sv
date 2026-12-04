module tb_regfile;
logic [31:0] rp1, rp2, wp;
logic clk = 0; 
logic we;
logic [4:0] ra1, ra2, wa;
int i;
regfile dut (.clk(clk), .we(we), .read_ad1(ra1), .read_ad2(ra2),
               .write_ad(wa), .write_port(wp),
               .read_port1(rp1), .read_port2(rp2));
always #5 clk <= ~clk;

task automatic write_reg(input logic [4:0] addr, input logic [31:0] val);
    @(negedge clk); we = 1; wa = addr; wp = val;
    @(negedge clk); we = 0;
  endtask

task automatic check(input logic [31:0] got, input logic [31:0] exp);
    if (got !== exp) $fatal(1, "FAIL: got %h expected %h", got, exp);
  endtask

initial begin
    $dumpfile("sim/regfile.vcd");
    $dumpvars(0, tb_regfile);
    we = 1; wa = 0; wp = 0; ra1 = 0; ra2 = 0;
    for(i = 5'd1; i <= 5'd31; i = i + 1) begin 
        write_reg(i, 32'hA000_0000 + i);
    end

    for(i = 5'd1; i <= 5'd31; i = i + 1) begin 
        ra1 = i; ra2 = i; #1;
        check(rp1, 32'hA000_0000 + i);
        check(rp2, 32'hA000_0000 + i);
    end

    @(negedge clk);
    wa = 0; ra1 = 0; ra2 = 0; #1; 
    write_reg(5'b0, 32'b1);
    check(rp1, 32'b0);

    @(negedge clk);
    we = 0; ra1 = 5; wp = 32'b0; #1;
    check(rp1, 32'hA0000005);

    @(negedge clk);
    we = 1; wa = 7; ra1 = 6; ra2 = 7; wp = 32'hCAFE_F00D; #1; 
    check(rp2, 32'hCAFE_F00D);
    check(rp1, 32'hA0000006);

    @(negedge clk); 
    we = 1; wa = 0; ra1 = 0; wp = 32'hCAFE_F00D; #1; 
    check(rp1, 32'b0);

    $display("PASS");
    $finish;
end
endmodule





