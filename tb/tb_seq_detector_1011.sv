`timescale 1ns/1ps
module tb;
logic clk=0,reset=1,x=0; wire detect;
always #5 clk=~clk;
seq_detector_1011 dut(.clk(clk),.reset(reset),.x(x),.detect(detect));
int hits=0;
task automatic push(input logic bit_in,input logic expected);
    @(negedge clk); x=bit_in; #1;
    if(detect !== expected) $fatal(1,"Detector input=%b expected=%b got=%b",x,expected,detect);
    if(detect) hits++;
    @(posedge clk); #1;
endtask
initial begin
    @(posedge clk); #1;
    @(negedge clk); reset=0;
    // 1011011 contains two overlapping instances of 1011.
    push(1,0); push(0,0); push(1,0); push(1,1);
    push(0,0); push(1,0); push(1,1);
    if(hits!=2) $fatal(1,"Expected two matches, got %0d",hits);
    $display("PASS seq_detector_1011"); $finish;
end
endmodule
