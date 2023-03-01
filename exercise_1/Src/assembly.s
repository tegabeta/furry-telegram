.syntax unified
.thumb

.global assembly_function

.data @ define variables

str: .asciz "Hello World!"

.text @ define code

@ this is the entry function called from the c file
main :
	LDR R1,=str

check_letter :
  	BX LR

captialise :
  	BX LR

decaptialise :
 	BX LR

type_case :
	Bx LR
