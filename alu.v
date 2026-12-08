`timescale 1ns/1ps

module alu (
    input  [7:0] A,
    input  [7:0] B,
    input  [3:0] opcode,
    output reg [7:0] result,
    output reg carry_flag,
    output reg zero_flag,
    output reg negative_flag,
    output reg overflow_flag
);

reg [8:0] temp;

always @(*) begin
    temp          = 9'b0;
    result        = 8'b0;
    carry_flag    = 1'b0;
    overflow_flag = 1'b0;

    case (opcode)
        4'b0000: begin  // ADD
            temp = {1'b0, A} + {1'b0, B};
            result = temp[7:0];
            carry_flag = temp[8];
            overflow_flag = (~(A[7] ^ B[7])) & (A[7] ^ result[7]);
        end
        4'b0001: begin  // SUB (carry_flag = borrow)
            temp = {1'b0, A} - {1'b0, B};
            result = temp[7:0];
            carry_flag = temp[8];
            overflow_flag = (A[7] ^ B[7]) & (A[7] ^ result[7]);
        end
        4'b0010: result = A & B;          // AND
        4'b0011: result = A | B;          // OR
        4'b0100: result = A ^ B;          // XOR
        4'b0101: result = ~A;             // NOT
        4'b0110: begin                    // LEFT SHIFT
            result = {A[6:0], 1'b0};
            carry_flag = A[7];
        end
        4'b0111: begin                    // RIGHT SHIFT
            result = {1'b0, A[7:1]};
            carry_flag = A[0];
        end
        4'b1000: begin                    // INCREMENT
            temp = {1'b0, A} + 9'd1;
            result = temp[7:0];
            carry_flag = temp[8];
            overflow_flag = (~A[7]) & result[7];
        end
        4'b1001: begin                    // DECREMENT
            temp = {1'b0, A} - 9'd1;
            result = temp[7:0];
            carry_flag = temp[8];
            overflow_flag = A[7] & (~result[7]);
        end
        default: result = 8'b0;
    endcase

    zero_flag     = (result == 8'b0);
    negative_flag = result[7];
end

endmodule