module shift_register #(parameter int WIDTH = 8)(
    input logic clk, reset, load, enable,
    input logic [WIDTH-1:0] data_in,
    output logic [WIDTH-1:0] q
);
    always_ff @(posedge clk) begin
        if (reset) q <= '0;
        else if (load) q <= data_in;
        else if (enable) q <= q >> 1;
    end
endmodule
