`timescale 1ns/1ps

module alu_8bit_lp_tb;

reg clk = 0;
reg rst, enable;
reg [7:0] A, B;
reg [3:0] opcode;

wire [7:0] result;
wire carry_flag, zero_flag, negative_flag, overflow_flag;

integer errors = 0;

alu_8bit_lp uut (
    .clk(clk), .rst(rst), .enable(enable),
    .A(A), .B(B), .opcode(opcode),
    .result(result),
    .carry_flag(carry_flag),
    .zero_flag(zero_flag),
    .negative_flag(negative_flag),
    .overflow_flag(overflow_flag)
);

always #5 clk = ~clk;

// apply inputs at negedge, check result just after next posedge
task run(input [3:0] op, input [7:0] a, input [7:0] b,
         input [7:0] expected, input [8*12:1] name);
begin
    @(negedge clk);
    A = a; B = b; opcode = op;
    @(posedge clk); #1;
    if (result === expected) $display("PASS: %0s", name);
    else begin
        $display("FAIL: %0s  got %0d expected %0d", name, result, expected);
        errors = errors + 1;
    end
end
endtask

initial begin
    rst = 1; enable = 0; A = 0; B = 0; opcode = 0;

    // Reset test
    repeat (2) @(posedge clk);
    #1;
    if (result === 0) $display("PASS: reset");
    else begin $display("FAIL: reset"); errors = errors + 1; end

    @(negedge clk);
    rst = 0; enable = 1;

    run(4'b0000, 10, 5, 15, "ADD");
    run(4'b0001, 20, 8, 12, "SUB");
    run(4'b0010, 8'b10101010, 8'b11001100, 8'b10001000, "AND");
    run(4'b0011, 8'b10101010, 8'b11001100, 8'b11101110, "OR");
    run(4'b0100, 8'b10101010, 8'b11001100, 8'b01100110, "XOR");
    run(4'b0101, 8'b10101010, 0, 8'b01010101, "NOT");
    run(4'b0110, 8, 0, 16, "LEFT SHIFT");
    run(4'b0111, 8, 0, 4,  "RIGHT SHIFT");
    run(4'b1000, 25, 0, 26, "INCREMENT");
    run(4'b1001, 25, 0, 24, "DECREMENT");

    // Output retention + operand isolation when enable = 0
    @(negedge clk);
    enable = 0; A = 100; B = 50; opcode = 4'b0000;
    @(posedge clk); #1;
    if (result === 24) $display("PASS: output retention");
    else begin $display("FAIL: output retention"); errors = errors + 1; end

    if (uut.A_iso === 0 && uut.B_iso === 0 && uut.opcode_iso === 0)
        $display("PASS: operand isolation");
    else begin $display("FAIL: operand isolation"); errors = errors + 1; end

    $display("-----------------------------");
    if (errors == 0) $display("ALL LOW-POWER ALU TESTS PASSED");
    else             $display("%0d LOW-POWER ALU TESTS FAILED", errors);
    $display("-----------------------------");
    $finish;
end

endmodule