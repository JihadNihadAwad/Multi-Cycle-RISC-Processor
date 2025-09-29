#bank code

	ADDI R1, R1, 5
	ANDI R1, R1, 4 		; R1 = 4
	SUB R2, R0, R1 		; R2 = -4
	
	SW R2, R0, 0 		; Mem[0] = -4 (0xFC)	 Mem[1] = 0xFF
	SW R1, R0, 2 		; Mem[2] = 4		 Mem[3] = 0

	LBu R2, R0, 0 		; R2 = +252 		(0x00FC) Mem[0] Unsigned
	LBs R1, R0, 0 		; R1 = -4		(0xFFFC) Mem[0] Signed

	SV R0, 100		; Mem[0] = 100
	LW R4, R0, 0		; R4 = 100
	SUB R3, R2, R1 		; R3 = 256

jump:  				; Label's value is 10, the jump will be to address 20 (ADD)
	ADD R4, R4, R4		; R4 * 2

	BGT R3, R4, 1		; Skip 1 instruction if R3 > R4   [[ Current PC = 22, BranchAddress = 24 + 2 = 26 (CALL) ]]
	RET			; Should continue after the call

	CALL jump 		; Jumps to ADD and puts 26 + 2 = 28 in R7
	
	Sv R3, 100 		; Mem[256] = 100
	LW R1, R3, 0 		; R1 = Mem[256] = 100
	
	