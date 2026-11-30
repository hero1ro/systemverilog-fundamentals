
`timescale 1ns/1ps

module tb;

    logic clk = 0;
    logic reset = 1;

    logic wr_en = 0;
    logic rd_en = 0;
    logic [7:0] data_in = 0;
    logic [7:0] data_out;
    logic full, empty;

    sync_fifo #(
        .WIDTH(8),
        .DEPTH(4)
    ) dut (
        .clk(clk),
        .reset(reset),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    always #5 clk = ~clk;

    task automatic step(
        input logic write_request,
        input logic read_request,
        input logic [7:0] write_data,
        input logic expect_read,
        input logic [7:0] expected_data,
        input integer expected_count
    );
        @(negedge clk);

        wr_en = write_request;
        rd_en = read_request;
        data_in = write_data;

        @(posedge clk);
        #1;

        if (expect_read && data_out !== expected_data)
            $fatal(1, "Expected %h, got %h",
                   expected_data, data_out);

        if (dut.count !== expected_count)
            $fatal(1, "Expected count=%0d, got %0d",
                   expected_count, dut.count);

        if (full !== (expected_count == 4))
            $fatal(1, "Full flag incorrect");

        if (empty !== (expected_count == 0))
            $fatal(1, "Empty flag incorrect");

        $display("PASS count=%0d full=%b empty=%b",
                 dut.count, full, empty);
    endtask

    initial begin

        // Reset and confirm empty
        repeat (2) @(posedge clk);
        @(negedge clk);
        reset = 0;

        if (!empty)
            $fatal(1, "FIFO should start empty");

        // Fill FIFO with four values
        step(1, 0, 8'h11, 0, 0, 1);
        step(1, 0, 8'h22, 0, 0, 2);
        step(1, 0, 8'h33, 0, 0, 3);
        step(1, 0, 8'h44, 0, 0, 4);

        // Overflow attempt: rejected
        step(1, 0, 8'h99, 0, 0, 4);

        // Full FIFO: read 11, write 55
        step(1, 1, 8'h55, 1, 8'h11, 4);

        // FIFO now logically contains 22,33,44,55
        step(0, 1, 0, 1, 8'h22, 3);
        step(0, 1, 0, 1, 8'h33, 2);
        step(0, 1, 0, 1, 8'h44, 1);
        step(0, 1, 0, 1, 8'h55, 0);

        // Underflow attempt: rejected
        step(0, 1, 0, 0, 0, 0);

        // Write and read after pointers have wrapped
        step(1, 0, 8'h66, 0, 0, 1);
        step(1, 0, 8'h77, 0, 0, 2);
        step(0, 1, 0, 1, 8'h66, 1);

        // Simultaneous read and write
        step(1, 1, 8'h88, 1, 8'h77, 1);
        step(0, 1, 0, 1, 8'h88, 0);

        $display("All advanced FIFO tests passed!");
        $finish;
    end

endmodule
