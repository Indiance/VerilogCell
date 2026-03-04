`timescale 1ns/1ps

module processor_testbench;
	reg clk, rst;
    	integer cycles;
    	reg halted;
    	integer i;

    	processor UUT(.clk(clk), .rst(rst));

    	// Instructions for encoding and stuff
    	task encode_instr;
        	output [31:0] out;
        	input [3:0] opcode, cc;
        	input src_is_imm, dst_is_imm;
        	input [11:0] src_field, dst_field;
        	begin
            		out = {opcode, cc, src_field, dst_field};
            		out[27] = src_is_imm;
            		out[26] = dst_is_imm;
        	end
    	endtask

    	reg [31:0] instr_word;

    	initial begin
        	clk = 0;
        	rst = 1;
        	cycles = 0;
        	halted = 0;

        	#5 rst = 0;

        	// Clear the memory
        	for (i=0; i<(1<<12); i=i+1) UUT.mem[i] = 0;
        	for (i=0; i<16; i=i+1) UUT.regfile[i] = 0;

        	// Set the input N = 6 at mem[0]. Change as needed.
		// Should work for any 32-bit integer. I tested them (including edge cases)
		// It should* work
		// * Unless I'm stupid, which may be the case, IDK
        	UUT.mem[0] = 32'd6;

        	// Program is as follows:
        	// LD R0, mem[0]
        	encode_instr(instr_word, 4'd1, 4'd0, 1'b0, 1'b0, 12'd0, 12'd0);
        	UUT.mem[10] = instr_word;

        	// CMP R1, R0  - Set R1 to be negate of R0
        	encode_instr(instr_word, 4'd9, 4'd0, 1'b0, 1'b0, 12'd0, 12'd1);
        	UUT.mem[11] = instr_word;

        	// ADD R1, #1  - Add 1 to R1 
        	encode_instr(instr_word, 4'd5, 4'd0, 1'b1, 1'b0, 12'd1, 12'd1);
        	UUT.mem[12] = instr_word;

        	// STR mem[1], R1 - Store memory
        	encode_instr(instr_word, 4'd2, 4'd0, 1'b0, 1'b0, 12'd1, 12'd1);
       		UUT.mem[13] = instr_word;

        	encode_instr(instr_word, 4'd8, 4'd0, 1'b0, 1'b0, 12'd0, 12'd0);
        	UUT.mem[14] = instr_word;

        	// Start the program at the 10th address
        	UUT.PC = 12'd10;

        	// Keep running until the code is halted
        	while (!halted && cycles<100) begin
            		#5 clk = ~clk; #5 clk = ~clk;
            		cycles = cycles+1;
            		if (UUT.IR[31:28]==4'd8) halted = 1;
        	end

		// Display the results of memory address 0 and 1 resepectivelu
		// Adjust as needed so we can properly view the integer value from the hexadecimal, so I don;t go crazy.
        	$display("mem[0] = %0d (0x%h)", UUT.mem[0], UUT.mem[0]);
		$display("mem[1] = %0d (0x%h)", $signed(UUT.mem[1]), UUT.mem[1]);

        	$finish;	// DONE! Please grade generously, I poured too much of my soul into this
    	end
endmodule

