
`timescale 1ns/1ps

module tb;

    logic clk = 0;
    logic reset = 1;

    logic [7:0] in_data = 0;
    logic in_valid = 0;
    logic in_ready;

    logic [7:0] out_data;
    logic out_valid;
    logic out_ready = 0;

    handshake_buffer #(.WIDTH(8)) dut (
        .clk(clk),
        .reset(reset),
        .in_data(in_data),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(out_data),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );

    always #5 clk = ~clk;

    task automatic step(
        input logic v,
        input logic [7:0] d,
        input logic r,
        input logic expected_ready,
        input logic expected_valid,
        input logic [7:0] expected_data,
        input logic next_valid,
        input logic [7:0] next_data
    );
        @(negedge clk);

        in_valid  = v;
        in_data   = d;
        out_ready = r;

        #1;

        // Check signals BEFORE the clock edge
        if (in_ready !== expected_ready ||
            out_valid !== expected_valid)
            $fatal(1, "Handshake mismatch");

        if (expected_valid &&
            out_data !== expected_data)
            $fatal(1, "Output data mismatch");

        @(posedge clk);
        #1;

        // Check the new registered state
        if (out_valid !== next_valid)
            $fatal(1, "Next valid mismatch");

        if (next_valid && out_data !== next_data)
            $fatal(1, "Next data mismatch");
    endtask

    initial begin
        repeat (2) @(posedge clk);
        @(negedge clk);
        reset = 0;

        // Input A: buffer starts empty
        step(1, 8'hAA, 0,
             1, 0, 8'h00,
             1, 8'hAA);

        // Consumer stalled: producer holds B
        step(1, 8'hBB, 0,
             0, 1, 8'hAA,
             1, 8'hAA);

        // Still stalled: A must remain unchanged
        step(1, 8'hBB, 0,
             0, 1, 8'hAA,
             1, 8'hAA);

        // Consume A and accept B simultaneously
        step(1, 8'hBB, 1,
             1, 1, 8'hAA,
             1, 8'hBB);

        // Consume B, no replacement
        step(0, 8'h00, 1,
             1, 1, 8'hBB,
             0, 8'h00);

        // Buffer is empty again
        step(0, 8'h00, 0,
             1, 0, 8'h00,
             0, 8'h00);

        $display("All handshake buffer tests passed!");
        $finish;
    end

endmodule
