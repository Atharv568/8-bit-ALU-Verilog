// Code your design here

module alu_8bit (
    input  [7:0] A, B,
    input  [2:0] OP,
    output reg [7:0] Y,
    output reg Carry,
    output Zero,
    output reg Overflow
);

always @(*) begin
    Y = 8'b0;
    Carry = 0;
    Overflow = 0;

    case (OP)
        3'b000: begin
            {Carry, Y} = {1'b0,A} + {1'b0,B};
            Overflow = (~(A[7] ^ B[7])) & (A[7] ^ Y[7]);
        end

        3'b001: begin
            Y = A - B;
            Carry = (A < B);
            Overflow = (A[7] ^ B[7]) & (A[7] ^ Y[7]);
        end

        3'b010: Y = A & B;
        3'b011: Y = A | B;
        3'b100: Y = A ^ B;
        3'b101: Y = ~A;

        3'b110: begin
            {Carry, Y} = {1'b0,A} + 9'd1;
            Overflow = (A == 8'h7F);
        end

        3'b111: begin
            Y = A - 8'd1;
            Carry = (A == 8'd0);
            Overflow = (A == 8'h80);
        end

        default: Y = 8'b0;
    endcase
end

assign Zero = (Y == 8'b0);

endmodule