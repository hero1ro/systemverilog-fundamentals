`timescale 1ns/1ps
module tb;
logic clk=0,reset=1,enable=0; logic [7:0] d=0; wire [7:0] q;
always #5 clk=~clk;
register8 dut(.clk(clk),.reset(reset),.enable(enable),.d(d),.q(q));
task automatic step(input logic rst,en,input logic[7:0] data, expected);
    @(negedge clk); reset=rst; enable=en; d=data;
    @(posedge clk); #1;
    if(q !== expected) $fatal(1,"register expected=%d got=%d",expected,q);
endtask
initial begin
    step(1,0,8'd0,8'd0);
    step(0,1,8'd42,8'd42);
    step(0,0,8'd99,8'd42);
    step(1,1,8'd99,8'd0);
    $display("PASS register8"); $finish;
end
endmodule
