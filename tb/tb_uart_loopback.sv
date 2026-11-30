
`timescale 1ns/1ps

module tb;

    localparam int CLKS_PER_BIT = 8;

    logic clk = 0;
    logic reset = 1;
    logic send = 0;

    logic [7:0] data_in = 0;
    logic [7:0] data_out;

    logic data_valid;
    logic busy;
    logic frame_error;

    logic [7:0] expected_byte;
    int received_count = 0;

    uart_loopback #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) dut (
        .clk(clk),
        .reset(reset),
        .send(send),
        .data_in(data_in),
        .data_out(data_out),
        .data_valid(data_valid),
        .busy(busy),
        .frame_error(frame_error)
    );

    // Clock period = 10 ns
    always #5 clk = ~clk;

    // Monitor every received byte
    always @(posedge clk) begin
        #1;

        if (frame_error)
            $fatal(1, "UART framing error");

        if (data_valid) begin
            if (data_out !== expected_byte)
                $fatal(1,
                    "Expected %h, received %h",
                    expected_byte, data_out);

            received_count++;
            $display("PASS: sent %h, received %h",
                     expected_byte, data_out);
        end
    end

    // Send one byte, then verify reception
    task automatic send_and_check(
        input logic [7:0] value
    );
        int target_count;

        // Wait until transmitter is free
        wait (busy == 1'b0);

        @(negedge clk);
        expected_byte = value;
        data_in = value;
        target_count = received_count + 1;
        send = 1'b1;

        // Hold send high for one clock
        @(negedge clk);
        send = 1'b0;

        // Wait for RX to announce a byte
        wait (received_count == target_count);

        @(negedge clk);
    endtask

    initial begin
        // Reset both UART modules
        repeat (4) @(negedge clk);
        reset = 0;

        repeat (4) @(negedge clk);

        send_and_check(8'hB2);
        send_and_check(8'h55);
        send_and_check(8'hA5);

        // Allow any unexpected extra bytes to appear
        repeat (20) @(posedge clk);
        #2;

        if (received_count !== 3)
            $fatal(1, "Expected exactly 3 bytes");

        $display("All UART loopback tests passed!");
        $finish;
    end

    // Stop the simulation if a byte never arrives
    initial begin
        #100000;
        $fatal(1, "Simulation timed out");
    end

endmodule
