
module handshake_buffer #(
    parameter int WIDTH = 8
)(
    input  logic clk,
    input  logic reset,

    // Producer side
    input  logic [WIDTH-1:0] in_data,
    input  logic in_valid,
    output logic in_ready,

    // Consumer side
    output logic [WIDTH-1:0] out_data,
    output logic out_valid,
    input  logic out_ready
);

    logic [WIDTH-1:0] data_reg;
    logic full;

    // Output reflects stored data
    assign out_data  = data_reg;
    assign out_valid = full;

    // Can accept new data if empty,
    // or if current data is being consumed
    assign in_ready = !full || out_ready;

    always_ff @(posedge clk) begin
        if (reset) begin
            full     <= 1'b0;
            data_reg <= '0;
        end
        else if (in_ready) begin
            full <= in_valid;

            if (in_valid)
                data_reg <= in_data;
        end
    end

endmodule
