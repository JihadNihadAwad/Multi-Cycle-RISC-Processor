
; Do not compile this, it's meant to be put inside the initial begin statement in the code
	
	; Instruction Memory at 0
	Sv R0, 100
	CALL 0xFFF				; Maximum jump value (4,095)

	SW R1, R0, 0				; Mem[0] = R1

	; Instruction Memory at 4,095 * 2 ==> 8,190 (0x1FFE)
	LW R1, R0, 0				; R1 = 100
	JMP go_back				; Label will be considered 0x2 (2 instructions since 0x2000)
							
	RET					; R1 will remain 100 if the above jump fails
	
go_back:
	ADD R1, R1, R1				; R1 = 200
	RET

##########################################################################################################
Actual verilog code:
-> Inside the Instruction Memory Module

initial begin
		mem[0] = 8'h64; 		// Sv R0, 100
		mem[1] = 8'hf0;
		
		mem[2] = 8'hff;			// CALL 0xFFF
		mem[3] = 8'hdf;
		
		mem[4] = 8'h00; 		// SW R1, R0, 0
		mem[5] = 8'h71;
		
		mem[8190] = 8'h00; 		// LW R1, R0, 0
		mem[8191] = 8'h51;
		
		mem[8192] = 8'h02; 		// JMP go_back (2)
		mem[8193] = 8'hc0;
		
		mem[8194] = 8'h00; 		// RET
		mem[8195] = 8'he0;
		
		mem[8196] = 8'h48; 		// ADD R1, R1, R1
		mem[8197] = 8'h12;
		
		mem[8198] = 8'h00; 		// RET
		mem[8199] = 8'he0;
		
		
       // $readmemh("input.dat", mem,  0, 150);
    end
	

	

	
	