`timescale 1ns/1ps

module power_tb;

reg clk = 0;
reg rst = 1;
reg enable = 0;
reg [7:0] A = 0, B = 0;
reg [3:0] opcode = 0;

wire [7:0] result;
wire carry_flag, zero_flag, negative_flag, overflow_flag;

reg [20:0] mem [0:999];
integer i;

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

initial begin
    $readmemh("C:/Users/varsh/alu_power_project1/current.mem", mem);
    if (^mem[0] === 1'bx)
        $display("ERROR: current.mem was not loaded");

    repeat (2) @(posedge clk);
    @(negedge clk);
    rst = 0;

    for (i = 0; i < 1000; i = i + 1) begin
        @(negedge clk);
        {enable, opcode, A, B} = mem[i];
    end

    @(negedge clk);
    $finish;
end

endmodule