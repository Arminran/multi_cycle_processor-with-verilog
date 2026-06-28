module alu (
    input [11:0] a,
    input [11:0] b,
    input carry_in,
    input [2:0] fn,
    input mode_12bit,
    input update_flags,
    output reg [11:0] result,
    output reg zero,
    output reg carry
);

    reg [8:0] result_8bit;
    reg [12:0] result_12bit;
    reg [8:0] a_8bit, b_8bit;

    always @(*) begin
        result = 12'b0;
        a_8bit = {1'b0, a[7:0]};
        b_8bit = {1'b0, b[7:0]};

        if (mode_12bit) begin
            result_12bit = {1'b0, a} + {1'b0, b};
            result = result_12bit[11:0];
        end else begin
            case (fn)
                3'b000: begin // ADD
                    result_8bit = a_8bit + b_8bit;
                    result = {4'b0, result_8bit[7:0]};
                    if (update_flags) begin
                        carry = result_8bit[8];
                        zero  = (result_8bit[7:0] == 8'b0);
                    end
                end
                
                3'b001: begin // ADC
                    result_8bit = a_8bit + b_8bit + carry_in;
                    result = {4'b0, result_8bit[7:0]};
                    if (update_flags) begin
                        carry = result_8bit[8];
                        zero  = (result_8bit[7:0] == 8'b0);
                    end
                end
                
                3'b010: begin // SUB (?? ???? ??)
                    // a - b = a + (~b) + 1
                    result_8bit = a_8bit + (~b_8bit) + 1'b1;
                    result = {4'b0, result_8bit[7:0]};
                    if (update_flags) begin
                        carry = (a_8bit < b_8bit) ? 1'b1 : 1'b0;
                        zero  = (result_8bit[7:0] == 8'b0);
                    end
                end
                
                3'b011: begin // SUBC 
                    // a - b - carry_in = a + (~b) + 1 - carry_in
                    result_8bit = a_8bit + (~b_8bit) + 1'b1 - carry_in;
                    result = {4'b0, result_8bit[7:0]};
                    if (update_flags) begin
                        carry = (a_8bit < (b_8bit + carry_in)) ? 1'b1 : 1'b0;
                        zero  = (result_8bit[7:0] == 8'b0);
                    end
                end
                
                3'b100: begin // AND
                    result_8bit = {1'b0, a[7:0] & b[7:0]};
                    result = {4'b0, result_8bit[7:0]};
                    if (update_flags) begin
                        carry = 1'b0;
                        zero  = (result_8bit[7:0] == 8'b0);
                    end
                end
                
                3'b101: begin // OR
                    result_8bit = {1'b0, a[7:0] | b[7:0]};
                    result = {4'b0, result_8bit[7:0]};
                    if (update_flags) begin
                        carry = 1'b0;
                        zero  = (result_8bit[7:0] == 8'b0);
                    end
                end
                
                3'b110: begin // XOR
                    result_8bit = {1'b0, a[7:0] ^ b[7:0]};
                    result = {4'b0, result_8bit[7:0]};
                    if (update_flags) begin
                        carry = 1'b0;
                        zero  = (result_8bit[7:0] == 8'b0);
                    end
                end
                
                default: begin
                    result_8bit = 9'b0;
                    result = 12'b0;
                    if (update_flags) begin
                        carry = 1'b0;
                        zero  = 1'b0;
                    end
                end
            endcase
        end
    end

endmodule
