module register8(
    input logic clk, reset, enable,
    input logic [7:0] d,
    output logic [7:0] q
);
    always_ff @(posedge clk) begin
        if (reset) q <= '0;
        else if (enable) q <= d;
    end
endmodule
