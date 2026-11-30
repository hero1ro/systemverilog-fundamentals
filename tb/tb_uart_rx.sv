
`timescale 1ns/1ps

module tb;

    localparam int CLKS_PER_BIT = 8;

    logic clk = 0;
    logic reset = 1;
    logic rx = 1;

    logic [7:0] data_out;
    logic data_valid;
    logic frame_error;

    int received_count = 0;
    logic [7:0] expected;

    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) dut (
        .clk(clk),
        .reset(reset),
        .rx(rx),
        .data_out(data_out),
        .data_valid(data_valid),
        .frame_error(frame_error)
    );

    always #5 clk = ~clk;

    // Drive a UART bit for the correct duration
    task automatic send_bit(input logic value);
        @(negedge clk);
        rx = value;

        repeat (CLKS_PER_BIT - 1)
            @(negedge clk);
    endtask

    // Send an entire UART 8N1 frame
    task automatic send_byte(input logic [7:0] value);
        send_bit(0); // Start bit

        for (int i = 0; i < 8; i++)
            send_bit(value[i]);

        send_bit(1); // Stop bit

        @(negedge clk);
        rx = 1;
    endtask

    // Monitor the one-cycle valid pulse
    always @(posedge clk) begin
        #1;
        if (data_valid) begin
            if (data_out !== expected)
                $fatal(1,
                    "Expected %h, received %h",
                    expected, data_out);

            received_count++;
            $display("PASS: received %h", data_out);
        end

        if (frame_error)
            $fatal(1, "Unexpected framing error");
    end

    initial begin
        repeat (3) @(negedge clk);
        reset = 0;

        repeat (3) @(negedge clk);

        expected = 8'hB2;
        send_byte(8'hB2);
        repeat (4) @(negedge clk);

        if (received_count != 1)
            $fatal(1, "First byte missing");

        expected = 8'h55;
        send_byte(8'h55);
        repeat (4) @(negedge clk);

        if (received_count != 2)
            $fatal(1, "Second byte missing");

        expected = 8'hA5;
        send_byte(8'hA5);
        repeat (4) @(negedge clk);

        if (received_count != 3)
            $fatal(1, "Third byte missing");

        $display("All UART RX tests passed!");
        $finish;
    end

endmodule
