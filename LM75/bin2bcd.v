// double dabble
module bin2bcd(
	input clk,
	input rst_n,
	input [7:0] bin_i,
	input start_i,
	output [11:0] bcd_o,
	output done_o);

	
	reg [11:0] bcd_reg;
	reg done_reg;

	function bcd_ge_5 (input [3:0] bcd);  
    begin
    	// 0101
        if (bcd[3] | (bcd[2] & (bcd[1] | bcd[0])))
            bcd_ge_5 = 1'b1;
        else
            bcd_ge_5 = 1'b0;
    end
	endfunction
	assign bcd1_ge_5 = bcd_ge_5(bcd_reg[3:0]);
	assign bcd2_ge_5 = bcd_ge_5(bcd_reg[7:4]);
	assign bcd3_ge_5 = bcd_ge_5(bcd_reg[11:8]);

 	reg  [3:0]  step_cnt; 

	reg [7:0] bin_shift;
	reg busy;

	reg is_add;

	always @(posedge clk or negedge rst_n) begin 
		if(~rst_n) begin
			bcd_reg <= 0;
			step_cnt <= 4'd0;
            busy     <= 1'b0;
            done_reg     <= 1'b0;
            bin_shift <= 1'b0;
            is_add <= 1'b0;
		end else begin
			done_reg <= 1'b0; 
            if (start_i & ~busy) begin
                busy      <= 1'b1;
                step_cnt  <= 4'd0;
                bcd_reg   <= 12'd0;
                bin_shift <= bin_i;
            end
            else if (busy) begin
                if (bcd1_ge_5&~is_add) begin
                    bcd_reg[3:0] <= bcd_reg[3:0] + 4'd3;
                    is_add <= 1'b1;
                end 
                if (bcd2_ge_5&~is_add) begin
                    bcd_reg[7:4] <= bcd_reg[7:4] + 4'd3;
                    is_add <= 1'b1;
                end 
               	if (bcd3_ge_5 & ~is_add) begin
                    bcd_reg[11:8] <= bcd_reg[11:8] + 4'd3;
                    is_add <= 1'b1;
                end 
                if ((~bcd1_ge_5 & ~bcd2_ge_5 & ~bcd3_ge_5) | is_add) begin
			 		bcd_reg   <= {bcd_reg[10:0], bin_shift[7]};
			        bin_shift <= {bin_shift[6:0], 1'b0};
                    is_add <= 1'b0;

			      	step_cnt <= step_cnt + 4'd1;
			        if (step_cnt == 4'd7) begin
			                busy <= 1'b0;
			               	done_reg <= 1'b1;  
               			end

                end    
            end
		end
	end



	assign bcd_o = bcd_reg;
	assign done_o = done_reg;



endmodule