.syntax unified
.thumb

.global task_a

.data
@ define variables

str: .asciz "HeLlO wOrLd!"

.text
@ define code

task_a :
	LDR R0,=str       	@ Load string pointer into R0
	LDR R1,[R0],#1    	@ Load value point to by R0 into R1 then increment pointer

	CMP R1,0x00    		@ Check if null terminator reached
	BEQ done       		@ If null terminator reached, end program.

	BL char_is_alpha  	@ Check char in R1 is alphabetical, EQ=1 if yes
	BNE task_a     		@ If not alphabetical, restart loop (next char)

	ORR R1,0b00100000 	@ Set 3rd MSB to 1; set lower-case
	@AND R1,0b11011111 	@ Set 3rd MSB to 0; set upper-case

	B task_a			@ Restart for next char

char_is_alpha : 		@ Set EQ=1 if R1 alphabetical
	CMP R1,#96  		@ Check R1 >= a
	BMI not_alpha 		@ Case R1 < a -> set NE

	CMP R1,#123 		@ Check R1 <= z
	BPL not_alpha 		@ Case R1 > z -> set NE

	CMP R1,#64  		@ Check R1 >= A
	BMI not_alpha		@ Case R1 < A -> set NE

	CMP R1,#91  		@ Check R1 <= Z
	BPL not_alpha 		@ Case R1 > Z -> set NE

	CMP R1,R1			@ Always set EQ
	BX LR

not_alpha :
	CMP R0,R1			@ Always set NE - cannot be equal as R0 references R1
  	BX LR

done :
