`timescale 1ns/1ps
module processor(input clk, input rst);

	// Params needed
   	parameter DATA_W   = 32;
    	parameter ADDR_W   = 12;
    	parameter MEM_DEPTH = (1 << ADDR_W);
    	parameter REG_NUM  = 16;

    	// OPcodes
   	parameter OP_NOP = 4'd0;
    	parameter OP_LD  = 4'd1;
   	parameter OP_STR = 4'd2;
   	parameter OP_BRA = 4'd3;
    	parameter OP_XOR = 4'd4;
    	parameter OP_ADD = 4'd5;
    	parameter OP_ROT = 4'd6;
    	parameter OP_SHF = 4'd7;
    	parameter OP_HLT = 4'd8;
    	parameter OP_CMP = 4'd9;

   
    	reg [DATA_W-1:0] regfile [0:REG_NUM-1];
    	reg [DATA_W-1:0] mem [0:MEM_DEPTH-1];
    	reg [ADDR_W-1:0] PC;
    	reg [31:0] IR;
    	reg [4:0] PSR; // 0 is carry, 1 is parity, 2 is even, 3 is negate, 4 is zerp

    	// Intermediate wires
    	reg [3:0] opcode;
    	reg [3:0] cc;
    	reg src_is_imm, dst_is_imm;
    	reg [11:0] src_field, dst_field;

    	// Temporary variables
   	reg [DATA_W-1:0] src_val, alu_result;
    	reg carry_out;
    	integer i;

    	// Reset and execute
    	always @(posedge clk) begin
        	if (rst) begin
            		PC  <= 0;
            		IR  <= 0;
            		PSR <= 0;
            		for (i=0; i<REG_NUM; i=i+1) regfile[i] <= 0;
        	end 
		else begin
            		// Fetch
            		IR <= mem[PC];
            		PC <= PC + 1;

            		// Decode 
            		opcode     = IR[31:28];
            		cc         = IR[27:24];
            		src_is_imm = IR[27];
            		dst_is_imm = IR[26];
            		src_field  = IR[23:12];
            		dst_field  = IR[11:0];

            		case (opcode)
                		OP_NOP: ; 

                		OP_LD: begin
                    			// Load the register and memory
                    			regfile[dst_field[3:0]] <= mem[src_field];
                    			PSR <= 0; // Clear
                		end

                		OP_STR: begin
                    			if (src_is_imm) src_val = src_field;
                    			else src_val = regfile[src_field[3:0]];
                    			mem[dst_field] <= src_val;
                    			PSR <= 0; // Clear
                		end

                		OP_ADD: begin
                    			if (src_is_imm) src_val = src_field;
                    			else src_val = regfile[src_field[3:0]];
                    			{carry_out, alu_result} = regfile[dst_field[3:0]] + src_val;
                    			regfile[dst_field[3:0]] <= alu_result;
                    			PSR[0] <= carry_out;
                    			PSR[1] <= ^alu_result;         // Parity
                    			PSR[2] <= ~(^alu_result);      // Even
                    			PSR[3] <= alu_result[31];      // Negative
                    			PSR[4] <= (alu_result == 0);   // Zero
               			end

                		OP_CMP: begin
                    			if (src_is_imm) src_val = src_field;
                    			else src_val = regfile[src_field[3:0]];
                    			alu_result = ~src_val;
                    			regfile[dst_field[3:0]] <= alu_result;
                    			PSR[0] <= 0;
                    			PSR[1] <= ^alu_result;
                    			PSR[2] <= ~(^alu_result);
                    			PSR[3] <= alu_result[31];
                    			PSR[4] <= (alu_result == 0);
                		end

                		OP_XOR: begin
                    			if (src_is_imm) src_val = src_field;
                    			else src_val = regfile[src_field[3:0]];
                    			alu_result = regfile[dst_field[3:0]] ^ src_val;
                    			regfile[dst_field[3:0]] <= alu_result;
                    			PSR[0] <= 0;
                    			PSR[1] <= ^alu_result;
                    			PSR[2] <= ~(^alu_result);
                    			PSR[3] <= alu_result[31];
                    			PSR[4] <= (alu_result == 0);
                		end

                		OP_HLT: begin
                    			PC <= PC; // Freeze the Program Counter
                		end

                		default: ;
            		endcase
        	end
	end

endmodule

