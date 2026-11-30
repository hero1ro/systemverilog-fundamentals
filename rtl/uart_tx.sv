module uart_tx #(
    parameter int CLKS_PER_BIT = 4,
    localparam int TIMER_W = (CLKS_PER_BIT > 1) ? $clog2(CLKS_PER_BIT) : 1
)(
    input logic clk, reset, send,
    input logic [7:0] data_in,
    output logic tx, busy
);
    localparam logic [TIMER_W-1:0] LAST = TIMER_W'(CLKS_PER_BIT - 1);
    typedef enum logic [1:0] {IDLE, START, DATA, STOP} state_t;
    state_t state;
    logic [TIMER_W-1:0] timer;
    logic [7:0] shift_reg;
    logic [2:0] bit_index;
    assign busy = (state != IDLE);
    always_comb begin
        case (state)
            START: tx = 1'b0;
            DATA: tx = shift_reg[0];
            default: tx = 1'b1;
        endcase
    end
    always_ff @(posedge clk) begin
        if (reset) begin
            state <= IDLE; timer <= '0;
            shift_reg <= '0; bit_index <= '0;
        end else if (state == IDLE) begin
            if (send) begin
                shift_reg <= data_in;
                bit_index <= '0;
                timer <= '0;
                state <= START;
            end
        end else if (timer == LAST) begin
            timer <= '0;
            case (state)
                START: state <= DATA;
                DATA: begin
                    if (bit_index == 3'd7) state <= STOP;
                    else begin
                        shift_reg <= shift_reg >> 1;
                        bit_index <= bit_index + 1'b1;
                    end
                end
                STOP: state <= IDLE;
                default: state <= IDLE;
            endcase
        end else timer <= timer + 1'b1;
    end
endmodule
