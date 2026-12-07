module tb_controller;
  logic [31:0] instr;
  logic        RegWrite, ALUSrc, MemWrite;
  logic [1:0]  ResultSrc, ImmSrc;
  logic [3:0]  ALUControl;
  
  int          errors = 0;


  controller dut (.instr(instr),
                  .RegWrite(RegWrite), .ALUSrc(ALUSrc), .MemWrite(MemWrite),
                  .ResultSrc(ResultSrc), .ImmSrc(ImmSrc), .ALUControl(ALUControl));

  task automatic check(input logic [31:0] i, input string name,
                       input logic rw, input logic [1:0] imm, input logic asrc,
                       input logic mw, input logic [1:0] res, input logic [3:0] aluc);
    instr = i;
    #1;
    if (!(RegWrite ==? rw) || !(ImmSrc ==? imm) || !(ALUSrc ==? asrc) ||
        !(MemWrite ==? mw) || !(ResultSrc ==? res) || !(ALUControl ==? aluc)) begin
      $display("FAIL %-18s got  RegWrite=%b ImmSrc=%b ALUSrc=%b MemWrite=%b ResultSrc=%b ALUControl=%b",
               name, RegWrite, ImmSrc, ALUSrc, MemWrite, ResultSrc, ALUControl);
      $display("     %-18s want RegWrite=%b ImmSrc=%b ALUSrc=%b MemWrite=%b ResultSrc=%b ALUControl=%b",
               "", rw, imm, asrc, mw, res, aluc);
      errors++;
    end else
      $display("ok   %-18s ALUControl=%b", name, ALUControl);
  endtask

  initial begin
    check(32'h00802203, "lw x4,8(x0)",     1, 2'b00, 1, 0, 2'b01, 4'b0000);
    check(32'h00302423, "sw x3,8(x0)",     0, 2'b01, 1, 1, 2'bxx, 4'b0000);
    check(32'h002081B3, "add x3,x1,x2",    1, 2'bxx, 0, 0, 2'b00, 4'b0000);
    check(32'h402081B3, "sub x3,x1,x2",    1, 2'bxx, 0, 0, 2'b00, 4'b1000);
    check(32'h0020A1B3, "slt x3,x1,x2",    1, 2'bxx, 0, 0, 2'b00, 4'b0010);
    check(32'h4020D1B3, "sra x3,x1,x2",    1, 2'bxx, 0, 0, 2'b00, 4'b1101);
    check(32'h0020F1B3, "and x3,x1,x2",    1, 2'bxx, 0, 0, 2'b00, 4'b0111);
    check(32'h00500093, "addi x1,x0,5",    1, 2'b00, 1, 0, 2'b00, 4'b0000);
    check(32'hFFF00093, "addi x1,x0,-1",   1, 2'b00, 1, 0, 2'b00, 4'b0000);
    check(32'hC1802093, "slti x1,x0,-1000",1, 2'b00, 1, 0, 2'b00, 4'b0010);
    check(32'h4040D093, "srai x1,x1,4",    1, 2'b00, 1, 0, 2'b00, 4'b1101);
    check(32'h0040D093, "srli x1,x1,4",    1, 2'b00, 1, 0, 2'b00, 4'b0101);
    check(32'h00000000, "illegal (all 0)", 0, 2'bxx, 1'bx, 0, 2'bxx, 4'bxxxx);
    if (errors == 0) $display("PASS");
    else             $fatal(1, "%0d test(s) failed", errors);
    $finish;
  end
endmodule
