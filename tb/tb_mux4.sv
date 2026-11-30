`timescale 1ns/1ps
module tb;
logic [7:0] a=13,b=42,c=100,d=255; logic [1:0] sel; wire [7:0] y;
mux4 dut(.a(a),.b(b),.c(c),.d(d),.sel(sel),.y(y));
initial begin
    for(int i=0;i<4;i++) begin
        sel=i; #1;
        case (i)
           0: if(y !== a) $fatal(1,"mux4 A");
           1: if(y !== b) $fatal(1,"mux4 B");
           2: if(y !== c) $fatal(1,"mux4 C");
           3: if(y !== d) $fatal(1,"mux4 D");
        endcase
    end
    $display("PASS mux4"); $finish;
end
endmodule
