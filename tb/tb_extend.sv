`default_nettype none
module tb_extend;
  logic [31:0] instr;
  logic [1:0]  ImmSrc;
  logic [31:0] ImmExt;
  int          errors = 0;

  extend dut (.instr(instr[31:7]), .ImmSrc(ImmSrc), .ImmExt(ImmExt));

  task automatic check(input logic [31:0] i, input logic [1:0] src,
                       input logic [31:0] exp, input string name);
    instr = i; ImmSrc = src;
    #1;
    if (ImmExt !== exp) begin
      $display("FAIL %-16s instr=%h ImmSrc=%b got=%h exp=%h", name, i, src, ImmExt, exp);
      errors++;
    end else
      $display("ok   %-16s ImmExt=%h", name, ImmExt);
  endtask

  initial begin
    check(32'h00500093, 2'b00, 32'h00000005, "addi x1,x0,5");
    check(32'hFFF00093, 2'b00, 32'hFFFFFFFF, "addi x1,x0,-1");
    check(32'h7FF00093, 2'b00, 32'h000007FF, "addi max +2047");
    check(32'h80000093, 2'b00, 32'hFFFFF800, "addi min -2048");
    check(32'h00302423, 2'b01, 32'h00000008, "sw x3,8(x0)");
    check(32'hFE302E23, 2'b01, 32'hFFFFFFFC, "sw x3,-4(x0)");
    check(32'h7E302FA3, 2'b01, 32'h000007FF, "sw max +2047");
    if (errors == 0) $display("PASS");
    else             $fatal(1, "%0d test(s) failed", errors);
    $finish;
  end
endmodule