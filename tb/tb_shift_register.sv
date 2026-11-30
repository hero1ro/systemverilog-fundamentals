`timescale 1ns/1ps
module tb;
logic clk=0,reset=1,load=0,enable=0; logic [7:0] data_in=0; wire[7:0] q;
always #5 clk=~clk;
shift_register dut(.clk(clk),.reset(reset),.load(load),.enable(enable),.data_in(data_in),.q(q));
task automatic step(input logic rst,ld,en,input logic[7:0] din,expected);
    @(negedge clk); reset=rst; load=ld; enable=en; data_in=din;
    @(posedge clk); #1;
    if(q !== expected) $fatal(1,"shift expected=%b got=%b",expected,q);
endtask
initial begin
    step(1,0,0,8'h00,8'h00);
    step(0,1,0,8'hB3,8'hB3);
    step(0,0,1,8'h00,8'h59);
    step(0,0,1,8'h00,8'h2C);
    step(0,0,0,8'h00,8'h2C);
    step(0,1,1,8'hF0,8'hF0);
    step(1,1,1,8'hFF,8'h00);
    $display("PASS shift_register"); $finish;
end
endmodule
