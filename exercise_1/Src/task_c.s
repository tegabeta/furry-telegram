.syntax unified
.thumb

.global task_c

.data

.align
string: .asciz " --- elMO.w0rld ON Tv"

.text

task_c:
	LDR R0, =string     	@ Load string pointer into R0
	CMP R1, R1				@ Junk line for breakpoint

loop:
	LDRB R1, [R0], #1  		@ Load value pointed to by R0 into R1 then increment pointer

	CMP R1, 0x00    		@ Check if null terminator reached
	BEQ done       			@ If null terminator reached, end program

	@ REQ: Convert the first valid ASCII letter to uppercase after a ‘full stop’.
	CMP R1, 0x2E    		@ Check if period reached
	BEQ period_check		@ If period reached, update period_check = 1

	CMP R2, #1	  	 		@ Check if period_check = 1
	BEQ capitalise_reset	@ If = 1, update capitalise flag, R3, = 0

	BL char_is_alpha  		@ Check char in R1 is alphabetical, EQ=1 if yes
	BNE loop     			@ If not alphabetical, restart loop (next char)

	CMP R3, #1				@ Check capitalise = 1
	BNE capitalise			@ If not = 1, capitalise letter

	BL check_uppercase		@ Check if char is uppercase, EQ=1 if yes
	BNE loop				@ If not uppercase, restart loop (next char)

	@ REQ:  All other characters should be converted to lower case.
	EOR R1,0b00100000 		@ Else, set 3rd MSB to 1; set lower-case
	STRB R1,[R0,#-1]		@ Store lower case letter

	B loop					@ Restart loop (next char)

char_is_alpha: 				@ Sets EQ=1 if R1 alphabetical
	CMP R1, #96  			@ Check R1 >= a
	BMI check_uppercase 	@ Case R1 < a -> not lowercase, check if uppercase

	CMP R1, #123 			@ Check R1 <= z
	BPL check_uppercase 	@ Case R1 > z -> not lowercase, check if uppercase

	CMP R1, R1				@ Passed lowercase checks, set EQ=1 and return
	BX LR

check_uppercase:
	CMP R1, #64  			@ Check R1 >= A
	BMI not_alpha			@ Case R1 < A -> not lowercae or uppcase, set NE=1

	CMP R1, #91  			@ Check R1 <= Z
	BPL not_alpha 			@ Case R1 > Z -> not lowercae or uppcase, set NE=1

	CMP R1, R1				@ Passed uppercase checks, set EQ=1 and return
	BX LR

not_alpha:
	CMP R0, R1				@ Case not alphabetical set NE=1, always sets NE cannot be equal as R0 references R1
  	BX LR

period_check:
	LDR R2, =1				@ Set R2 = 1; flag that period has been seen
	B loop					@ Restart loop (next char)

capitalise:
	AND R1, 0b11011111		@ Else, 3rd MSB to 0; set upper-case
	STRB R1, [R0, #-1]		@ Load char back into array
	LDR R3, =1				@ Set R3 = 1; flag that the first letter has been capilatised
	B loop					@ Restart loop (next char)

capitalise_reset:
 	LDR R3, =0
 	AND R1, 0b11011111		@ Else, 3rd MSB to 0; set upper-case
	STRB R1,[R0, #-1]		@ Load char back into array
	LDR R3, =1				@ Set R3 = 1; flag that the first letter has been capilatised
	LDR R2, =0				@ Set R2 = 0; reset period_check
	B loop					@ Restart loop (next char)

done:
	CMP R1, R1				@ Junk line for breakpoint
