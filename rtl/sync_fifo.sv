
module sync_fifo #(
    parameter int WIDTH = 8,
    parameter int DEPTH = 4
)(
    input  logic clk,
    input  logic reset,

    input  logic wr_en,
    input  logic [WIDTH-1:0] data_in,

    input  logic rd_en,
    output logic [WIDTH-1:0] data_out,

    output logic full,
    output logic empty
);

    localparam int PTR_W =
        (DEPTH > 1) ? $clog2(DEPTH) : 1;

    localparam int COUNT_W =
        (DEPTH > 1) ? $clog2(DEPTH + 1) : 1;

    logic [WIDTH-1:0] memory [0:DEPTH-1];

    logic [PTR_W-1:0] wr_ptr;
    logic [PTR_W-1:0] rd_ptr;
    logic [COUNT_W-1:0] count;

    logic do_read;
    logic do_write;

    // FIFO status
    assign full  = (count == DEPTH);
    assign empty = (count == 0);

    // Read only when data exists
    assign do_read = rd_en && !empty;

    // Write if space exists OR a read frees space
    assign do_write = wr_en && (!full || do_read);

    always_ff @(posedge clk) begin
        if (reset) begin
            wr_ptr   <= '0;
            rd_ptr   <= '0;
            count    <= '0;
            data_out <= '0;
        end
        else begin

            if (do_write) begin
                memory[wr_ptr] <= data_in;

                if (wr_ptr == DEPTH - 1)
                    wr_ptr <= '0;
                else
                    wr_ptr <= wr_ptr + 1'b1;
            end

            if (do_read) begin
                data_out <= memory[rd_ptr];

                if (rd_ptr == DEPTH - 1)
                    rd_ptr <= '0;
                else
                    rd_ptr <= rd_ptr + 1'b1;
            end

            case ({do_write, do_read})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase

        end
    end

endmodule
