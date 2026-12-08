`timescale 1ns/1ps

module alu_8bit_lp (
    input clk,
    input rst,
    input enable,
    input  [7:0] A,
    input  [7:0] B,
    input  [3:0] opcode,
    output reg [7:0] result,
    output reg carry_flag,
    output reg zero_flag,
    output reg negative_flag,
    output reg overflow_flag
);

// Operand isolation: inputs forced to 0 when disabled
wire [7:0] A_iso      = A      & {8{enable}};
wire [7:0] B_iso      = B      & {8{enable}};
wire [3:0] opcode_iso = opcode & {4{enable}};

wire [7:0] result_c;
wire carry_c, zero_c, negative_c, overflow_c;

alu core (
    .A(A_iso), .B(B_iso), .opcode(opcode_iso),
    .result(result_c),
    .carry_flag(carry_c),
    .zero_flag(zero_c),
    .negative_flag(negative_c),
    .overflow_flag(overflow_c)
);

// Registered outputs, updated only when enabled
always @(posedge clk) begin
    if (rst) begin
        result        <= 8'b0;
        carry_flag    <= 1'b0;
        zero_flag     <= 1'b0;
        negative_flag <= 1'b0;
        overflow_flag <= 1'b0;
    end
    else if (enable) begin
        result        <= result_c;
        carry_flag    <= carry_c;
        zero_flag     <= zero_c;
        negative_flag <= negative_c;
        overflow_flag <= overflow_c;
    end
end

endmodule