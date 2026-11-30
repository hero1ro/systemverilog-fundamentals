module tick_counter #(
    parameter int CYCLES = 3,
    localparam int WIDTH = (CYCLES > 1) ? $clog2(CYCLES) : 1
)(
    input logic clk, reset, enable,
    output logic [WIDTH-1:0] count,
    output logic tick
);
    localparam logic [WIDTH-1:0] LAST = WIDTH'(CYCLES - 1);
    always_ff @(posedge clk) begin
        if (reset) begin count <= '0; tick <= 1'b0; end
        else begin
            tick <= 1'b0;
            if (enable) begin
                if (count == LAST) begin count <= '0; tick <= 1'b1; end
                else count <= count + 1'b1;
            end
        end
    end
endmodule
