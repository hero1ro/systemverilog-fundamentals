
module uart_rx #(
    parameter int CLKS_PER_BIT = 8  // Use >= 4
)(
    input  logic clk,
    input  logic reset,
    input  logic rx,

    output logic [7:0] data_out,
    output logic data_valid,
    output logic frame_error
);

    localparam int TIMER_W =
        $clog2(CLKS_PER_BIT);

    localparam int HALF_BIT =
        CLKS_PER_BIT / 2;

    typedef enum logic [1:0] {
        IDLE, START, DATA, STOP
    } state_t;

    state_t state;

    logic [TIMER_W-1:0] timer;
    logic [2:0] bit_index;
    logic [7:0] shift_reg;

    // Synchronize the asynchronous input
    logic rx_meta, rx_sync;

    always_ff @(posedge clk) begin
        if (reset) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end
        else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    // Receiver FSM and registers
    always_ff @(posedge clk) begin
        if (reset) begin
            state       <= IDLE;
            timer       <= '0;
            bit_index   <= '0;
            shift_reg   <= '0;
            data_out    <= '0;
            data_valid  <= 1'b0;
            frame_error <= 1'b0;
        end
        else begin
            // Pulses last one clock cycle
            data_valid  <= 1'b0;
            frame_error <= 1'b0;

            case (state)

                IDLE: begin
                    timer <= '0;

                    if (rx_sync == 1'b0)
                        state <= START;
                end

                START: begin
                    if (timer == HALF_BIT - 1) begin
                        timer <= '0;

                        if (rx_sync == 1'b0) begin
                            bit_index <= '0;
                            state <= DATA;
                        end
                        else
                            state <= IDLE;
                    end
                    else
                        timer <= timer + 1'b1;
                end

                DATA: begin
                    if (timer == CLKS_PER_BIT - 1) begin
                        timer <= '0;

                        shift_reg[bit_index] <= rx_sync;

                        if (bit_index == 3'd7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1'b1;
                    end
                    else
                        timer <= timer + 1'b1;
                end

                STOP: begin
                    if (timer == CLKS_PER_BIT - 1) begin
                        timer <= '0;
                        state <= IDLE;

                        if (rx_sync == 1'b1) begin
                            data_out <= shift_reg;
                            data_valid <= 1'b1;
                        end
                        else
                            frame_error <= 1'b1;
                    end
                    else
                        timer <= timer + 1'b1;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
