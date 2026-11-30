`timescale 1ns/1ps
module tb;
logic clk=0,reset=1,enable=0; wire[1:0] count; wire tick;
always #5 clk=~clk;
tick_counter #(.CYCLES(3)) dut(.clk(clk),.reset(reset),.enable(enable),.count(count),.tick(tick));
task automatic step(input logic rst,en,input logic[1:0] expected,input logic expected_tick);
    @(negedge clk); reset=rst; enable=en;
    @(posedge clk); #1;
    if(count !== expected || tick !== expected_tick)
        $fatal(1,"tick counter count=%d tick=%b expected=%d/%b",count,tick,expected,expected_tick);
endtask
initial begin
    step(1,1,0,0); step(0,1,1,0); step(0,1,2,0);
    step(0,0,2,0); step(0,1,0,1); step(0,0,0,0);
    step(0,1,1,0); step(1,1,0,0);
    $display("PASS tick_counter"); $finish;
end
endmodule
