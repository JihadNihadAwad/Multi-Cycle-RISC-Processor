#bank code

	Sv R0, -1			; Mem[0] = 0xFF, Mem[1] = 0xFF

	; Testing whether R0 can be written to
	ADDI R0, R0, 5			; R0 should still have 0 in it
	LW R0, R0, 0			
	
	; Making sure AND doesn't sign extend immediates	
	LW R1, R0, 0			; R1 = 0xFF
	ANDI R1, R1, 0x1F		; The rest should be extended with 0s --> R1 = 0x001F (31)

	SW R1, R0, 2			; Mem[2] = 0x1F, Mem[3] = 0x00

	 
	
	