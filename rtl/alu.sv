module alu(input logic [31:0] SrcA, SrcB, input logic [3:0] ALUControl, 
output logic Zero, output logic [31:0] ALUResult);
always_comb begin 
//logic signed [31:0] SigA = SrcA;
//logic signed [31:0] SigB = SrcB;
//This is WRONG. This will initialize once, variables declared inside procedural blocks are static!
case (ALUControl)
    4'b0000:  ALUResult = SrcA + SrcB;
    4'b1000:  ALUResult = SrcA - SrcB;
    4'b0100:  ALUResult = SrcA ^ SrcB;
    4'b0110:  ALUResult = SrcA | SrcB;
    4'b0111:  ALUResult = SrcA & SrcB;
    4'b0001:  ALUResult = SrcA << SrcB[4:0];
    4'b0010:  ALUResult = ($signed(SrcA) < $signed(SrcB)) ? 32'h00000001: 32'b0; 
    4'b0011:  ALUResult = (SrcA < SrcB) ? 32'h00000001: 32'b0; 
    4'b0101:  ALUResult = SrcA >> SrcB[4:0]; //0s shifted in  
    4'b1101:  ALUResult = $signed(SrcA) >>> SrcB[4:0]; // signed bit shifted in (>>> Arithemetic shift)

    default: ALUResult = 32'b0;
endcase

if (ALUResult == 32'b0) 
Zero = 1;
else 
Zero = 0;

end

endmodule