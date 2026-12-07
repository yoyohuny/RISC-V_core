module controller (input logic [31:0] instr, output logic MemWrite, RegWrite, ALUSrc,
output logic [1:0] ImmSrc, ResultSrc,
output logic [3:0] ALUControl);

always_comb begin
    if (instr[6:0] == 7'b0110011) begin                  // R-type
        if (instr[30] == 1'b0) begin
            case (instr[14:12])
                3'b000: begin //add
                    ALUControl = 4'b0000; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b0;
                    ImmSrc = 2'bxx; ResultSrc = 2'b00;
                end
                3'b001: begin //sll
                    ALUControl = 4'b0001; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b0;
                    ImmSrc = 2'bxx; ResultSrc = 2'b00;
                end
                3'b010: begin //slt
                    ALUControl = 4'b0010; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b0;
                    ImmSrc = 2'bxx; ResultSrc = 2'b00;
                end
                3'b011: begin //sltu
                    ALUControl = 4'b0011; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b0;
                    ImmSrc = 2'bxx; ResultSrc = 2'b00;
                end
                3'b100: begin //xor
                    ALUControl = 4'b0100; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b0;
                    ImmSrc = 2'bxx; ResultSrc = 2'b00;
                end
                3'b101: begin //srl
                    ALUControl = 4'b0101; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b0;
                    ImmSrc = 2'bxx; ResultSrc = 2'b00;
                end
                3'b110: begin //or
                    ALUControl = 4'b0110; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b0;
                    ImmSrc = 2'bxx; ResultSrc = 2'b00;
                end
                3'b111: begin //and
                    ALUControl = 4'b0111; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b0;
                    ImmSrc = 2'bxx; ResultSrc = 2'b00;
                end
                default: begin
                    RegWrite = 0; MemWrite = 0; ALUSrc = 0; ResultSrc = 2'b00; ImmSrc = 2'b00; ALUControl = 4'b0000;
                end
            endcase
        end
        else begin
            case (instr[14:12])
                3'b000: begin //sub
                    ALUControl = 4'b1000; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b0;
                    ImmSrc = 2'bxx; ResultSrc = 2'b00;
                end
                3'b101: begin //sra
                    ALUControl = 4'b1101; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b0;
                    ImmSrc = 2'bxx; ResultSrc = 2'b00;
                end
                default: begin
                    RegWrite = 0; MemWrite = 0; ALUSrc = 0; ResultSrc = 2'b00; ImmSrc = 2'b00; ALUControl = 4'b0000;
                end
            endcase
        end
    end
    else if (instr[6:0] == 7'b0010011) begin             // I-type ALU
            case (instr[14:12])
                3'b000: begin //addi
                    ALUControl = 4'b0000; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b1;
                    ImmSrc = 2'b00; ResultSrc = 2'b00;
                end
                3'b001: begin //slli
                    ALUControl = 4'b0001; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b1;
                    ImmSrc = 2'b00; ResultSrc = 2'b00;
                end
                3'b010: begin //slti
                    ALUControl = 4'b0010; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b1;
                    ImmSrc = 2'b00; ResultSrc = 2'b00;
                end
                3'b011: begin //sltiu
                    ALUControl = 4'b0011; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b1;
                    ImmSrc = 2'b00; ResultSrc = 2'b00;
                end
                3'b100: begin //xori
                    ALUControl = 4'b0100; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b1;
                    ImmSrc = 2'b00; ResultSrc = 2'b00;
                end
                3'b101: begin //srli
                    if(instr[30] == 0) begin
                      ALUControl = 4'b0101; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b1;
                    ImmSrc = 2'b00; ResultSrc = 2'b00;  
                    end
                    else begin
                        //srai
                        ALUControl = 4'b1101; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b1;
                        ImmSrc = 2'b00; ResultSrc = 2'b00;
                    end
                    
                end
                3'b110: begin //ori
                    ALUControl = 4'b0110; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b1;
                    ImmSrc = 2'b00; ResultSrc = 2'b00;
                end
                3'b111: begin //andi
                    ALUControl = 4'b0111; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b1;
                    ImmSrc = 2'b00; ResultSrc = 2'b00;
                end
                default: begin
                    RegWrite = 0; MemWrite = 0; ALUSrc = 0; ResultSrc = 2'b00; ImmSrc = 2'b00; ALUControl = 4'b0000;
                end
            endcase
    end
    else if (instr[6:0] == 7'b0000011) begin             // lw
        ALUControl = 4'b0000; MemWrite = 1'b0; RegWrite = 1'b1; ALUSrc = 1'b1; ImmSrc = 2'b00; ResultSrc = 2'b01;
    end
    else if (instr[6:0] == 7'b0100011) begin             // sw
        ALUControl = 4'b0000; MemWrite = 1'b1; RegWrite = 1'b0; ALUSrc = 1'b1; ImmSrc = 2'b01; ResultSrc = 2'bxx;
    end
    else begin                                           // anything else: no writes
        ALUControl = 4'b0000; MemWrite = 1'b0; RegWrite = 1'b0; ALUSrc = 1'b0; ImmSrc = 2'b00; ResultSrc = 2'bxx;
    end
end

endmodule
