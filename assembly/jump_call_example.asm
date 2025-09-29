#bank code

	SV R0, 100		; Mem[0] = 100
	LW R4, R0, 0

	CALL jump 		; Goes to ADD R4 (PC = 10)
	SUB R4, R4, R4		; The code will come back here on return, R4 should have 0 after

	jmp end			; Jump to end (PC = 14)

jump:  				; Label's value is 13, the jump will be on address 26
	ADD R4, R4, R4		; R4 should have 200 inside it

	RET			; Return will go back to SUB
	
end:
	
	