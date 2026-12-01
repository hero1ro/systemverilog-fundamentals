`timescale 1ns/1ps

module tb;

    logic clk = 0;
    logic reset = 1;

    logic [7:0] a = 0;
    logic [7:0] b = 0;
    logic [7:0] c = 0;

    logic [8:0] comb_result;
    logic [8:0] reg_result;

    // Combinational datapath
    combinational_datapath dut_comb (
        .a(a),
        .b(b),
        .c(c),
        .result(comb_result)
    );

    // Registered datapath
    registered_datapath dut_reg (
        .clk(clk),
        .reset(reset),
        .a(a),
        .b(b),
        .c(c),
        .result(reg_result)
    );

    // Clock period = 10 ns
    always #5 clk = ~clk;

    // Check both datapaths using one test case
    task automatic check_case(
        input logic [7:0] test_a,
        input logic [7:0] test_b,
        input logic [7:0] test_c
    );

        logic [8:0] expected;

        expected = ({1'b0, test_a} + {1'b0, test_b})
                   ^ {1'b0, test_c};

        // Change inputs away from rising clock edge
        @(negedge clk);

        a = test_a;
        b = test_b;
        c = test_c;

        #1;

        // Combinational output should already be correct
        if (comb_result !== expected)
            $fatal(1,
                "Combinational mismatch: expected=%0d got=%0d",
                expected, comb_result);

        // Registered output updates on rising edge
        @(posedge clk);
        #1;

        if (reg_result !== expected)
            $fatal(1,
                "Registered mismatch: expected=%0d got=%0d",
                expected, reg_result);

        $display(
            "PASS: a=%0d b=%0d c=%0d result=%0d",
            test_a, test_b, test_c, expected
        );

    endtask

    initial begin

        // Keep reset asserted through a rising clock edge
        @(posedge clk);
        #1;

        if (reg_result !== 9'd0)
            $fatal(1, "Reset failed");

        @(negedge clk);
        reset = 0;

        // Test 1
        check_case(8'd10, 8'd20, 8'd5);

        // Test 2
        check_case(8'd5, 8'd7, 8'd3);

        // Test 3
        check_case(8'd100, 8'd50, 8'd25);

        // Test 4: maximum 8-bit inputs
        check_case(8'd255, 8'd255, 8'd255);

        // Test 5: zeros
        check_case(8'd0, 8'd0, 8'd0);

        $display("All Day 16 datapath tests passed!");
        $finish;

    end

endmodule
