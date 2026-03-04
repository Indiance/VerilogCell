// Card encoding: [suit(2 bits), rank(4 bits)]
// Suits: 00=Diamonds, 01=Clubs, 10=Hearts, 11=Spades
// Ranks: 1=Ace, 2-10=numbered, 11=Jack, 12=Queen, 13=King

module freecellPlayer(clock, source, dest, reset, win);
    input clock;
    input [3:0] source;
    input [3:0] dest;
    input reset;
    output win;
    reg win;

    // Storage
    reg [5:0] tableau [0:159];  // 8 columns, max 20 cards each
    reg [4:0] t_size [0:7];         // Size of each tableau column
    reg [5:0] freecell [0:3];       // 4 free cells
    reg [5:0] homecell [0:3];       // 4 home cells (one per suit)
    
    reg [5:0] card_to_move;
    reg illegal_move;
    reg [5:0] dest_card;
    reg [1:0] card_suit, dest_suit;
    reg [3:0] card_rank, dest_rank;
    reg card_color, dest_color;
    
    integer i, j;
    
    // Initial block for game 8321
    initial begin
        // Clear free cells and home cells
        for (i = 0; i < 4; i = i + 1) begin
            freecell[i] = 6'b000000;
            homecell[i] = 6'b000000;
        end
        
        // Set sizes
        t_size[0] = 7;
        t_size[1] = 7;
        t_size[2] = 7;
        t_size[3] = 7;
        t_size[4] = 6;
        t_size[5] = 6;
        t_size[6] = 6;
        t_size[7] = 6;
        
       // Column 0: S4 DJ D10 D6 S3 DA HA (7 cards)
	tableau[0] = 6'b110100;  // S4
	tableau[1] = 6'b001011;  // DJ
	tableau[2] = 6'b001010;  // D10
	tableau[3] = 6'b000110;  // D6
	tableau[4] = 6'b110011;  // S3
	tableau[5] = 6'b000001;  // DA
	tableau[6] = 6'b100001;  // HA

	// Column 1: S5 S10 H8 C4 H6 HK H2 (7 cards)
	tableau[20] = 6'b110101;  // S5
	tableau[21] = 6'b111010;  // S10
	tableau[22] = 6'b101000;  // H8
	tableau[23] = 6'b010100;  // C4
	tableau[24] = 6'b100110;  // H6
	tableau[25] = 6'b101101;  // HK
	tableau[26] = 6'b100010;  // H2

	// Column 2: SJ C7 C9 C6 C2 SK CA (7 cards)
	tableau[40] = 6'b111011;  // SJ
	tableau[41] = 6'b010111;  // C7
	tableau[42] = 6'b011001;  // C9
	tableau[43] = 6'b010110;  // C6
	tableau[44] = 6'b010010;  // C2
	tableau[45] = 6'b111101;  // SK
	tableau[46] = 6'b010001;  // CA

	// Column 3: H4 SA CQ C5 S7 H9 S8 (7 cards)
	tableau[60] = 6'b100100;  // H4
	tableau[61] = 6'b110001;  // SA
	tableau[62] = 6'b011100;  // CQ
	tableau[63] = 6'b010101;  // C5
	tableau[64] = 6'b110111;  // S7
	tableau[65] = 6'b101001;  // H9
	tableau[66] = 6'b111000;  // S8

	// Column 4: DQ HJ SQ S6 D2 S9 (6 cards)
	tableau[80] = 6'b001100;  // DQ
	tableau[81] = 6'b101011;  // HJ
	tableau[82] = 6'b111100;  // SQ
	tableau[83] = 6'b110110;  // S6
	tableau[84] = 6'b000010;  // D2
	tableau[85] = 6'b111001;  // S9

	// Column 5: D5 DK C3 D9 H3 S2 (6 cards)
	tableau[100] = 6'b000101;  // D5
	tableau[101] = 6'b001101;  // DK
	tableau[102] = 6'b010011;  // C3
	tableau[103] = 6'b001001;  // D9
	tableau[104] = 6'b100011;  // H3
	tableau[105] = 6'b110010;  // S2

	// Column 6: H5 D3 HQ D7 CK C10 (6 cards)
	tableau[120] = 6'b100101;  // H5
	tableau[121] = 6'b000011;  // D3
	tableau[122] = 6'b101100;  // HQ
	tableau[123] = 6'b000111;  // D7
	tableau[124] = 6'b011101;  // CK
	tableau[125] = 6'b011010;  // C10

	// Column 7: CJ D4 H10 C8 H7 D8 (6 cards)
	tableau[140] = 6'b011011;  // CJ
	tableau[141] = 6'b000100;  // D4
	tableau[142] = 6'b101010;  // H10
	tableau[143] = 6'b011000;  // C8
	tableau[144] = 6'b100111;  // H7
	tableau[145] = 6'b001000;  // D8 
        win = 0;
    end
    
    // Reset/Move processing
    always @(posedge clock) begin
        if (reset) begin
            // Clear freecells and homecells on reset
            for (i = 0; i < 4; i = i + 1) begin
                freecell[i] <= 6'b000000;
                homecell[i] <= 6'b000000;
            end
            
            // Reset sizes to initial state
            t_size[0] <= 7;
            t_size[1] <= 7;
            t_size[2] <= 7;
            t_size[3] <= 7;
            t_size[4] <= 6;
            t_size[5] <= 6;
            t_size[6] <= 6;
            t_size[7] <= 6;
            
            win <= 0;
        end else begin
            // Move processing
            illegal_move = 0;
            card_to_move = 6'b000000;
            dest_card = 6'b000000;
            
            // Decode and validate source
            casez (source)
                4'b0???: begin  // Tableau (0xxx)
                    if (t_size[source[2:0]] > 0)
                    	card_to_move = tableau[source[2:0]*20 + t_size[source[2:0]] - 1];
                    else
                        illegal_move = 1;
                end

                4'b10??: begin  // Free cell (10xx)
                    card_to_move = freecell[source[1:0]];
                    if (freecell[source[1:0]] == 6'b000000)
                        illegal_move = 1;
                end

                default: illegal_move = 1;  // 11xx = illegal source
            endcase

            card_suit = card_to_move[5:4];
            card_rank = card_to_move[3:0];
            card_color = card_suit[0];
                casez (dest)
                    4'b0???: begin  // Tableau destination
                        if (t_size[dest[2:0]] == 0) begin
                            // Empty tableau column - any card can go here
                            illegal_move = 0;
                        end else begin
                            // Must place on card of opposite color and one rank higher
			    dest_card = tableau[dest[2:0]*20 + t_size[dest[2:0]] - 1];
                            dest_rank = dest_card[3:0];
                            dest_suit = dest_card[5:4];
                            dest_color = dest_suit[0];
                            
                            if (card_color != dest_color && card_rank == dest_rank - 1)
                                illegal_move = 0;
                            else
                                illegal_move = 1;
                        end
                    end

                    4'b10??: begin  // Free cell destination
                        // Can only move to empty free cell
                        if (freecell[dest[1:0]] == 6'b000000)
                            illegal_move = 0;
                        else
                            illegal_move = 1;
                    end

                    4'b11??: begin  // Home cell destination
                        // Must build up from Ace in same suit
                        if (card_rank == 1) begin
                            // Ace - can only go on empty home cell
                            if (homecell[card_suit] == 6'b000000)
                                illegal_move = 0;
                            else
                                illegal_move = 1;
                        end else begin
                            // Other cards - must be one rank higher than current top
                            dest_card = homecell[card_suit];
                            dest_rank = dest_card[3:0];
                            
                            if (dest_rank == card_rank - 1)
                                illegal_move = 0;
                            else
                                illegal_move = 1;
                        end
                    end
                    
                    default: illegal_move = 1;
                endcase
            end

            // Execute move if legal
            if (!illegal_move && card_to_move != 6'b000000) begin
                // Add to destination
                casez (dest)
                    4'b0???: begin  // Tableau
			tableau[dest[2:0]*20 + t_size[dest[2:0]]] <= card_to_move;
                        t_size[dest[2:0]] <= t_size[dest[2:0]] + 1;
                    end

                    4'b10??: begin  // Free cell
                        freecell[dest[1:0]] <= card_to_move;
                    end

                    4'b11??: begin  // Home cell
                        homecell[card_suit] <= card_to_move;
                    end
                endcase

                // Remove from source
                casez (source)
                    4'b0???: begin  // Tableau
                        t_size[source[2:0]] <= t_size[source[2:0]] - 1;
                    end
                    4'b10??: begin  // Free cell
                        freecell[source[1:0]] <= 6'b000000;
                    end
                endcase
            end
	    // Win check - all home cells must have King (rank 13)
	    if ((homecell[0] & 6'h0F) == 4'd13 &&
		    (homecell[1] & 6'h0F) == 4'd13 &&
		    (homecell[2] & 6'h0F) == 4'd13 &&
		    (homecell[3] & 6'h0F) == 4'd13)
		win <= 1;    
    end

endmodule
