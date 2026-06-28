`timescale 1ns / 1ps

module tb_control_unit;

    
    reg clk;
    reg reset;
    reg [18:0] IR;
    reg zero_flag;
    reg carry_flag;

    
    wire PCWrite, IRWrite;
    wire [1:0] PCSrc;
    wire AluSrcA, ZeroOrsA;
    wire [1:0] AluSrcB;
    wire ZeroOrsB;
    wire [2:0] ALUOp;
    wire Mode12Bit, UpdateFlags;
    wire MemRead, MemWrite, RegWrite, MemToReg, RRW;

    
    control_unit uut (
        .clk(clk), .reset(reset), .IR(IR),
        .zero_flag(zero_flag), .carry_flag(carry_flag),
        .PCWrite(PCWrite), .IRWrite(IRWrite), .PCSrc(PCSrc),
        .AluSrcA(AluSrcA), .ZeroOrsA(ZeroOrsA), .AluSrcB(AluSrcB), .ZeroOrsB(ZeroOrsB),
        .ALUOp(ALUOp), .Mode12Bit(Mode12Bit), .UpdateFlags(UpdateFlags),
        .MemRead(MemRead), .MemWrite(MemWrite),
        .RegWrite(RegWrite), .MemToReg(MemToReg),
        .RRW(RRW)
    );

    
    always #5 clk = ~clk;  // 10ns period

    
    task display_state;
        input [7:0] state_name;
        begin
            #1;  
            $display("----------------------------------------");
            $display("State: %s  (Code=%d)", state_name, uut.state);
            $display("PCWrite=%b, IRWrite=%b, PCSrc=%b", PCWrite, IRWrite, PCSrc);
            $display("AluSrcA=%b, ZeroOrsA=%b, AluSrcB=%b, ZeroOrsB=%b", 
                     AluSrcA, ZeroOrsA, AluSrcB, ZeroOrsB);
            $display("ALUOp=%b, Mode12Bit=%b, UpdateFlags=%b", ALUOp, Mode12Bit, UpdateFlags);
            $display("MemRead=%b, MemWrite=%b, RegWrite=%b, MemToReg=%b, RRW=%b", 
                     MemRead, MemWrite, RegWrite, MemToReg, RRW);
        end
    endtask

    
    initial begin
        $display("\n");
        $display("============================================================");
        $display("         COMPLETE CONTROL UNIT TEST (Multi-Cycle FSM)");
        $display("============================================================");
        $display("");

        
        clk = 0;
        reset = 1;
        IR = 19'b0;
        zero_flag = 0;
        carry_flag = 0;
        
        #10;         
        reset = 0;    
        #1;           
        
        
        display_state("S1_FETCH (Initial)");


        $display("\n>>>> TEST 1: ALU Reg-Reg (ADD) <<<<");
        IR = 19'b00_000_001_010_011_00000; 

        @(posedge clk); display_state("S2_DECODE");
        @(posedge clk); display_state("S3_EXEC (ALU RR)");
        @(posedge clk); display_state("S4_MEMWB (Write Back)");
        @(posedge clk); display_state("S1_FETCH (Next)");


        $display("\n>>>> TEST 2: ALU Reg-Immed (ADDI) <<<<");
        IR = 19'b01_000_001_010_00000101; 

        @(posedge clk); display_state("S2_DECODE");
        @(posedge clk); display_state("S3_EXEC (ALU RI)");
        @(posedge clk); display_state("S4_MEMWB (Write Back)");
        @(posedge clk); display_state("S1_FETCH (Next)");


        $display("\n>>>> TEST 3: LDM <<<<");
        IR = 19'b100_01_001_010_00000000; 

        @(posedge clk); display_state("S2_DECODE");
        @(posedge clk); display_state("S3_EXEC (Addr Calc)");
        @(posedge clk); display_state("S4_MEMWB (LDM: Read & Write)");
        @(posedge clk); display_state("S1_FETCH (Next)");


        $display("\n>>>> TEST 4: STM <<<<");
        IR = 19'b100_10_001_010_00000000; 

        @(posedge clk); display_state("S2_DECODE");
        @(posedge clk); display_state("S3_EXEC (Addr Calc)");
        @(posedge clk); display_state("S4_MEMWB (STM: Write)");
        @(posedge clk); display_state("S1_FETCH (Next)");

        $display("\n>>>> TEST 5: BZ (Taken - zero_flag=1) <<<<");
        IR = 19'b101_00_000000_00000100; 
        zero_flag = 1;  

        @(posedge clk); display_state("S2_DECODE (Calc Target)");
        @(posedge clk); display_state("S3_EXEC (Branch Taken -> PCSrc=00)");
        @(posedge clk); display_state("S1_FETCH (Next)");

        $display("\n>>>> TEST 6: BZ (Not Taken - zero_flag=0) <<<<");
        IR = 19'b101_00_000000_00000100; // BZ +4
        zero_flag = 0;  // ??? ??? ?????? ????

        @(posedge clk); display_state("S2_DECODE (Calc Target)");
        @(posedge clk); display_state("S3_EXEC (Not Taken -> PCSrc=01)");
        @(posedge clk); display_state("S1_FETCH (Next)");

        $display("\n>>>> TEST 7: Jump (JMP) <<<<");
        IR = 19'b11100_00_000000001010; 

        @(posedge clk); display_state("S2_DECODE (Jump -> PCSrc=10)");
        @(posedge clk); display_state("S4_MEMWB (After Jump)");
        @(posedge clk); display_state("S1_FETCH (Next)");


        $display("\n");
        $display("============================================================");
        $display("                 ALL TESTS COMPLETED SUCCESSFULLY");
        $display("============================================================");
        $display("Note: Check that signals match the FSM specifications.");
        $display("      - S1_FETCH: PCWrite=1, IRWrite=1, Mode12Bit=1");
        $display("      - S2_DECODE: For ALU/MEM/Br -> AluSrcB=11 (PC+1+disp)");
        $display("      - S3_EXEC (ALU): AluSrcA=1, UpdateFlags=1");
        $display("      - S4_MEMWB (ALU): RegWrite=1, MemToReg=0");
        $display("============================================================");
        
        $finish;
    end

endmodule
