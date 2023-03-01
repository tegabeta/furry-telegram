.syntax unified
.thumb

.global assembly_function

.data @ define variables

str: .asciz "Hello World!"

.text @ define code

@ this is the entry function called from the c file
main_loop :
	LDR R1,=str

	LDR R3,[R1],#1 @ Load current R1 pointer and increment to next word

	BL check_alpha

	OR R3,0b00100000

	CMP @ check null
	B main_loop

done :

check_alpha : @ Assumes char to check in R3, sets R4=1 if a-z
	LDR R5, LR @ Remember return address

	CMP R3,#96  @ Check R3 >= a
	LDR R0,

	BMI not_letter @ If N=0 R3 < a, go to return 0 routine

	CMP R3,#123 @ Check R3 =< z
	BPL not_letter @ If N=1 R3 > z, go to return 0 routine

	CMP R3,#64  @ If N=0, R3 > A
	BMI not_letter

	CMP R3,#91  @ If N=1, R3 < Z
	BPL not_letter @ If bad, return 0

	LDR R4,#1
  	BX LR

not_letter :
	LDR R4,#0
	LDR LR,R5 @ Put back return address
	BX LR

captialise :
  	BX LR

decaptialise :
 	BX LR

type_case :
	Bx LR
