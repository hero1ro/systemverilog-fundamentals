`timescale 1ns/1ps
module tb;
logic a,b,sel; wire y;
mux2 dut(.a(a),.b(b),.sel(sel),.y(y));
initial begin
    for (int i=0;i<8;i++) begin
        {a,b,sel}=i; #1;
        if (y !== (sel ? b : a)) $fatal(1,"mux2 failure");
    end
    $display("PASS mux2"); $finish;
end
endmodule
