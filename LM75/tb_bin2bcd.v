`timescale 1ns/1ps

module tb_bin2bcd;

  reg clk;
  reg rst_n;

  reg  [7:0]  bin_i;
  reg         start_i;
  wire [11:0] bcd_o;
  wire        done_o;

  bin2bcd dut (
    .clk     (clk),
    .rst_n   (rst_n),
    .bin_i   (bin_i),
    .start_i (start_i),
    .bcd_o   (bcd_o),
    .done_o  (done_o)
  );

  initial clk = 1'b0;
  always #5 clk = ~clk;

  initial begin
    $dumpfile("tb_bin2bcd.vcd");
    $dumpvars(0, tb_bin2bcd);
  end

  task run_case;
    input [7:0] val;
    integer exp_h, exp_t, exp_o;
    reg [11:0] exp_bcd;
      reg [3:0]  got_h, got_t, got_o;  // tách nibble của bcd_o

  begin
    @(negedge clk);
    bin_i   <= val;
    start_i <= 1'b1;

    @(negedge clk);
    start_i <= 1'b0;

    @(posedge clk);
    wait (done_o == 1'b1);

    exp_o  =   val       % 10;
    exp_t  =  (val/10)   % 10;
    exp_h  =  (val/100)  % 10;
    exp_bcd = {exp_h[3:0], exp_t[3:0], exp_o[3:0]};

     got_h = bcd_o[11:8];
  got_t = bcd_o[7:4];
  got_o = bcd_o[3:0];

    @(posedge clk);
    if ((exp_h[3:0] !== got_h) || (exp_t[3:0] !== got_t) || (exp_o[3:0] !== got_o)) begin
    $display("FAIL val=%0d  expected BCD=%0d%0d%0d  got=%0d%0d%0d  raw=0x%03h",
             val, exp_h, exp_t, exp_o, got_h, got_t, got_o, bcd_o);
    // In dạng nhị phân 4-bit cho từng nibble: H_T_O
    $display("      exp(bin)= %04b_%04b_%04b   got(bin)= %04b_%04b_%04b",
             exp_h[3:0], exp_t[3:0], exp_o[3:0], got_h, got_t, got_o);
    $fatal;
  end else begin
    $display("PASS val=%0d -> BCD=%0d%0d%0d | raw=0x%03h | bin=%04b_%04b_%04b",
             val, got_h, got_t, got_o, bcd_o, got_h, got_t, got_o);
  end
  end
  endtask

  integer i;
  initial begin
    bin_i   = 8'd0;
    start_i = 1'b0;
    rst_n   = 1'b0;

    repeat (5) @(negedge clk);
    rst_n = 1'b1;

    run_case(8'd0);
    run_case(8'd1);
    run_case(8'd5);
    run_case(8'd9);
    run_case(8'd10);
    run_case(8'd12);
    run_case(8'd42);
    run_case(8'd99);
    run_case(8'd123);
    run_case(8'd200);
    run_case(8'd255);
    run_case(8'd118);

    for (i = 0; i < 20; i = i + 1) begin
      run_case($urandom % 256);
    end

    $display("All tests passed.");
    $finish;
  end

endmodule
