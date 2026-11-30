`timescale 1ns/1ps
//============================================================
// TESTBENCH : 32x32 Vedic multiplier using MCSA (clocked)
// Latency = 2 clock cycles (input register + output register)
//============================================================
module mcsl_tb;

    reg         clk = 0, rst_n = 0;
    reg  [31:0] a, b;
    wire [63:0] product;
    integer     i, errors = 0;

    vedic_32x32_mcsa DUT (.clk(clk), .rst_n(rst_n), .a(a), .b(b), .product(product));

    always #5 clk = ~clk;                       // 10 ns clock

    task test(input [31:0] x, y);
        begin
            a = x;  b = y;
            repeat (2) @(posedge clk);
            #1;
            if (product === x * y)
                $display("PASS : A = %0d  B = %0d  Product = %0d", x, y, product);
            else begin
                errors = errors + 1;
                $display("FAIL : A = %0d  B = %0d  Product = %0d  (expected %0d)", x, y, product, x * y);
            end
        end
    endtask

    initial begin
        a = 0;  b = 0;
        repeat (2) @(posedge clk);
        rst_n = 1;

        // directed tests
        test(8, 8);               test(10, 20);            test(25, 12);
        test(45, 25);             test(100, 50);           test(255, 255);
        test(1000, 2000);         test(5000, 2500);        test(65535, 65535);
        test(100000, 200000);     test(1000000, 2000000);
        test(32'hFFFFFFFF, 1);    test(32'hFFFFFFFF, 32'hFFFFFFFF);
        test(0, 32'hFFFFFFFF);    test(32'h80000000, 32'h80000000);

        // random tests (not printed, only counted)
        for (i = 0; i < 500; i = i + 1) begin
            a = $random;  b = $random;
            repeat (2) @(posedge clk);
            #1;
            if (product !== a * b) begin
                errors = errors + 1;
                $display("FAIL : A = %0d  B = %0d  Product = %0d  (expected %0d)", a, b, product, a * b);
            end
        end

        if (errors == 0) $display("ALL TESTS PASSED (15 directed + 500 random)");
        else             $display("TEST FAILED : %0d errors", errors);
        $finish;
    end

endmodule
