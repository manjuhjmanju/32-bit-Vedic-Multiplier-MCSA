`timescale 1ns/1ns
//============================================================
// 32-BIT VEDIC MULTIPLIER USING MCSA  (45 nm, GPDK045)
// Method: split into groups -> Urdhva partial products P00,P01,P02
//         -> shift (group number sum x group size) -> add with MCSA
//============================================================

//------------------------------------------------------------
// MCSA : N-bit Modified Carry Select Adder
// every 4-bit group = RCA (cin=0) + BEC (RCA+1) + MUX (select = previous carry)
//------------------------------------------------------------
module mcsa #(parameter N = 8) (
    input      [N-1:0] a, b,
    output reg [N-1:0] sum,
    output reg         cout
);
    integer i;
    reg       c;
    reg [4:0] r;

    // BEC : binary to excess-1 converter (x + 1)
    function [4:0] bec(input [4:0] x);
        integer k;
        reg t;
        begin
            t = 1'b1;
            for (k = 0; k < 5; k = k + 1) begin
                bec[k] = x[k] ^ t;
                t      = t & x[k];
            end
        end
    endfunction

    always @(*) begin
        c = 1'b0;
        for (i = 0; i < N; i = i + 4) begin
            r = a[i +: 4] + b[i +: 4];                 // RCA
            {c, sum[i +: 4]} = c ? bec(r) : r;         // BEC + MUX
        end
        cout = c;
    end
endmodule

//------------------------------------------------------------
// 4x4 Urdhva Tiryakbhyam (vertical and crosswise, column by column)
//------------------------------------------------------------
module urdhva4 (
    input      [3:0] a, b,
    output reg [7:0] p
);
    integer i, k;
    reg [3:0] t;
    reg [2:0] c;

    always @(*) begin
        c = 3'd0;
        for (k = 0; k < 7; k = k + 1) begin
            t = c;
            for (i = 0; i < 4; i = i + 1)
                if (k - i >= 0 && k - i < 4) t = t + (a[i] & b[k-i]);
            p[k] = t[0];
            c    = t >> 1;
        end
        p[7] = c[0];
    end
endmodule

//------------------------------------------------------------
// combine : P = P00 + (P01a+P01b)<<H + P02<<W   (W = operand width, H = W/2)
// P00 and P02 do not overlap, so only the cross term P01 needs adding.
//------------------------------------------------------------
module combine #(parameter W = 8) (
    input  [W-1:0]   p00, p01a, p01b, p02,
    output [2*W-1:0] p
);
    localparam H = W / 2;
    wire [W-1:0]   cs;
    wire [3*H-1:0] u;
    wire           cx, co;

    mcsa #(W)   m1 (.a(p01a), .b(p01b), .sum(cs), .cout(cx));          // P01 = cross sum
    mcsa #(3*H) m2 (.a({p02, p00[W-1:H]}), .b({{(H-1){1'b0}}, cx, cs}),
                    .sum(u), .cout(co));                               // add P01 shifted by H
    assign p = {u, p00[H-1:0]};
endmodule

//------------------------------------------------------------
// 8x8, 16x16, 32x32 levels (same method at every level)
//------------------------------------------------------------
module vedic8 (input [7:0] a, b, output [15:0] p);
    wire [7:0] p00, p01a, p01b, p02;
    urdhva4 u0 (a[3:0], b[3:0], p00);
    urdhva4 u1 (a[7:4], b[3:0], p01a);
    urdhva4 u2 (a[3:0], b[7:4], p01b);
    urdhva4 u3 (a[7:4], b[7:4], p02);
    combine #(8) c (p00, p01a, p01b, p02, p);
endmodule

module vedic16 (input [15:0] a, b, output [31:0] p);
    wire [15:0] p00, p01a, p01b, p02;
    vedic8 u0 (a[7:0],  b[7:0],  p00);
    vedic8 u1 (a[15:8], b[7:0],  p01a);
    vedic8 u2 (a[7:0],  b[15:8], p01b);
    vedic8 u3 (a[15:8], b[15:8], p02);
    combine #(16) c (p00, p01a, p01b, p02, p);
endmodule

module vedic32 (input [31:0] a, b, output [63:0] p);
    wire [31:0] p00, p01a, p01b, p02;
    vedic16 u0 (a[15:0],  b[15:0],  p00);
    vedic16 u1 (a[31:16], b[15:0],  p01a);
    vedic16 u2 (a[15:0],  b[31:16], p01b);
    vedic16 u3 (a[31:16], b[31:16], p02);
    combine #(32) c (p00, p01a, p01b, p02, p);
endmodule

//------------------------------------------------------------
// TOP : clocked wrapper (input registers + output register)
//------------------------------------------------------------
module vedic_32x32_mcsa (
    input             clk, rst_n,
    input      [31:0] a, b,
    output reg [63:0] product
);
    reg  [31:0] ra, rb;
    wire [63:0] p;

    vedic32 core (ra, rb, p);

    always @(posedge clk) begin
        if (!rst_n) begin
            ra <= 32'd0;  rb <= 32'd0;  product <= 64'd0;
        end else begin
            ra <= a;      rb <= b;      product <= p;
        end
    end
endmodule
