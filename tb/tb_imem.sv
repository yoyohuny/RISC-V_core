`default_nettype none
module tb_imem;
  logic [31:0] a, rd;
  int          errors = 0;

  imem dut (.a(a), .rd(rd));

  // expected words: assemble the program yourself FIRST, then compare
  logic [31:0] expected [0:5];

  initial begin
    expected[0] = 32'h00500093;  expected[1] = 32'h00700113;
    expected[2] = 32'h002081B3;  expected[3] = 32'h00302423;
    expected[4] = 32'h00802203;  expected[5] = 32'h004202B3;
  end

  initial begin
    #1;
    for (int i = 0; i < 6; i++) begin
      a = i * 4;                 // PC is a byte address: 0, 4, 8, ...
      #1;
      if (rd !== expected[i]) begin
        $display("FAIL PC=%0d got=%h expected=%h", a, rd, expected[i]);
        errors++;
      end else
        $display("ok   PC=%0d instr=%h", a, rd);
    end
    a = 32'd5; #1;               // a[1:0] must be ignored: same word as PC=4
    if (rd !== expected[1]) begin
      $display("FAIL byte offset not ignored: got=%h", rd); errors++;
    end
    if (errors == 0) $display("PASS");
    else             $fatal(1, "%0d test(s) failed", errors);
    $finish;
  end
endmodule
