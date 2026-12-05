//extends immediates (which are 12 bit stored)
//in an instruction immediates can be in 2 places (dependent on whether its an i or s type instruction)
//addi x1, x0, 5   = 0x00500093   (I-type: addi, lw)
// 000000000101 | 00000 | 000 | 00001 | 0010011
 //imm[11:0]      rs1     f3    rd      opcode
 //bits 31:20

//sw x3, 8(x0)     = 0x00302423   (S-type: sw)
 //0000000 | 00011 | 00000 | 010 | 01000    | 0100011
 //imm[11:5] rs2     rs1     f3    imm[4:0]   opcode
 //bits 31:25                      bits 11:7

 // op 0010011 I
 // op 0000011 I
 // op 0110011 S
 // op 0100011 R

//module extend(input logic [31:0] instruction, output logic [31:0] imm);
//always_comb begin
//    if(instruction[6:0] == 7'b0100011) begin
//        imm = {{20{instruction[31]}}, instruction[31:25], instruction[11:7]};
//    end
//    else if(instruction[6:0] == 7'b0010011 ||instruction[6:0] == 7'b0000011 || instruction[6:0] == 7'b1100111 || instruction[6:0] == 7'b1110011 || instruction[6:0] == 7'b0001111) begin
//        imm = {{20{instruction[31]}}, instruction[31:20]}; //if else here even if functionally same, costs significantly more logic!
//    
//    end
//    else
//   imm = 32'b0; 


// Even if functionally correct, the code above is undesirable. 
//Parsing the opcode and which instruction to run extend, is NOT handled by the extend block. 
//This is true for any path in the data block. This is handled by the controller, they recieve a signal to run (ImmSrc here)
//by the controller and they run. This separation makes datapath blocks reusable, and helps you extend your ISA or what your hardware can handle
//without changing every single block!

module extend(input logic [31: 7] instr, input logic [1:0] ImmSrc, output logic [31:0] ImmExt);
always_comb begin : ex
    case (ImmSrc)
        2'b00: ImmExt =  {{20{instr[31]}}, instr[31:20]};
        2'b01: ImmExt= {{20{instr[31]}}, instr[31:25], instr[11:7]};

        default: ImmExt = 32'b0;
    endcase
end
endmodule