`timescale 1ns/1ps
module tb;
localparam int CPB=4;
logic clk=0,reset=1,send=0; logic [7:0] data_in=8'h96; wire tx,busy;
always #5 clk=~clk;
uart_tx #(.CLKS_PER_BIT(CPB)) dut(.clk(clk),.reset(reset),.send(send),.data_in(data_in),.tx(tx),.busy(busy));
task automatic check_bit(input logic expected);
    for(int i=0;i<CPB;i++) begin
        if(tx !== expected || busy !== 1'b1)
            $fatal(1,"UART expected tx=%b busy=1 got %b/%b",expected,tx,busy);
        @(posedge clk); #1;
    end
endtask
initial begin
    @(posedge clk); #1;
    if(tx !== 1'b1 || busy !== 1'b0) $fatal(1,"UART idle failure");
    @(negedge clk); reset=0; send=1;
    @(posedge clk); #1; send=0; data_in=0;
    check_bit(0); // start
    check_bit(0); check_bit(1); check_bit(1); check_bit(0);
    check_bit(1); check_bit(0); check_bit(0); check_bit(1);
    check_bit(1); // stop
    if(tx !== 1'b1 || busy !== 1'b0) $fatal(1,"UART did not return idle");
    $display("PASS uart_tx"); $finish;
end
endmodule
