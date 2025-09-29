#bank code

	ADDI R6, R0, 1		; 1 in R6 to decrement the counter

	; Initialise
	ADDI R1, R0, 0  	; R1 = 0 (first fib number)
	ADDI R2, R0, 1  	; R2 = 1 (second fib number)
	ADDI R3, R0, 10 	; R3 = 10 (number of fib numbers to calculate after 0)


	CALL fib		; R4 should have the fib sequence inside it from 1 to 89
	
	SW R4, R0, 0 		; Mem[0] = R4
	
	JMP end

fib:
    	ADD R4, R1, R2  	; R4 = Next number in the sequence

    	; Update R1 and R2 for next iteration
   	ADD R5, R2, R0  	; R5 = R2 (temp)
   	ADD R2, R4, R0  	; R2 = R4 (R2 is now the first operand)
   	ADD R1, R5, R0  	; R1 = R5 (R1 is the second operand)

    	
    	SUB R3, R3, R6		; Decrement counter

    	
    	BEQZ R3, 1		; If counter reaches 0 then skip jump and then return
	JMP fib
	
	RET

end:
	; nothing

	