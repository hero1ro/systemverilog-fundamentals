`timescale 1ns/1ps
module tb;
logic [7:0] a,b; logic [2:0] op; wire [7:0] result; wire zero;
alu8 dut(.a(a),.b(b),.op(op),.result(result),.zero(zero));
task automatic chk(input logic [7:0] av,bv, input logic [2:0] ov, input logic [7:0] want);
    a=av; b=bv; op=ov; #1;
    if(result !== want || zero !== (want==8'd0)) $fatal(1,"ALU op=%d got=%d expected=%d",ov,result,want);
endtask
initial begin
    chk(8'd7,8'd8,3'b000,8'd15);
    chk(8'd0,8'd1,3'b001,8'hff);
    chk(8'hF0,8'h0F,3'b010,8'h00);
    chk(8'hF0,8'h0F,3'b011,8'hFF);
    chk(8'hF0,8'h0F,3'b100,8'hFF);
    chk(8'h80,8'd0,3'b101,8'h00);
    chk(8'h80,8'd0,3'b110,8'h40);
    chk(8'hFF,8'd1,3'b000,8'h00);
    chk(8'h11,8'h22,3'b111,8'h00);
    $display("PASS alu8"); $finish;
end
endmodule
