module seq_detector_1011(
    input logic clk, reset, x,
    output logic detect
);
    typedef enum logic [1:0] {S0, S1, S2, S3} state_t;
    state_t state, next_state;
    always_ff @(posedge clk) begin
        if (reset) state <= S0;
        else state <= next_state;
    end
    always_comb begin
        next_state = state;
        case (state)
            S0: next_state = x ? S1 : S0;
            S1: next_state = x ? S1 : S2;
            S2: next_state = x ? S3 : S0;
            S3: next_state = x ? S1 : S2;
            default: next_state = S0;
        endcase
    end
    assign detect = (state == S3) && x; // Mealy, overlapping matches
endmodule
