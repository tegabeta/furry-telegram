.syntax unified
.thumb

.global task_a

.data
@ define variables

string: .asciz "what"

.text
@ define code



task_a :
	LDR R0,=string     	@ Load string pointer into R0

loop :
	LDRB R1,[R0],#1  	@ Load value pointed to by R0 into R1 then increment pointer

	CMP R1,0x00    		@ Check if null terminator reached
	BEQ done       		@ If null terminator reached, end program

	BL char_is_alpha  	@ Check char in R1 is alphabetical, EQ=1 if yes
	BNE loop     		@ If not alphabetical, restart loop (next char)

	@ORR R1,0b00100000 	@ Set 3rd MSB to 1; set lower-case
	AND R1,0b11011111	@ Set 3rd MSB to 0; set upper-case
	STRB R1,[R0,#-1]	@ Load char back into array

	B loop				@ Restart loop (next char)

char_is_alpha : 		@ Sets EQ=1 if R1 alphabetical
	CMP R1,#96  		@ Check R1 >= a
	BMI check_uppercase @ Case R1 < a -> not lowercase, check if uppercase

	CMP R1,#123 		@ Check R1 <= z
	BPL check_uppercase @ Case R1 > z -> not lowercase, check if uppercase

	CMP R1,R1			@ Passed lowercase checks, set EQ=1 and return
	BX LR

check_uppercase :

	CMP R1,#64  		@ Check R1 >= A
	BMI not_alpha		@ Case R1 < A -> not lowercae or uppcase, set NE=1

	CMP R1,#91  		@ Check R1 <= Z
	BPL not_alpha 		@ Case R1 > Z -> not lowercae or uppcase, set NE=1

	CMP R1,R1			@ Passed uppercase checks, set EQ=1 and return
	BX LR

not_alpha :
	CMP R0,R1			@ Case not alphabetical set NE=1, always sets NE cannot be equal as R0 references R1
  	BX LR

done :
