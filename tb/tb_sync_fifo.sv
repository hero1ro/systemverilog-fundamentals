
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
        .data_in(data_in),
        .rd_en(rd_en),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    always #5 clk = ~clk;

    task automatic cycle(
        input logic write_req,
        input logic read_req,
        input logic [7:0] value
    );
        @(negedge clk);
        wr_en = write_req;
        rd_en = read_req;
        data_in = value;

        @(posedge clk);
        #1;
    endtask

    task automatic check_read(
        input logic [7:0] expected
    );
        if (data_out !== expected)
            $fatal(1,
                "Expected %h, got %h",
                expected, data_out);

        $display("PASS: read %h", data_out);
    endtask

    initial begin

        // Reset FIFO
        cycle(0, 0, 0);

        if (!empty || full)
            $fatal(1, "Reset status failed");

        @(negedge clk);
        reset = 0;

        // Write A, B, C, D
        cycle(1, 0, 8'h0A);
        cycle(1, 0, 8'h0B);
        cycle(1, 0, 8'h0C);
        cycle(1, 0, 8'h0D);

        if (!full || empty)
            $fatal(1, "Full status failed");

        // Attempt overflow: should reject
        cycle(1, 0, 8'hEE);

        if (!full)
            $fatal(1, "Overflow changed full status");

        // Read first two values
        cycle(0, 1, 0);
        check_read(8'h0A);

        cycle(0, 1, 0);
        check_read(8'h0B);

        // Simultaneous write and read
        cycle(1, 1, 8'h0E);
        check_read(8'h0C);

        // Read remaining items
        cycle(0, 1, 0);
        check_read(8'h0D);

        cycle(0, 1, 0);
        check_read(8'h0E);

        if (!empty || full)
            $fatal(1, "Empty status failed");

        $display("All FIFO tests passed!");
        $finish;
    end

endmodule
