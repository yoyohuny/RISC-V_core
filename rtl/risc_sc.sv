module risc_sc #(parameter INIT_FILE = "prog/test1.hex")(input logic clk, reset, output logic [31:0] PC, instr, WriteData, DataAddr,
 output logic MemWrite);
logic [31:0] imm_next, reg_read2, Result, mem_read, ImmExt, SrcA, SrcB, ALUResult;
logic RegWrite, ALUSrc, Zero;
logic [1:0] ImmSrc, ResultSrc;
logic [3:0] ALUControl;

adder #(.WIDTH(32)) in_adder (.a(PC), .b(32'd4), .sum(imm_next));
imem #(.INIT_FILE(INIT_FILE)) inmem (.a(PC), .rd(instr));
controller c (.instr(instr), .MemWrite(MemWrite), .RegWrite(RegWrite), .ALUSrc(ALUSrc),
 .ImmSrc(ImmSrc), .ResultSrc(ResultSrc), .ALUControl(ALUControl));
extend ex(.instr(instr[31:7]), .ImmSrc(ImmSrc), .ImmExt(ImmExt));
mux2 mux(.a(reg_read2), .b(ImmExt), .sel(ALUSrc), .y(SrcB));
alu alu1(.SrcA(SrcA), .SrcB(SrcB), .ALUControl(ALUControl), .ALUResult(ALUResult), .Zero(Zero));
regfile reg_bank(.write_port(Result), .clk(clk), .we(RegWrite), 
.read_ad1(instr[19:15]), .read_ad2(instr[24:20]), .write_ad(instr[11:7]),
.read_port1(SrcA), .read_port2(reg_read2));
dmem memory_bank(.clk(clk), .we(MemWrite), .re(1'b1), .ad(ALUResult),
 .read_port(mem_read), .write_port(reg_read2));
ffr #(.WIDTH(32)) PCff (.q(PC), .d(imm_next), .clk(clk), .reset(reset));
mux3 outMUX (.a(ALUResult), .b(mem_read), .c(imm_next), .sel(ResultSrc), .y(Result));


always_comb begin
    if(MemWrite)
    WriteData = reg_read2;
    else
    WriteData = {32{1'bx}};
    if(ResultSrc == 2'b01 || MemWrite == 1)
    DataAddr = ALUResult;
    else
    DataAddr = {32{1'bx}};
end

endmodule

