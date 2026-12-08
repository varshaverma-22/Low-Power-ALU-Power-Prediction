`timescale 1ns/1ps

module alu_tb;

reg  [7:0] A, B;
reg  [3:0] opcode;
wire [7:0] result;
wire carry_flag, zero_flag, negative_flag, overflow_flag;

integer errors = 0;

alu uut (
    .A(A), .B(B), .opcode(opcode),
    .result(result),
    .carry_flag(carry_flag),
    .zero_flag(zero_flag),
    .negative_flag(negative_flag),
    .overflow_flag(overflow_flag)
);

task check(input [7:0] exp_r, input exp_c, input exp_v, input [8*12:1] name);
begin
    #10;
    if (result === exp_r && carry_flag === exp_c && overflow_flag === exp_v)
        $display("PASS: %0s", name);
    else begin
        $display("FAIL: %0s  got R=%0d C=%b V=%b", name, result, carry_flag, overflow_flag);
        errors = errors + 1;
    end
end
endtask

initial begin
    A = 10;  B = 5;  opcode = 4'b0000; check(15, 0, 0, "ADD");
    A = 255; B = 1;  opcode = 4'b0000; check(0, 1, 0, "ADD carry");
    A = 127; B = 1;  opcode = 4'b0000; check(128, 0, 1, "ADD ovf");
    A = 20;  B = 8;  opcode = 4'b0001; check(12, 0, 0, "SUB");
    A = 0;   B = 1;  opcode = 4'b0001; check(255, 1, 0, "SUB borrow");
    A = 128; B = 1;  opcode = 4'b0001; check(127, 0, 1, "SUB ovf");

    A = 8'b10101010; B = 8'b11001100;
    opcode = 4'b0010; check(8'b10001000, 0, 0, "AND");
    opcode = 4'b0011; check(8'b11101110, 0, 0, "OR");
    opcode = 4'b0100; check(8'b01100110, 0, 0, "XOR");
    opcode = 4'b0101; check(8'b01010101, 0, 0, "NOT");

    A = 8;   opcode = 4'b0110; check(16, 0, 0, "LEFT SHIFT");
    A = 8;   opcode = 4'b0111; check(4,  0, 0, "RIGHT SHIFT");
    A = 25;  opcode = 4'b1000; check(26, 0, 0, "INCREMENT");
    A = 255; opcode = 4'b1000; check(0,  1, 0, "INC wrap");
    A = 25;  opcode = 4'b1001; check(24, 0, 0, "DECREMENT");
    A = 0;   opcode = 4'b1001; check(255, 1, 0, "DEC borrow");

    // zero and negative flags
    A = 5; B = 5; opcode = 4'b0001; #10;
    if (zero_flag !== 1 || negative_flag !== 0) begin
        $display("FAIL: zero flag"); errors = errors + 1; end
    else $display("PASS: zero flag");
    A = 0; B = 1; opcode = 4'b0001; #10;
    if (negative_flag !== 1) begin
        $display("FAIL: negative flag"); errors = errors + 1; end
    else $display("PASS: negative flag");

    $display("-----------------------------");
    if (errors == 0) $display("ALL ALU TESTS PASSED");
    else             $display("%0d ALU TESTS FAILED", errors);
    $display("-----------------------------");
    $finish;
end

endmodule