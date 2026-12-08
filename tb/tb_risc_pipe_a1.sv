
module tb_risc_pipe_a1;
  logic        clk = 0, reset;
  logic [31:0] PC, instr, WriteData, DataAddr;
  logic        MemWrite;
  int          errors = 0, stores = 0;


  risc_pipe #(.INIT_FILE("prog/test_nops.hex")) dut (.clk(clk), .reset(reset), .PC(PC), .instr(instr),
                                                    .WriteData(WriteData), .DataAddr(DataAddr), .MemWrite(MemWrite));

  always #5 clk = ~clk;

 
  always @(posedge clk) if (!reset && MemWrite === 1'b1) begin
    stores++;
    if (DataAddr !== 8 || WriteData !== 12) begin
      $display("FAIL store: DataAddr=%0d WriteData=%0d (expected addr 8, data 12)", DataAddr, WriteData);
      errors++;
    end
  end

  initial begin
    $dumpfile("sim/risc_pipe_a1.vcd");
    $dumpvars(0, tb_risc_pipe_a1);
    reset = 1;
    @(negedge clk); @(negedge clk);
    reset = 0;
    for (int i = 0; i < 16; i++) begin
      if (PC !== i*4) begin $display("FAIL PC: cycle %0d got %0d expected %0d", i, PC, i*4); errors++; end
      if (MemWrite !== 1'b0 && MemWrite !== 1'b1) begin
        $display("FAIL MemWrite is %b in cycle %0d (control not reset?)", MemWrite, i); errors++;
      end
      @(negedge clk);
    end
    
    if (dut.reg_bank.data[1] !== 5)  begin $display("FAIL x1=%0d expected 5",  dut.reg_bank.data[1]); errors++; end
    if (dut.reg_bank.data[2] !== 7)  begin $display("FAIL x2=%0d expected 7",  dut.reg_bank.data[2]); errors++; end
    if (dut.reg_bank.data[3] !== 12) begin $display("FAIL x3=%0d expected 12", dut.reg_bank.data[3]); errors++; end
    if (dut.reg_bank.data[4] !== 12) begin $display("FAIL x4=%0d expected 12", dut.reg_bank.data[4]); errors++; end
    if (dut.reg_bank.data[5] !== 24) begin $display("FAIL x5=%0d expected 24", dut.reg_bank.data[5]); errors++; end
    if (stores != 1) begin $display("FAIL expected exactly 1 store, saw %0d", stores); errors++; end
    if (errors == 0) $display("PASS");
    else             $fatal(1, "%0d check(s) failed", errors);
    $finish;
  end
endmodule
