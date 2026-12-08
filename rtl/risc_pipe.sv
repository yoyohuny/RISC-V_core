module risc_pipe #(parameter INIT_FILE = "prog/test_nops.hex")(input logic clk, reset, output logic [31:0] PC, instr, WriteData, DataAddr,
 output logic MemWrite);
logic [31:0] imm_next, reg_read2, SrcADE, reg_read2EM, reg_read2DE, Result, mem_read, mem_readEW, ImmExt,ImmExtDE, SrcA, SrcB, ALUResult, ALUResultEM, ALUResultMW, instrFD, instrDE, instrEM, instrMW;
logic RegWrite, ALUSrc, Zero, MemWriteD;
logic [1:0] ImmSrc, ResultSrc;
logic [3:0] ALUControl;
logic [8:0] controlDE;
logic[3:0] controlEM, controlMW;

adder #(.WIDTH(32)) in_adder (.a(PC), .b(32'd4), .sum(imm_next));
imem #(.INIT_FILE(INIT_FILE)) inmem (.a(PC), .rd(instrFD));
ffr #(.WIDTH(32)) PCff (.q(PC), .d(imm_next), .clk(clk), .reset(reset));
ffr #(.WIDTH(32)) FD (.q(instr), .d(instrFD), .clk(clk), .reset(reset));

controller c (.instr(instr), .MemWrite(MemWriteD), .RegWrite(RegWrite), .ALUSrc(ALUSrc),
 .ImmSrc(ImmSrc), .ResultSrc(ResultSrc), .ALUControl(ALUControl));

regfile reg_bank(.write_port(Result), .clk(clk), .we(controlMW[0]), 
.read_ad1(instr[19:15]), .read_ad2(instr[24:20]), .write_ad(instrMW[11:7]),
.read_port1(SrcADE), .read_port2(reg_read2DE));

extend ex(.instr(instr[31:7]), .ImmSrc(ImmSrc), .ImmExt(ImmExtDE));


ffr #(.WIDTH(9)) DE (.q(controlDE), .d({ResultSrc, MemWriteD, RegWrite, ALUControl, ALUSrc}), .clk(clk), .reset(reset));
ffr #(.WIDTH(32)) DERE (.q(reg_read2EM), .d(reg_read2DE), .clk(clk), .reset(reset));
ffr #(.WIDTH(32)) DEIE (.q(ImmExt), .d(ImmExtDE), .clk(clk), .reset(reset));
ffr #(.WIDTH(32)) DESA (.q(SrcA), .d(SrcADE), .clk(clk), .reset(reset));
ffr #(.WIDTH(32)) DEIN (.q(instrDE), .d(instr), .clk(clk), .reset(reset));


mux2 mux(.a(reg_read2EM), .b(ImmExt), .sel(controlDE[0]), .y(SrcB));
alu alu1(.SrcA(SrcA), .SrcB(SrcB), .ALUControl(controlDE[4:1]), .ALUResult(ALUResultEM), .Zero(Zero));

ffr #(.WIDTH(4)) EMc (.q(controlEM), .d(controlDE[8:5]), .clk(clk), .reset(reset));
ffr #(.WIDTH(32)) EMALU (.q(ALUResultMW), .d(ALUResultEM), .clk(clk), .reset(reset));
ffr #(.WIDTH(32)) EMRE (.q(reg_read2), .d(reg_read2EM), .clk(clk), .reset(reset));
ffr #(.WIDTH(32)) EMIN (.q(instrEM), .d(instrDE), .clk(clk), .reset(reset));



dmem memory_bank(.clk(clk), .we(controlEM[1]), .re(1'b1), .ad(ALUResultMW),
 .read_port(mem_readEW), .write_port(reg_read2));   

ffr #(.WIDTH(32)) MWB (.q(mem_read), .d(mem_readEW), .clk(clk), .reset(reset));
ffr #(.WIDTH(4)) MWBC (.q(controlMW), .d(controlEM), .clk(clk), .reset(reset));
ffr #(.WIDTH(32)) MWALU (.q(ALUResult), .d(ALUResultMW), .clk(clk), .reset(reset));
ffr #(.WIDTH(32)) MWIN (.q(instrMW), .d(instrEM), .clk(clk), .reset(reset));


mux3 outMUX (.a(ALUResult), .b(mem_read), .c({32{1'b0}}), .sel(controlMW[3:2]), .y(Result));

assign MemWrite = controlEM[1]; 
assign DataAddr = ALUResultMW; 
assign WriteData = reg_read2; 

endmodule
