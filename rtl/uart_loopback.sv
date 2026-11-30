
module uart_loopback #(
    parameter int CLKS_PER_BIT = 8
)(
    input  logic clk,
    input  logic reset,
    input  logic send,
    input  logic [7:0] data_in,

    output logic [7:0] data_out,
    output logic data_valid,
    output logic busy,
    output logic frame_error
);

    // Internal connection between TX and RX
    logic serial_wire;

    // UART transmitter
    uart_tx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) transmitter (
        .clk(clk),
        .reset(reset),
        .send(send),
        .data_in(data_in),
        .tx(serial_wire),
        .busy(busy)
    );

    // UART receiver
    uart_rx #(
        .CLKS_PER_BIT(CLKS_PER_BIT)
    ) receiver (
        .clk(clk),
        .reset(reset),
        .rx(serial_wire),
        .data_out(data_out),
        .data_valid(data_valid),
        .frame_error(frame_error)
    );

endmodule
