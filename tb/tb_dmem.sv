`default_nettype none
module tb_dmem;
  logic        clk = 0, we = 0;
  logic [31:0] a = 0, wd = 0, rd_a, rd_s;

  dmem #(.SYNC_READ(0)) u_async (.clk(clk), .we(we), .re(1'b1), .ad(a), .write_port(wd), .read_port(rd_a));
  dmem #(.SYNC_READ(1)) u_sync  (.clk(clk), .we(we), .re(1'b1), .ad(a), .write_port(wd), .read_port(rd_s));

  always #5 clk = ~clk;

  task automatic write_word(input logic [31:0] addr, input logic [31:0] val);
    @(negedge clk); we = 1; a = addr; wd = val;
    @(negedge clk); we = 0;
  endtask

  task automatic check(input logic [31:0] got, input logic [31:0] exp, input string what);
    if (got !== exp) $fatal(1, "FAIL %s: got %h expected %h", what, got, exp);
  endtask

  initial begin
    $dumpfile("sim/dmem.vcd");
    $dumpvars(0, tb_dmem);
    write_word(32'd4,  32'h1111_1111);
    write_word(32'd8,  32'h2222_2222);
    write_word(32'd12, 32'h3333_3333);
    @(negedge clk); a = 32'd4; #1;
    check(rd_a, 32'h1111_1111, "async read word 1");
    @(negedge clk);                       // a posedge has passed, sync has caught up
    check(rd_s, 32'h1111_1111, "sync read word 1");
    a = 32'd8; #1;
    check(rd_a, 32'h2222_2222, "async follows address at once");
    check(rd_s, 32'h1111_1111, "sync still OLD before the edge");
    @(negedge clk);
    check(rd_s, 32'h2222_2222, "sync NEW after the edge");
    a = 32'd13; #1;
    check(rd_a, 32'h3333_3333, "byte offset ignored");
    @(negedge clk); we = 0; a = 32'd12; wd = 32'hDEAD_BEEF;
    @(negedge clk); #1;
    check(rd_a, 32'h3333_3333, "we=0 does not write");
    $display("PASS");
    $finish;
  end
endmodule
