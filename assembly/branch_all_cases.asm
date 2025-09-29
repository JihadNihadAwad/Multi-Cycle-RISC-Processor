#bank code
	
	; If a branch is wrong, R1 will be 0
	; The immediate in branch is the amount of instructions to skip or trace back

	; Loading numbers
	SV R0, -50
	LW R2, R0, 0		; R2 = -50

	SV R0, 50		
	LW R3, R0, 0		; R3 = 50

	SV R0, 100		
	LW R4, R0, 0		; R4 = 100

	SV R0, -1		
	LW R5, R0, 0		; R5 = 0xFFFF (-1)

	SV R0, -256			; Min signed value
	LW R6, R0, 0		; R6 = -256

	SV R0, 1
	lw R7, R0, 0		; R7 = 1


	; R1 is the value we check at the end	
	ADD R1, R3, R4		; R1 = 150
	
	; Testing taken and not taken branches
	BGT R3, R4, 1		; false
	BGT R4, R3, 1		; true
	AND R1, R0, R0		; If one of the above is wrong, R1 becomes 0

	BLT R4, R3, 1		; false
	BLT R3, R4, 1		; true
	AND R1, R0, R0

	BEQ R3, R2, 1		; false
	BEQ R0, R0, 1		; true
	AND R1, R0, R0		

	BNE R0, R0, 1		; false
	BNE R3, R2, 1		; true
	AND R1, R0, R0

	BGTZ R2, 1			; false
	BGTZ R3, 1			; true
	AND R1, R0, R0		

	BLTZ R3, 1			; false
	BLTZ R2, 1			; true
	AND R1, R0, R0

	BEQZ R2, 1			; false
	BEQZ R0, 1			; true
	AND R1, R0, R0

	BNEZ R0, 1			; false
	BNEZ R2, 5			; true, skip 5 instructions (to check if larger immediates also work)
	AND R1, R0, R0		; 1

	AND R1, R0, R0		; 2
	AND R1, R0, R0		; 3
	AND R1, R0, R0		; 4
	AND R1, R0, R0		; 5
		
	ADD R1, R1, R1		; R1 = 300 if all correct

	; Testing possible edge cases when the SUB's value could be a problem
	BGT R5, R7, 1		; false, -1 (0xFFFF) is smaller than 1
	BGT R7, R5, 1		; true
	AND R1, R0, R0

	BGT R0, R7, 1		; false, 0 is smaller than 1
	BGT R7, R0, 1		; true
	AND R1, R0, R0

	; Finally, min value needs to be tested for underflow
	; R6 is 0xFFF0, if I shift it 7 times it should be 0x8000 (-32768)
	; We don't have shift or multiply so a loop is used
	Sv R0, 	7
	LW R5, R0, 0 		; R5 = 7

loop:
	ADD R6, R6, R6		; Double R6
	SUB R5, R5, R7		; Sub 1
	BEQZ R5, 1			; Go back to ADD if R5 != 0
	jmp loop

	BGT R6, R7, 1		; false, -32768 is smaller than 1
	BGT R7, R6, 1		; true
	AND R1, R0, R0


	ADD R1, R1, R1		; R1 = 600 if all correct

		