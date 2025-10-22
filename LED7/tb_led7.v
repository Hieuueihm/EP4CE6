`timescale 1ns/1ps

module tb_led7;

    localparam integer TB_CLK_HZ = 1_000_000;
    localparam time TCK = 1_000_000_000 / TB_CLK_HZ; 

    reg clk;
    reg rst_n;
    wire [6:0] seg;
    wire [3:0] sel;

    led7 #(
        .CLK_HZ(TB_CLK_HZ),
        .DIGITS(4)
    ) dut (
        .clk (clk),
        .rst_n (rst_n),
        .seg (seg),
        .sel (sel)
    );

    initial begin
        clk = 0;
        forever #(TCK/2) clk = ~clk; 
    end

    initial begin
        rst_n = 0;
        #(200);      // 200 ns reset
        rst_n = 1;

        #(30_000_000); // 30 ms
        $finish;
    end


initial begin
    $dumpfile("dump.vcd");  
    $dumpvars(0, tb_led7);   
end
    

endmodule
