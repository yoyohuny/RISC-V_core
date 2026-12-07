`default_nettype none
module tb_riscv_sc;
  logic        clk = 0, reset;
  logic [31:0] PC, instr, WriteData, DataAddr;
  logic        MemWrite;
  int          errors = 0, stores = 0;

  risc_sc dut (.clk(clk), .reset(reset), .PC(PC), .instr(instr),
               .WriteData(WriteData), .DataAddr(DataAddr), .MemWrite(MemWrite));

  always #5 clk = ~clk;

  logic [31:0] prog [0:5];

  initial begin
    prog[0] = 32'h00500093;  prog[1] = 32'h00700113;  prog[2] = 32'h002081B3;
    prog[3] = 32'h00302423;  prog[4] = 32'h00802203;  prog[5] = 32'h004202B3;
  end

  initial begin
    $dumpfile("sim/riscv_sc.vcd");
    $dumpvars(0, tb_riscv_sc);
    reset = 1;
    @(negedge clk); @(negedge clk);
    reset = 0;

    for (int i = 0; i < 6; i++) begin
      $display("cycle %0d  PC=%0d  instr=%h  MemWrite=%b  DataAddr=%0d  WriteData=%0d",
               i, PC, instr, MemWrite, DataAddr, WriteData);
      $display("   SrcA=%h SrcB=%h ImmExt=%h ALUSrc=%b ALUControl=%b ALUResult=%h RegWrite=%b Result=%h",
               dut.SrcA, dut.SrcB, dut.ImmExt, dut.ALUSrc, dut.ALUControl, dut.ALUResult, dut.RegWrite, dut.Result);
      if (PC !== i*4)          begin $display("FAIL PC: got %0d expected %0d", PC, i*4); errors++; end
      if (instr !== prog[i])   begin $display("FAIL instr at PC=%0d: got %h expected %h", PC, instr, prog[i]); errors++; end
      if (MemWrite === 1'b1) begin
        stores++;
        if (PC !== 12 || DataAddr !== 8 || WriteData !== 12) begin
          $display("FAIL store: PC=%0d DataAddr=%0d WriteData=%0d (expected PC=12, addr 8, data 12)",
                   PC, DataAddr, WriteData); errors++;
        end
      end
      if (MemWrite !== 1'b0 && MemWrite !== 1'b1) begin
        $display("FAIL MemWrite is %b at PC=%0d", MemWrite, PC); errors++;
      end
      @(negedge clk);
    end

    if (stores != 1) begin $display("FAIL expected exactly 1 store, saw %0d", stores); errors++; end

    if (errors == 0) $display("PASS");
    else             $fatal(1, "%0d check(s) failed", errors);
    $finish;
  end
endmodule