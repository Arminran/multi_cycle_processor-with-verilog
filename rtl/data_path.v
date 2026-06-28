`timescale 1ns / 1ps

module processor (
    input wire clk,
    input wire rst
);

    // ---- Wires ----
    wire [11:0] pc_current, pc_next;
    wire [18:0] instruction, IR_current;
    wire [7:0] A_current, B_current;
    wire [11:0] ALUout_current;
    wire [7:0] read_data1, read_data2;
    wire [7:0] write_data_to_reg;
    wire [7:0] mem_read_data, mem_write_data;
    wire [7:0] data_addr;

    // Control signals
    wire PCWrite, IRWrite;
    wire [1:0] PCSrc, AluSrcB;
    wire AluSrcA, ZeroOrsA, ZeroOrsB, MemToReg, RegWrite;
    wire MemRead, MemWrite, RRW, Mode12Bit, UpdateFlags;
    wire [2:0] ALUOp;
    wire zero_flag, carry_flag;
    
    // Write enable signals
    wire AWrite, BWrite, ALUoutWrite;

    // ---- Program Counter ----
    pc u_pc (
        .clk        (clk),
        .reset      (rst),
        .pc_write   (PCWrite),
        .pc_next    (pc_next),
        .pc_current (pc_current)
    );

    // ---- Instruction Memory ----
    instruction_memory u_imem (
        .pc         (pc_current),
        .instruction(instruction)
    );

    // ---- Instruction Register ----
    IR u_ir (
        .clk      (clk),
        .reset    (rst),
        .ir_write (IRWrite),
        .IR_next  (instruction),
        .IR_current(IR_current)
    );

    // ---- Register File ----
    wire [2:0] read_reg1 = IR_current[10:8];
    wire [2:0] read_reg2_mux;
    wire [2:0] write_reg = IR_current[13:11];

    multiplexer_2to1_8bit u_rrw_mux (
        .a      (IR_current[7:5]),
        .b      (IR_current[13:11]),
        .select (RRW),
        .result (read_reg2_mux)
    );

    register_file u_regfile (
        .clk       (clk),
        .reset     (rst),
        .reg_write (RegWrite),
        .read_reg1 (read_reg1),
        .read_reg2 (read_reg2_mux),
        .write_reg (write_reg),
        .write_data(write_data_to_reg),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // ---- A and B Registers ----
    A u_A (
        .clk     (clk),
        .reset   (rst),
        .a_write (AWrite),
        .A_next  (read_data1),
        .A_current(A_current)
    );

    B u_B (
        .clk     (clk),
        .reset   (rst),
        .b_write (BWrite),
        .B_next  (read_data2),
        .B_current(B_current)
    );

    // ---- Extenders for A and B ----
    wire [11:0] A_zero, A_sign, B_zero, B_sign;
    zero_extend u_az (.x(A_current), .y(A_zero));
    sign_extend  u_as (.x(A_current), .y(A_sign));
    zero_extend u_bz (.x(B_current), .y(B_zero));
    sign_extend  u_bs (.x(B_current), .y(B_sign));

    wire [11:0] A_mux_out, B_mux_out;
    multiplexer_2to1_12bit u_Amux (
        .a     (A_zero),
        .b     (A_sign),
        .select(ZeroOrsA),
        .result(A_mux_out)
    );
    multiplexer_2to1_12bit u_Bmux (
        .a     (B_zero),
        .b     (B_sign),
        .select(ZeroOrsB),
        .result(B_mux_out)
    );

    // ---- Muxes for ALU inputs ----
    wire [11:0] const_disp = IR_current[7:0];
    wire [11:0] disp_zero, disp_sign;
    zero_extend u_dz (.x(const_disp[7:0]), .y(disp_zero));
    sign_extend  u_ds (.x(const_disp[7:0]), .y(disp_sign));

    wire [11:0] alu_src_a;
    wire [11:0] alu_src_b;

    assign alu_src_a = (AluSrcA == 1'b0) ? pc_current : A_mux_out;

    mux4to1_12bit u_mux_alusrcb (
        .in0(12'd1),
        .in1(B_mux_out),
        .in2(disp_zero),
        .in3(disp_sign),
        .sel(AluSrcB),
        .out(alu_src_b)
    );

    // ---- ALU ----
    wire [11:0] alu_result;
    wire alu_zero, alu_carry;
    alu u_alu (
        .a          (alu_src_a),
        .b          (alu_src_b),
        .carry_in   (carry_flag),   
        .fn         (ALUOp),
        .mode_12bit (Mode12Bit),
        .update_flags(UpdateFlags),
        .result     (alu_result),
        .zero       (alu_zero),
        .carry      (alu_carry)
    );

    // ---- ALUout Register ----
    ALUout u_aluout (
        .clk          (clk),
        .reset        (rst),
        .aluout_write (ALUoutWrite),
        .out_next     (alu_result),
        .out_current  (ALUout_current)
    );

    // ---- Carry and Zero Registers ----
    Carry u_carry (
        .clk    (clk),
        .reset  (rst),
        .C_next (alu_carry),
        .C_current (carry_flag)   
    );

    Zero u_zero (
        .clk    (clk),
        .reset  (rst),
        .Z_next (alu_zero),
        .Z_current (zero_flag)    
    );

    // ---- Data Memory ----
    assign data_addr = ALUout_current[7:0];
    assign mem_write_data = B_current;

    data_memory u_dmem (
        .clk        (clk),
        .mem_write  (MemWrite),
        .mem_read   (MemRead),
        .address    (data_addr),
        .write_data (mem_write_data),
        .read_data  (mem_read_data)
    );

    // ----  MemToReg Mux ----
    wire [7:0] memtoreg_out;
    multiplexer_2to1_8bit u_memtoreg (
        .a     (ALUout_current[7:0]),
        .b     (mem_read_data),
        .select(MemToReg),
        .result(memtoreg_out)
    );
    assign write_data_to_reg = memtoreg_out;

    // ---- PC Source Mux ----
    wire [11:0] pc_next_mux;
    mux3to1_12bit u_pcmux (
        .in0(alu_result),
        .in1(ALUout_current),
        .in2(IR_current[11:0]),
        .sel(PCSrc),
        .out(pc_next_mux)
    );
    assign pc_next = pc_next_mux;

    // ---- Control Unit ----
    control_unit u_ctrl (
        .clk          (clk),
        .reset        (rst),
        .IR           (IR_current),
        .zero_flag    (zero_flag),
        .carry_flag   (carry_flag),
        .PCWrite      (PCWrite),
        .IRWrite      (IRWrite),
        .PCSrc        (PCSrc),
        .AluSrcA      (AluSrcA),
        .ZeroOrsA     (ZeroOrsA),
        .AluSrcB      (AluSrcB),
        .ZeroOrsB     (ZeroOrsB),
        .ALUOp        (ALUOp),
        .Mode12Bit    (Mode12Bit),
        .UpdateFlags  (UpdateFlags),
        .MemRead      (MemRead),
        .MemWrite     (MemWrite),
        .RegWrite     (RegWrite),
        .MemToReg     (MemToReg),
        .RRW          (RRW),
        .AWrite       (AWrite),
        .BWrite       (BWrite),
        .ALUoutWrite  (ALUoutWrite)
    );

endmodule
