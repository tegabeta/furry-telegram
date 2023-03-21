.syntax unified
.thumb

.global task_a

.data

.align
string: .asciz "HeLlO wOrLd!"	@ REQ: Define an ASCII string in memory

.equ UPPER,	0
.equ LOWER,	1

.text

task_a:
	LDR R1, =string     @ Load string pointer into R0
	LDR R2, =UPPER

loop:					@ REQ: Create a function that goes through the string (pointed to in R1)
	LDRB R0, [R1], #1  	@ Load value pointed to by R0 into R1 then increment pointer

	CMP R0, 0x00    	@ Check if null terminator reached
	BEQ done       		@ If null terminator reached, end program

	BL char_is_alpha  	@ Check char in R1 is alphabetical, EQ=1 if yes
	BNE loop     		@ If not alphabetical, restart loop (next char)

	CMP R2, #UPPER		@ REQ: and based on the state of a value that you have stored in register
	BEQ upper			@ R2, convert the string to either all lowercase, or all uppercase.

	ORR R0,0b00100000 	@ Set 3rd MSB to 1; set lower-case
	B store

upper:
	AND R0, 0b11011111	@ Set 3rd MSB to 0; set upper-case

store:
	STRB R0, [R1, #-1]	@ Load char back into array
	B loop				@ Restart loop (next char)

char_is_alpha: 			@ Sets EQ=1 if R1 alphabetical
	CMP R0, #97  		@ Check R1 >= a
	BLT check_uppercase @ Case R1 < a -> not lowercase, check if uppercase

	CMP R0, #122 		@ Check R1 <= z
	BGT not_alpha 		@ Case R1 > z -> not lowercase, check if uppercase

	CMP R1,R1			@ Passed lowercase checks, set EQ=1 and return
	BX LR

check_uppercase:
	CMP R0, #65  		@ Check R1 >= A
	BLT not_alpha		@ Case R1 < A -> not lowercae or uppcase, set NE=1

	CMP R0, #90  		@ Check R1 <= Z
	BGT not_alpha 		@ Case R1 > Z -> not lowercae or uppcase, set NE=1

	CMP R1,R1			@ Passed uppercase checks, set EQ=1 and return
	BX LR

not_alpha:
	CMP R0, R1			@ Case not alphabetical set NE=1, always sets NE cannot be equal as R0 references R1
  	BX LR

done:
