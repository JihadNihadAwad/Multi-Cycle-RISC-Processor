#bank code
	
	CALL array_sum
	JMP end


array_sum:
	; Loading and summing values
	ADDI R2, R2, 10		; Counter

	; Each even memory location should have its address stored inside it
loop:
	CALL load
 
	CALL sum 

	ADDI R2, R2, -1		; decrement
	BEQZ R2, 1		; skip jump and then return
	JMP loop

	RET


load:
	SW R1, R1, 0		; Store R1's value at Mem[R1]
	ADDI R1, R1, 2		; Add 2 to R1

	RET

sum:
	LW R5, R1, 0		; Load Mem[R1] into R5
	ADD R3, R5, R3		; Add R5 into R3

	RET

end:
	