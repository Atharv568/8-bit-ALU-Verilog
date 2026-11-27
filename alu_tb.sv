// Code your testbench here
// or browse Examples

`timescale 1ns/1ps

module alu_tb;

reg [7:0] A, B;
reg [2:0] OP;

wire [7:0] Y;
wire Carry, Zero, Overflow;

integer passed = 0;
integer failed = 0;

alu_8bit dut (
    .A(A),
    .B(B),
    .OP(OP),
    .Y(Y),
    .Carry(Carry),
    .Zero(Zero),
    .Overflow(Overflow)
);

task check;
    input [7:0] a, b;
    input [2:0] op;
    input [7:0] expected;
    input c, z, v;

    begin
        A = a;
        B = b;
        OP = op;
        #10;

        if ({Y, Carry, Zero, Overflow} ===
            {expected, c, z, v}) begin
            passed = passed + 1;
            $display("PASS: OP=%b A=%d B=%d Y=%d",
                     OP, A, B, Y);
        end else begin
            failed = failed + 1;
            $display("FAIL: OP=%b A=%d B=%d Y=%d",
                     OP, A, B, Y);
        end
    end
endtask

initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, alu_tb);

    // Arithmetic operations
    check(10, 5, 0, 15, 0, 0, 0);
    check(10, 5, 1, 5, 0, 0, 0);

    // Logical operations
    check(10, 5, 2, 0, 0, 1, 0);
    check(10, 5, 3, 15, 0, 0, 0);
    check(10, 5, 4, 15, 0, 0, 0);
    check(10, 0, 5, 245, 0, 0, 0);

    // Increment and decrement
    check(10, 0, 6, 11, 0, 0, 0);
    check(10, 0, 7, 9, 0, 0, 0);

    // Boundary conditions
    check(255, 1, 0, 0, 1, 1, 0);
    check(127, 1, 0, 128, 0, 0, 1);
    check(0, 1, 1, 255, 1, 0, 0);
    check(128, 1, 1, 127, 0, 0, 1);
    check(255, 0, 6, 0, 1, 1, 0);
    check(0, 0, 7, 255, 1, 0, 0);
    check(127, 0, 6, 128, 0, 0, 1);
    check(128, 0, 7, 127, 0, 0, 1);

    $display("-----------------------");
    $display("Tests Passed: %0d", passed);
    $display("Tests Failed: %0d", failed);
    $display("-----------------------");

    if (failed != 0)
        $fatal(1, "Verification failed");

    $finish;
end

endmodule

