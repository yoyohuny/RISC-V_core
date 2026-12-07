module tb_alu;
  logic [31:0] SrcA, SrcB, ALUResult;
  logic [3:0]  ALUControl;
  logic        Zero;
  int          errors = 0;

  alu dut (.SrcA(SrcA), .SrcB(SrcB), .ALUControl(ALUControl),
           .ALUResult(ALUResult), .Zero(Zero));

  // ALUControl = {funct7[5], funct3}
  localparam logic [3:0] ADD = 4'b0000, SUB  = 4'b1000, SLL = 4'b0001,
                         SLT = 4'b0010, SLTU = 4'b0011, XOR = 4'b0100,
                         SRL = 4'b0101, SRA  = 4'b1101, OR  = 4'b0110,
                         AND = 4'b0111;

  
  task automatic check(input logic [3:0] op, input logic [31:0] a, b,
                       input logic [31:0] exp, input string name);
    SrcA = a; SrcB = b; ALUControl = op;
    #1;
    if (ALUResult !== exp || Zero !== (exp == 0)) begin
      $display("FAIL %-24s a=%h b=%h got=%h zero=%b exp=%h", name, a, b, ALUResult, Zero, exp);
      errors++;
    end else
      $display("ok   %-24s result=%h zero=%b", name, ALUResult, Zero);
  endtask

  initial begin
 
    check(ADD,  32'd5,         32'd7,         32'd12,        "add 5+7");
    check(SUB,  32'd7,         32'd7,         32'd0,         "sub 7-7 (Zero=1)");
    check(SLL,  32'h0000_0001, 32'd4,         32'h0000_0010, "sll 1<<4");


    check(SLT,  32'd3,         32'd9,         32'd1,         "slt 3<9");
    check(SLTU, 32'd9,         32'd3,         32'd0,         "sltu 9<3 false");
    check(XOR,  32'hFF00_FF00, 32'h0F0F_0F0F, 32'hF00F_F00F, "xor");
    check(SRL,  32'h0000_0100, 32'd4,         32'h0000_0010, "srl 0x100>>4");
    check(SRA,  32'h0000_0100, 32'd4,         32'h0000_0010, "sra positive");
    check(OR,   32'hF0F0_F0F0, 32'h0F0F_0000, 32'hFFFF_F0F0, "or");
    check(AND,  32'hF0F0_F0F0, 32'hFF00_FF00, 32'hF000_F000, "and");

    check(SLT, 32'hFFFFFFF, 32'H8FFFFFFF, 32'd1, "true");



    if (errors == 0) $display("PASS");
    else             $fatal(1, "%0d test(s) failed", errors);
    $finish;
  end
endmodule
