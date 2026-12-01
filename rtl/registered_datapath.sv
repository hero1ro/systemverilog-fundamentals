module registered_datapath (
    input  logic clk,
    input  logic reset,
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [7:0] c,
    output logic [8:0] result
);

    always_ff @(posedge clk) begin
        if (reset)
            result <= '0;
        else
            result <= ({1'b0, a} + {1'b0, b})
                      ^ {1'b0, c};
    end

endmodule
