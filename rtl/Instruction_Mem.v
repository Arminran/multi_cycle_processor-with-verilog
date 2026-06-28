module instruction_memory(
    input wire [11:0] pc,
    output wire [18:0] instruction
);

    reg [18:0] mem [0:4095];   
    integer i;

    initial begin
        for(i = 0; i < 4096; i = i + 1)
            mem[i] = 19'd0;

        $readmemh("program.hex", mem);
    end

    assign instruction = mem[pc];

endmodule
