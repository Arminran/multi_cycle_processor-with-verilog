`timescale 1ns / 1ps

module tb_all_multiplexers;


    reg [11:0] mux3_in0, mux3_in1, mux3_in2;
    reg [1:0]  mux3_sel;
    wire [11:0] mux3_out;
    

    reg [7:0] mux2_8_a, mux2_8_b;
    reg       mux2_8_sel;
    wire [7:0] mux2_8_out;
    

    reg [11:0] mux4_in0, mux4_in1, mux4_in2, mux4_in3;
    reg [1:0]  mux4_sel;
    wire [11:0] mux4_out;
    

    reg [11:0] mux2_12_a, mux2_12_b;
    reg        mux2_12_sel;
    wire [11:0] mux2_12_out;
    

    
    // 1. mux3to1_12bit
    mux3to1_12bit u_mux3 (
        .in0 (mux3_in0),
        .in1 (mux3_in1),
        .in2 (mux3_in2),
        .sel (mux3_sel),
        .out (mux3_out)
    );
    
    // 2. multiplexer_2to1_8bit
    multiplexer_2to1_8bit u_mux2_8 (
        .a      (mux2_8_a),
        .b      (mux2_8_b),
        .select (mux2_8_sel),
        .result (mux2_8_out)
    );
    
    // 3. mux4to1_12bit
    mux4to1_12bit u_mux4 (
        .in0 (mux4_in0),
        .in1 (mux4_in1),
        .in2 (mux4_in2),
        .in3 (mux4_in3),
        .sel (mux4_sel),
        .out (mux4_out)
    );
    
    // 4. multiplexer_2to1_12bit
    multiplexer_2to1_12bit u_mux2_12 (
        .a      (mux2_12_a),
        .b      (mux2_12_b),
        .select (mux2_12_sel),
        .result (mux2_12_out)
    );
    

    initial begin

        mux3_in0 = 12'hAAA;
        mux3_in1 = 12'h555;
        mux3_in2 = 12'hFFF;
        mux3_sel = 2'b01;  // select in1
        #10;
        

        mux2_8_a = 8'hAA;
        mux2_8_b = 8'h55;
        mux2_8_sel = 1'b1;  // select b
        #10;
        

        mux4_in0 = 12'h111;
        mux4_in1 = 12'h222;
        mux4_in2 = 12'h333;
        mux4_in3 = 12'h444;
        mux4_sel = 2'b10;  // select in2
        #10;
        

        mux2_12_a = 12'hAAA;
        mux2_12_b = 12'h555;
        mux2_12_sel = 1'b0;  // select a
        #10;
        
        $finish;
    end

endmodule