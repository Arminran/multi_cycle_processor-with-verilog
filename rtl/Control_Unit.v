module control_unit(
    input wire clk,
    input wire reset,
    input wire [18:0] IR,
    input wire zero_flag,
    input wire carry_flag,
    
    output reg PCWrite,
    output reg IRWrite,
    output reg [1:0] PCSrc,
    output reg AluSrcA,
    output reg ZeroOrsA,
    output reg [1:0] AluSrcB,
    output reg ZeroOrsB,
    output reg [2:0] ALUOp,
    output reg Mode12Bit,
    output reg UpdateFlags,
    output reg MemRead,
    output reg MemWrite,
    output reg RegWrite,
    output reg MemToReg,
    output reg RRW,
    
    output reg AWrite,
    output reg BWrite,
    output reg ALUoutWrite
);

    reg [1:0] state, next_state;
    parameter S1_FETCH = 2'b00,
              S2_DECODE = 2'b01,
              S3_EXEC   = 2'b10,
              S4_MEMWB  = 2'b11;

    // ---- Next State Logic ----
    always @(*) begin
        next_state = state;
        case (state)
            S1_FETCH: next_state = S2_DECODE;
            S2_DECODE: begin
                if (IR[18:14] == 5'b11100)      // Jump
                    next_state = S1_FETCH ;
                else
                    next_state = S3_EXEC;
            end
            S3_EXEC: begin
                if (IR[18:17] == 2'b00 || IR[18:17] == 2'b01)  // ALU
                    next_state = S4_MEMWB;
                else if (IR[18:16] == 3'b100)   // Memory
                    next_state = S4_MEMWB;
                else if (IR[18:16] == 3'b101)   // Branch
                    next_state = S1_FETCH;
                else
                    next_state = S1_FETCH;
            end
            S4_MEMWB: next_state = S1_FETCH;
            default: next_state = S1_FETCH;
        endcase
    end

    // ---- State Register ----
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= S1_FETCH;
        else
            state <= next_state;
    end

    // ---- Output Logic ----
    always @(*) begin
        // Default values (all zero)
        PCWrite = 1'b0; IRWrite = 1'b0; PCSrc = 2'b00;
        AluSrcA = 1'b0; ZeroOrsA = 1'b0; AluSrcB = 2'b00; ZeroOrsB = 1'b0;
        ALUOp = 3'b000; Mode12Bit = 1'b0; UpdateFlags = 1'b0;
        MemRead = 1'b0; MemWrite = 1'b0; RegWrite = 1'b0; MemToReg = 1'b0;
        RRW = 1'b0;
        AWrite = 1'b0; BWrite = 1'b0; ALUoutWrite = 1'b0;

        case (state)
            
            // S1: FETCH 
            S1_FETCH: begin
                PCWrite = 1'b1;          
                IRWrite = 1'b1;          
                PCSrc = 2'b00;           
                AluSrcA = 1'b0;          
                AluSrcB = 2'b00;         
                ALUOp = 3'b000;          
                Mode12Bit = 1'b1;        
                UpdateFlags = 1'b0;
                ALUoutWrite = 1'b1;      
            end

            
            // S2: DECODE
            
            S2_DECODE: begin
                if (IR[18:14] == 5'b11100) begin // Jump
                    PCSrc = 2'b10;
		    PCWrite = 1'b1;
       		    
                end else begin                  
                    PCWrite = 1'b0;
                    AWrite = 1'b1;
                    BWrite = 1'b1;
                    AluSrcA = 1'b0;      
                    AluSrcB = 2'b11;     
                    ALUOp = 3'b000;
                    Mode12Bit = 1'b1;
                    UpdateFlags = 1'b0;
                    ALUoutWrite = 1'b1;  
                end
            end

            
            // S3: EXECUTE
            
            S3_EXEC: begin
                // ---- ALU Reg-Reg ----
                if (IR[18:17] == 2'b00) begin
                    AluSrcA = 1'b1;          
                    ZeroOrsA = 1'b0;
                    AluSrcB = 2'b01;         
                    ZeroOrsB = 1'b0;
                    ALUOp = IR[16:14];       
                    Mode12Bit = 1'b0;
                    UpdateFlags = 1'b1;      
                    RRW = 1'b0;
                    ALUoutWrite = 1'b1;      
                end

                // ---- ALU Reg-Immed ----
                else if (IR[18:17] == 2'b01) begin
                    AluSrcA = 1'b1;
                    ZeroOrsA = 1'b0;
                    if (IR[16:14] == 3'b000 || IR[16:14] == 3'b001 ||
                        IR[16:14] == 3'b010 || IR[16:14] == 3'b011) begin
                        AluSrcB = 2'b11;     
                    end else begin
                        AluSrcB = 2'b10;     
                    end
                    ALUOp = IR[16:14];
                    Mode12Bit = 1'b0;
                    UpdateFlags = 1'b1;
                    ALUoutWrite = 1'b1;
                end

                // ---- Memory Reference ----
                else if (IR[18:16] == 3'b100) begin
                    AluSrcA = 1'b1;          
                    ZeroOrsA = 1'b0;
                    AluSrcB = 2'b11;         
                    ALUOp = 3'b000;          
                    Mode12Bit = 1'b1;        
                    UpdateFlags = 1'b0;
                    RRW = 1'b1;             
                    ALUoutWrite = 1'b1;
                    BWrite = 1'b1;
                end

                // ---- Branch ----
                else if (IR[18:16] == 3'b101) begin
                    
                    case (IR[15:14])
                        2'b00: PCSrc = zero_flag ? 2'b00 : 2'b01; // BZ
                        2'b01: PCSrc = zero_flag ? 2'b01 : 2'b00; // BNZ
                        2'b10: PCSrc = carry_flag ? 2'b00 : 2'b01; // BC
                        2'b11: PCSrc = carry_flag ? 2'b01 : 2'b00; // BNC
                        default: PCSrc = 2'b00;
                    endcase
                    PCWrite = 1'b1;          
                    
                end
            end

            
            // S4: MEMORY / WRITEBACK
            
            S4_MEMWB: begin
                // ---- ALU instructions ----
                if (IR[18:17] == 2'b00 || IR[18:17] == 2'b01) begin
                    RegWrite = 1'b1;
                    MemToReg = 1'b0;      
                end

                // ---- Memory instructions ----
                else if (IR[18:16] == 3'b100) begin
                    case (IR[15:14])
                        2'b01: begin      // LDM
                            MemRead = 1'b1;
                            RegWrite = 1'b1;
                            MemToReg = 1'b1; 
                        end
                        2'b10: begin      // STM
                            MemWrite = 1'b1;
                        end
                        default: ;
                    endcase
                end
                
            end
        endcase
    end

endmodule