`timescale 1ns / 1ps

module tb_processor;
    reg clk, rst;
    processor uut (.clk(clk), .rst(rst));

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        #15 rst = 0;
        #300 $finish;
    end

    
    always @(negedge clk) begin
        if (!rst) begin
            $display("PC=%h | IR=%h | State=%d | r1=%h r2=%h r3=%h r4=%h r6=%h | carry=%h zero=%h | Mem[0]=%h Mem[1]=%h Mem[2]=%h",
                     uut.pc_current, uut.IR_current, uut.u_ctrl.state,
                     uut.u_regfile.regs[1], uut.u_regfile.regs[2],
                     uut.u_regfile.regs[3],uut.u_regfile.regs[4], uut.u_regfile.regs[6] , uut.carry_flag , uut.zero_flag , uut.u_dmem.memory[0], uut.u_dmem.memory[1], uut.u_dmem.memory[2]);
        end
    end

    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_processor);
    end
endmodule