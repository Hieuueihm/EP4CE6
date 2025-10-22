// 0000 -> 9999
module led7 #( 
	parameter integer CLK_HZ          = 50_000_000,
    parameter integer DIGITS          = 4
) (
	input clk,
	input rst_n,
	output [6:0] seg,
	output [DIGITS - 1:0] sel
);


	//refresh rate
	localparam integer REFRESH_HZ = 1000;
    localparam integer RF_COUNT = CLK_HZ / (REFRESH_HZ * DIGITS);
	
	reg [$clog2(RF_COUNT) - 1: 0] cnt;
	
	
	assign tick = (cnt == (RF_COUNT - 1));
	reg [1:0] digit_index;



	
	always @(posedge clk or negedge rst_n) begin
		if(~rst_n) begin
			digit_index <= 0;
		end else if(tick) begin
			digit_index <= digit_index + 2'b1;
		end
	end
	
	// create counter
	
	always @(posedge clk or negedge rst_n) begin
		if(~rst_n) begin
			cnt <= 0;
		end else if(tick)begin
			cnt <= 0;
		end else begin
			cnt <= cnt + 'b1;
		end
	end

	reg [31:0] cnt_1s;
	assign is_incr = cnt_1s == (CLK_HZ - 1);

	always @(posedge clk or negedge rst_n) begin 
		if(~rst_n) begin
			cnt_1s <= 0;
		end else if(is_incr) begin
			cnt_1s <= 0;
		end
		else begin
			cnt_1s <= cnt_1s + 32'b1;
		end
	end

	// 1s tang len 1 don vi

	reg [3:0] number [3:0];
	// start  0000 
	// 1 tick -> 0001
	// 2 tick -> 0002
	// 3 tick -> 0003 
	// 9 tick -> 0009 
	// 10 tick -> 0010 
	
	assign n3max = (number[3] == 9);
	assign n2max = (number[2] == 9);
	assign n1max = (number[1] == 9);
	assign n0max = (number[0] == 9);
	always @(posedge clk or negedge rst_n) begin
		if(~rst_n) begin
			number[0] <= 0;
			number[1] <= 0;
			number[2] <= 0;
			number[3] <= 0;
		end else if(is_incr) begin
			if(n3max) begin
				number[3] <= 0;
			end else begin
				number[3] <= number[3] + 4'b1;
			end
			
			if(n3max & n2max) begin
				number[2] <= 0;
			end else if(n3max & ~n2max) begin
				number[2] <= number[2] + 4'b1;
			end
			
			
			if(n3max & n2max & n1max) begin
				number[1] <= 0;
			end else if(n3max & n2max & ~n1max) begin
				number[1] <= number[1] + 4'b1;
			end
			
			if(n3max & n2max & n1max & n0max) begin
				number[0] <= 0;
			end else if(n3max & n2max & n1max & ~n0max) begin
				number[0] <= number[0] + 4'b1;
			end
		
		end 
	
	
	end
	
	wire [3:0] current_number;
	assign current_number = number[3-digit_index];
	// 0 -> 1 -> 2 -> 3
	
	reg [6:0] seg7_raw;
	// seg rom
	 always @(*) begin
        case (current_number)
            4'h0: seg7_raw = 7'b1000000; // 0
            4'h1: seg7_raw = 7'b1111001; // 1
            4'h2: seg7_raw = 7'b0100100; // 2
            4'h3: seg7_raw = 7'b0110000; // 3
            4'h4: seg7_raw = 7'b0011001; // 4
            4'h5: seg7_raw = 7'b0010010; // 5
            4'h6: seg7_raw = 7'b0000010; // 6
            4'h7: seg7_raw = 7'b1111000; // 7
            4'h8: seg7_raw = 7'b0000000; // 8
            4'h9: seg7_raw = 7'b0010000; // 9
            default: seg7_raw = 7'b0000000;
        endcase
    end
	
	 reg [6:0] seg_o;
	 reg [DIGITS-1:0] sel_o; 
	 always @(posedge clk or negedge rst_n) begin
		if(~rst_n) begin
			seg_o <= 7'b1000000;
			sel_o <= {1'b0, {(DIGITS-1){1'b1}}};	// 0111	
		end
		else if(tick) begin
			seg_o <= seg7_raw;
		sel_o <= { sel_o[DIGITS - 2 : 0], sel_o[DIGITS-1] };	// 1110	

	end
	 
	 end
	 
	 assign seg = seg_o;
	 assign sel = sel_o;
	
	
	



endmodule